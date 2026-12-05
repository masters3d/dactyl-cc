# Dactyl CC Keyboard

This keyboard and associated libraries take heavy inspiration from the
 [dactyl](https://github.com/adereth/dactyl-keyboard) and
the [dactyl_manuform](https://github.com/abstracthat/dactyl-manuform) keyboards.
 Major thanks to Matthew Adereth and Tom Short for their work.

The dactyl-cc keyboard takes a different approach to the structure of the code (and language)
 as well as being more similar in feel to the Kinesis Advantage 2.

If you are interested in a smaller version see the [mini](https://github.com/mjohns/dactyl-cc-mini) version.

If you are interested in building it you can take a look at the [guide](guide/README.md). Any dactyl build guide you choose should work like [this one.](https://medium.com/swlh/complete-idiot-guide-for-building-a-dactyl-manuform-keyboard-53454845b065)

![image](https://imgur.com/CUbPLZC.jpg)

CMake is the preferred way to build and leads to the fastest recompilation times.
```
cd build
./build.sh
```

If you do not have cmake installed you can run the simple build script which just uses g++.
```
cd build
./build_simple.sh
```

You can generate an stl from the command line with the following command:
```
cd build
// openscad -o ../things/left.stl left.scad
make_things.sh
```

## Swift version

`Sources/` and `Tests/` hold a Swift port of the generator. It writes the same `.scad` files as the
C++ program, byte for byte, and prints the same log. It needs Swift 6.4 or newer on Linux
(see https://www.swift.org/install/) or Xcode 27 on macOS, and has no dependencies, not even
Foundation.

```
swift run -c release dactyl -o out                  # the files the C++ program writes
swift run -c release dactyl --thumb-cluster manuform --caps -o out
swift run -c release dactyl --bowl level-pinky --thumb-cluster five-keys -o out
swift run -c release dactyl layouts                 # the bowls and thumb clusters to choose from
swift run -c release dactyl help
```

| Command | What it does |
| --- | --- |
| `dactyl [generate] [options]` | Writes the `.scad` files to `-o <dir>` (default `.`) and prints the C++ program's log. Warns on stderr about the problems `check` finds. |
| `dactyl verify <dir> [options]` | Compares the generated files with the ones in `<dir>`, and the log with `<dir>/stdout.txt`. |
| `dactyl digest [options] [--check <manifest>]` | Prints (or checks) the SHA-256 of every file, like `sha256sum *`. |
| `dactyl list [options]` | Prints the names of the files that would be written. |
| `dactyl check [options]` | Looks for problems with the case: walls that cross, keys outside the walls or on top of each other, switches that don't fit. |
| `dactyl layouts` | Prints the bowls and thumb clusters to choose from. |

The options match the `constexpr` flags at the top of `src/dactyl.cc`:
* `--thumb-cluster dactyl|manuform` sets `isDefaultDactlyThumbCluster`.
* `--caps` sets `kAddCaps`.
* `--test-keys` sets `kWriteTestKeys`.
* `--no-intermediate` turns off `kCreateIntermediateArtifacts`.

`--bowl <name>` and the other `--thumb-cluster` names pick layouts the C++ program doesn't have.
The output matches the C++ program for the default bowl (`classic`) with the `dactyl` or `manuform`
thumb cluster. `--only a,b` limits a command to some of the files.

### Changing the keyboard

A `KeyboardLayout` describes the keyboard as plain values: the bowl's columns, the thumb cluster, and
where they sit. Change one and generate:

```swift
var layout = KeyboardLayout.classic
// The pinky columns as low as the ring finger column (the level-pinky preset).
layout.bowl[column: "pinky"].height = .level(with: "ring")
layout.bowl[column: "outer pinky"].height = .level(with: "pinky")
// Generated thumb clusters are columns of keys, left to right, with key positions along each
// column in millimeters. The plate, walls, screws and the bridge to the bowl follow the keys.
layout.thumbCluster = ThumbClusterLayout(
    anchor: ThumbClusterLayout.manuform.anchor,
    keys: .columns([ThumbColumn(0, 19), ThumbColumn(0, 19), ThumbColumn(-9.5)])
)
print(layout.geometryProblems())  // [] when the case can be built
let output = DactylGenerator(options: DactylOptions(layout: layout)).generate()
```

To offer a layout on the command line, add a `LayoutPreset` to
`Sources/DactylCC/Layout/Presets.swift`. `LayoutTests` checks that every bowl and thumb cluster
preset builds a case without problems.

### Code structure

The package is split into layers, so the geometry can be used without the command line tool:

* `ScadKit`: OpenSCAD shapes (`Shape`, `cube`, `hull`, `union`, ...) and a writer that formats them
  exactly like `src/util/scad.cc`.
* `KeyGeometry`: `Key`, transforms, connectors, and switch and cap models from `src/util`. It repeats
  the glm float math operation by operation, so the numbers round the same way as in C++.
* `DactylCC`: the keyboard itself, from `src/dactyl.cc` and `src/key_data.cc`.
  * `Layout/`: `KeyboardLayout`, `BowlLayout`, `ThumbClusterLayout` and the presets.
  * `Geometry/`: places the keys of a layout (`BowlBuilder`), builds the thumb clusters
    (`ClassicThumbCluster` is the C++ code, `ColumnThumbCluster` works out the plate and walls from
    the keys) and checks the result (`GeometryCheck`).
  * `Case/`: builds the plate, the walls, the screw holes and the bottom from the placed keys.
  * `DactylGenerator(options:).generate()` returns the models and the log.
* `DactylCLI` and `dactyl`: argument parsing and the commands above.

### Tests and parity

`swift test` runs these checks:
* Unit tests for each module.
* The key helpers against output of the C++ code, in `Tests/KeyGeometryTests/Fixtures` (written by
  `scripts/fixtures.cc`).
* Every generated file against SHA-256 manifests of the C++ output, in
  `Tests/DactylCLITests/Golden`.

`scripts/parity.sh` builds the C++ program for each combination of flags in its `variants` list,
runs it and the Swift tool, and compares their output byte for byte. It also rebuilds the fixtures
and the manifests and checks that the committed copies are current. `.github/workflows/swift.yml`
runs the tests and this script with Swift 6.4 on Linux and macOS.

### Making changes

* **New features in Swift only:** put each one behind a new `DactylOptions` property (plus a flag in
  `Sources/DactylCLI/ArgumentParser.swift`) whose default keeps the current behavior. The parity
  tests keep checking the defaults, so the C++ output stays reproducible.
* **Design changes in both languages:**
  1. Edit `src/` and the matching Swift code.
  2. Run `scripts/parity.sh` until the outputs match.
  3. Run `scripts/parity.sh --update-goldens` and commit the updated manifests and fixtures.
* **New output files:** add a name to `ArtifactName`.
* **New flag combinations to check:** add a line to `variants` in `scripts/parity.sh` and a matching
  test to `GoldenManifestTests`.
* **New key or connector helpers:** add the same case to `scripts/fixtures.cc` and
  `CppFixtureTests`.

The external holder cutout design is taken from https://github.com/cykedev/dactyl-cc and is designed to for loligagger's external holder.

Loligagger's external holder files:

* [Promicro V1](https://dactyl.siskam.link/loligagger-external-holder-promicro-v1.stl)
* [Promicro V2](https://dactyl.siskam.link/loligagger-external-holder-promicro-v2.stl)
* [Elite-C V1](https://dactyl.siskam.link/loligagger-external-holder-elite-c-v1.stl)

v2 changes:
* Smoothed out back walls and walls around thumb cluster.
* Merged https://github.com/cykedev/dactyl-cc for external holder.
* Adjusted 'g' colum rotation from 10 to 4 degrees.

v1 stl files are archived in the things folder. The source code can be viewed on the v1 git branch.

![image](https://imgur.com/IP2UYYA.jpg)
![image](https://imgur.com/LvZQUT4.jpg)
![image](https://imgur.com/0AYtoey.jpg)

[other images](https://imgur.com/a/jBbUXNx)
