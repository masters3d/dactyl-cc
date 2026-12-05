#!/usr/bin/env bash
#
# Checks that the Swift port writes exactly the same files as the C++ program.
#
# Every variant is a combination of the constexpr flags at the top of src/dactyl.cc. For each one
# this builds the C++ program with those flags, runs it and the Swift `dactyl` tool with the
# matching options, and compares the .scad files and the printed log (stdout.txt) byte for byte.
# It also checks `dactyl digest` against sha256sum, `dactyl verify`, and the golden manifests the
# Swift tests use.
#
# The `fixtures` step builds scripts/fixtures.cc, which writes the output of the C++ key and connector
# helpers the dactyl program doesn't reach, and compares it with Tests/KeyGeometryTests/Fixtures.
#
#   scripts/parity.sh                    check every variant and the fixtures
#   scripts/parity.sh default fixtures   check some of them
#   scripts/parity.sh --update-goldens   also rewrite Tests/DactylCLITests/Golden/<variant>.sha256
#                                        and Tests/KeyGeometryTests/Fixtures
#   scripts/parity.sh --list             print the variant names
#
# Environment: CXX (default c++), CXXFLAGS (default -O2), WORK_DIR (default: a temporary directory
# that is removed afterwards unless KEEP_WORK=1).
#
# -ffp-contract=off is always passed so compilers for CPUs with fused multiply-add (like arm64) round
# like the Swift code, which never fuses. On x86-64 it doesn't change the output.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
golden_dir="$root/Tests/DactylCLITests/Golden"
fixture_dir="$root/Tests/KeyGeometryTests/Fixtures"

# name|C++ flags|dactyl options
variants=(
  "default||"
  "manuform|isDefaultDactlyThumbCluster=false|--thumb-cluster manuform"
  "caps|kAddCaps=true|--caps"
  "manuform-caps|isDefaultDactlyThumbCluster=false kAddCaps=true|--thumb-cluster manuform --caps"
  "no-intermediate|kCreateIntermediateArtifacts=false|--no-intermediate"
  "test-keys|kWriteTestKeys=true|--test-keys"
  "test-keys-caps|kWriteTestKeys=true kAddCaps=true|--test-keys --caps"
)

update_goldens=0
selected=()
for argument in "$@"; do
  case "$argument" in
    --update-goldens) update_goldens=1 ;;
    --list)
      for variant in "${variants[@]}"; do echo "${variant%%|*}"; done
      echo fixtures
      exit 0
      ;;
    -h | --help)
      sed -n '3,/^set -euo/p' "${BASH_SOURCE[0]}" | sed '$d; s/^# \{0,1\}//'
      exit 0
      ;;
    -*)
      echo "error: unknown option $argument" >&2
      exit 64
      ;;
    *)
      found=0
      [[ "$argument" == fixtures ]] && found=1
      for variant in "${variants[@]}"; do [[ "${variant%%|*}" == "$argument" ]] && found=1; done
      if [[ $found == 0 ]]; then
        echo "error: unknown variant $argument (see --list)" >&2
        exit 64
      fi
      selected+=("$argument")
      ;;
  esac
done

if command -v sha256sum > /dev/null; then
  sha256=(sha256sum)
else
  sha256=(shasum -a 256)
fi

cxx="${CXX:-c++}"
read -r -a extra_cxxflags <<< "${CXXFLAGS:--O2}"
cxxflags=(-std=c++17 "${extra_cxxflags[@]}" -ffp-contract=off -I"$root/src" -I"$root/src/util")

work="${WORK_DIR:-$(mktemp -d "${TMPDIR:-/tmp}/dactyl-parity.XXXXXX")}"
mkdir -p "$work"
if [[ -z "${WORK_DIR:-}" && "${KEEP_WORK:-0}" != 1 ]]; then
  trap 'rm -rf "$work"' EXIT
fi

echo "== Building the Swift package"
(cd "$root" && swift build -c release --product dactyl)
dactyl="$(cd "$root" && swift build -c release --show-bin-path)/dactyl"

echo "== Compiling the shared C++ sources with $cxx ${cxxflags[*]}"
mkdir -p "$work/obj"
objects=()
util_objects=()
for source in "$root/src/key_data.cc" "$root"/src/util/*.cc; do
  object="$work/obj/$(basename "${source%.cc}").o"
  "$cxx" "${cxxflags[@]}" -c "$source" -o "$object"
  objects+=("$object")
  if [[ "$source" == */util/* ]]; then
    util_objects+=("$object")
  fi
done

is_selected() {
  [[ ${#selected[@]} -eq 0 || " ${selected[*]} " =~ \ $1\  ]]
}

failures=0
fail() {
  echo "   FAIL: $*"
  failures=$((failures + 1))
}

for variant in "${variants[@]}"; do
  IFS='|' read -r name cpp_flags dactyl_options <<< "$variant"
  if ! is_selected "$name"; then
    continue
  fi
  echo "== $name (C++: ${cpp_flags:-defaults}; dactyl ${dactyl_options:-generate})"

  dir="$work/$name"
  rm -rf "$dir"
  mkdir -p "$dir/cpp" "$dir/swift"

  cp "$root/src/dactyl.cc" "$dir/dactyl.cc"
  for flag in $cpp_flags; do
    key="${flag%%=*}"
    value="${flag#*=}"
    if ! grep -Eq "^constexpr bool $key = (true|false);" "$dir/dactyl.cc"; then
      echo "error: src/dactyl.cc has no line 'constexpr bool $key = ...;'" >&2
      exit 1
    fi
    sed -E -i.orig "s/^constexpr bool $key = (true|false);/constexpr bool $key = $value;/" "$dir/dactyl.cc"
  done
  "$cxx" "${cxxflags[@]}" "$dir/dactyl.cc" "${objects[@]}" -o "$dir/dactyl_cc"

  (cd "$dir/cpp" && "$dir/dactyl_cc" > stdout.txt)
  # shellcheck disable=SC2086 # The options are meant to be split.
  "$dactyl" generate $dactyl_options -o "$dir/swift" > "$dir/swift/stdout.txt"

  file_count=$(find "$dir/cpp" -name '*.scad' | wc -l | tr -d ' ')
  if diff -r "$dir/cpp" "$dir/swift" > "$dir/diff.txt"; then
    echo "   $file_count .scad files and stdout are identical"
  else
    fail "C++ and Swift output differ:"
    head -n 20 "$dir/diff.txt" | cut -c1-200 | sed 's/^/     /'
  fi

  (cd "$dir/cpp" && LC_ALL=C ls -1 | LC_ALL=C sort | xargs "${sha256[@]}") > "$dir/cpp.sha256"

  # shellcheck disable=SC2086
  if ! "$dactyl" digest $dactyl_options > "$dir/swift.sha256" || ! cmp -s "$dir/cpp.sha256" "$dir/swift.sha256"; then
    fail "'dactyl digest' doesn't match ${sha256[*]}"
    diff "$dir/cpp.sha256" "$dir/swift.sha256" | head -n 10 | sed 's/^/     /' || true
  fi

  # shellcheck disable=SC2086
  if ! "$dactyl" verify "$dir/cpp" $dactyl_options --quiet > "$dir/verify.txt"; then
    fail "'dactyl verify' reports differences:"
    head -n 10 "$dir/verify.txt" | sed 's/^/     /'
  fi

  golden="$golden_dir/$name.sha256"
  if [[ $update_goldens == 1 ]]; then
    mkdir -p "$golden_dir"
    cp "$dir/cpp.sha256" "$golden"
    echo "   updated ${golden#"$root/"}"
  elif [[ ! -f "$golden" ]]; then
    fail "${golden#"$root/"} is missing; run scripts/parity.sh --update-goldens"
  elif ! cmp -s "$dir/cpp.sha256" "$golden"; then
    fail "${golden#"$root/"} doesn't match the C++ output; run scripts/parity.sh --update-goldens"
    diff "$golden" "$dir/cpp.sha256" | head -n 10 | sed 's/^/     /' || true
  fi
done

if is_selected fixtures; then
  echo "== fixtures (scripts/fixtures.cc)"
  dir="$work/fixtures"
  rm -rf "$dir"
  mkdir -p "$dir/out"
  "$cxx" "${cxxflags[@]}" "$root/scripts/fixtures.cc" "${util_objects[@]}" -o "$dir/fixtures"
  (cd "$dir/out" && "$dir/fixtures" > descriptions.txt)
  if [[ $update_goldens == 1 ]]; then
    rm -rf "$fixture_dir"
    mkdir -p "$fixture_dir"
    cp "$dir/out"/* "$fixture_dir/"
    echo "   updated ${fixture_dir#"$root/"}"
  elif diff -r "$fixture_dir" "$dir/out" > "$dir/diff.txt"; then
    echo "   $(find "$dir/out" -type f | wc -l | tr -d ' ') files match ${fixture_dir#"$root/"}"
  else
    fail "${fixture_dir#"$root/"} doesn't match scripts/fixtures.cc; run scripts/parity.sh --update-goldens"
    head -n 20 "$dir/diff.txt" | cut -c1-200 | sed 's/^/     /'
  fi
fi

if [[ $failures -gt 0 ]]; then
  echo "== $failures problem(s); work files are in $work"
  trap - EXIT
  exit 1
fi
echo "== Swift output matches the C++ output"
