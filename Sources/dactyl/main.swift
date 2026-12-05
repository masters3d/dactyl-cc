#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
import DactylCLI

exit(DactylCLI.main(Array(CommandLine.arguments.dropFirst())))
