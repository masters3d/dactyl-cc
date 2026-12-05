import ScadKit
import XCTest

/// The expected text is what the C++ `scad::Shape::WriteToFile` writes for the same shape.
final class ScadWriterTests: XCTestCase {
    private let unitCube = cube(1)
    private let unitCubeLine = "cube (size = [ 1.000, 1.000, 1.000], center = true);"

    func testCubeAndSquare() {
        assertScad(cube(1, 2, 3), "cube (size = [ 1.000, 2.000, 3.000], center = true);\n")
        assertScad(
            cube(CubeParams(x: 4, y: 5.5, z: 6, center: false)),
            "cube (size = [ 4.000, 5.500, 6.000], center = false);\n"
        )
        assertScad(cube(0.5), "cube (size = [ 0.500, 0.500, 0.500], center = true);\n")
        assertScad(square(2, 3), "square (size = [2.000, 3.000], center = true);\n")
        assertScad(square(1.5, center: false), "square (size = [1.500, 1.500], center = false);\n")
    }

    func testRoundPrimitivesOnlyWriteTheGivenResolution() {
        assertScad(sphere(2), "sphere (r = 2.000);\n")
        assertScad(sphere(2, fn: 30), "sphere (r = 2.000, $fn = 30.000);\n")
        assertScad(sphere(SphereParams(r: 1, fa: 12, fs: 2)), "sphere (r = 1.000, $fs = 2.000, $fa = 12.000);\n")
        assertScad(circle(1), "circle (r = 1.000);\n")
        assertScad(circle(1, fn: 20), "circle (r = 1.000, $fn = 20.000);\n")
        assertScad(
            circle(CircleParams(r: 3, fn: 7, fa: 5, fs: 0.5)),
            "circle (r = 3.000, $fs = 0.500, $fn = 7.000, $fa = 5.000);\n"
        )
        assertScad(cylinder(5, 2), "cylinder(h = 5.000, r1 = 2.000, r2 = 2.000, center = true);\n")
        assertScad(cylinder(5, 2, fn: 30), "cylinder(h = 5.000, r1 = 2.000, r2 = 2.000, center = true, $fn = 30.000);\n")
        assertScad(
            cylinder(CylinderParams(h: 3, r1: 1, r2: 2, fn: 16, center: false)),
            "cylinder(h = 3.000, r1 = 1.000, r2 = 2.000, center = false, $fn = 16.000);\n"
        )
    }

    func testPolygonsAndPolyhedron() {
        assertScad(
            polygon([Point2d(0, 0), Point2d(1, 0), Point2d(0.5, 1)]),
            "polygon (points = [[0.000, 0.000],[1.000, 0.000],[0.500, 1.000]]);\n"
        )
        assertScad(
            regularPolygon(5, 2),
            "polygon (points = [[0.000, 2.000],[1.902, 0.618],[1.176, -1.618],[-1.176, -1.618],[-1.902, 0.618]]);\n"
        )
        assertScad(
            polyhedron(
                [Point3d(0, 0, 0), Point3d(1, 0, 0), Point3d(0, 1, 0), Point3d(0, 0, 1)],
                faces: [[0, 1, 2], [0, 1, 3], [1, 2, 3], [0, 2, 3]],
                convexity: 2
            ),
            "polyhedron (points = [[0.000, 0.000, 0.000],[1.000, 0.000, 0.000],[0.000, 1.000, 0.000],"
                + "[0.000, 0.000, 1.000]], faces = [[0,1,2],[0,1,3],[1,2,3],[0,2,3]], convexity = 2);\n"
        )
    }

    func testImportLiteralsAndEmpty() {
        assertScad(importFile("part.stl"), "import (file = \"part.stl\");\n")
        assertScad(importFile("part.stl", convexity: 3), "import (file = \"part.stl\", convexity = 3);\n")
        assertScad(literal("text (\"hi\");"), "text (\"hi\");\n")
        assertScad(
            .operation(.literal("render ()"), children: [unitCube, sphere(1)]),
            """
            render () {
              \(unitCubeLine)
              sphere (r = 1.000);
            }

            """
        )
        assertScad(.empty, "")
    }

    func testTransformsNestInApplicationOrder() {
        assertScad(
            unitCube.translate(1, -2.5, 3.25),
            """
            translate ([1.000, -2.500, 3.250]) {
              \(unitCubeLine)
            }

            """
        )
        assertScad(
            unitCube.translateX(1).translateY(2).translateZ(3),
            """
            translate ([0.000, 0.000, 3.000]) {
              translate ([0.000, 2.000, 0.000]) {
                translate ([1.000, 0.000, 0.000]) {
                  \(unitCubeLine)
                }
              }
            }

            """
        )
        assertScad(
            unitCube.mirrorX().mirrorY(),
            """
            mirror ([0.000, 1.000, 0.000]) {
              mirror ([1.000, 0.000, 0.000]) {
                \(unitCubeLine)
              }
            }

            """
        )
        assertScad(
            unitCube.mirror(1, 1, 0),
            "mirror ([1.000, 1.000, 0.000]) {\n  \(unitCubeLine)\n}\n"
        )
        assertScad(
            unitCube.rotate(10, 20, 30),
            "rotate ([10.000, 20.000, 30.000]) {\n  \(unitCubeLine)\n}\n"
        )
        assertScad(
            unitCube.rotate(degrees: 45, axis: 0, 0.5, 1),
            "rotate (a = 45.000, v = [0.000, 0.500, 1.000]) {\n  \(unitCubeLine)\n}\n"
        )
        assertScad(
            unitCube.rotateX(1).rotateY(2).rotateZ(3),
            """
            rotate (a = 3.000, v = [0.000, 0.000, 1.000]) {
              rotate (a = 2.000, v = [0.000, 1.000, 0.000]) {
                rotate (a = 1.000, v = [1.000, 0.000, 0.000]) {
                  \(unitCubeLine)
                }
              }
            }

            """
        )
        assertScad(unitCube.scale(1, 2, 3), "scale ([1.000, 2.000, 3.000]) {\n  \(unitCubeLine)\n}\n")
        assertScad(unitCube.scale(2), "scale ([2.000, 2.000, 2.000]) {\n  \(unitCubeLine)\n}\n")
    }

    func testExtrusionOffsetAndProjection() {
        let squareLine = "square (size = [1.000, 1.000], center = true);"
        assertScad(
            square(1).linearExtrude(
                LinearExtrudeParams(height: 3, twist: 90, convexity: 4, slices: 7, scale: 0.5, center: false)
            ),
            "linear_extrude (height = 3.000, center = false, convexity = 4.000, twist = 90.000, slices = 7, "
                + "scale = 0.500) {\n  \(squareLine)\n}\n"
        )
        assertScad(
            square(1).linearExtrude(height: 2),
            "linear_extrude (height = 2.000, center = true, convexity = 10.000, twist = 0.000, slices = 20, "
                + "scale = 1.000) {\n  \(squareLine)\n}\n"
        )
        assertScad(square(1).offset(radius: 1), "offset (r = 1.000, chamfer = false) {\n  \(squareLine)\n}\n")
        assertScad(
            square(1).offset(radius: 1, chamfer: true),
            "offset (r = 1.000, chamfer = true) {\n  \(squareLine)\n}\n"
        )
        assertScad(square(1).offset(delta: 2), "offset (delta = 2.000, chamfer = false) {\n  \(squareLine)\n}\n")
        assertScad(
            square(1).offset(delta: -2, chamfer: true),
            "offset (delta = -2.000, chamfer = true) {\n  \(squareLine)\n}\n"
        )
        assertScad(unitCube.projection(), "projection (cut = false) {\n  \(unitCubeLine)\n}\n")
        assertScad(unitCube.projection(cut: true), "projection (cut = true) {\n  \(unitCubeLine)\n}\n")
    }

    func testColors() {
        assertScad(
            unitCube.color(r: 0.1, g: 0.2, b: 0.3),
            "color (c = [0.100, 0.200, 0.300, 1.000]) {\n  \(unitCubeLine)\n}\n"
        )
        assertScad(
            unitCube.color(r: 0.1, g: 0.2, b: 0.3, a: 0.5),
            "color (c = [0.100, 0.200, 0.300, 0.500]) {\n  \(unitCubeLine)\n}\n"
        )
        // Named colors print the alpha with six decimals.
        assertScad(unitCube.color("red"), "color (\"red\", 1.000000) {\n  \(unitCubeLine)\n}\n")
        assertScad(unitCube.color("red", alpha: 0.25), "color (\"red\", 0.250000) {\n  \(unitCubeLine)\n}\n")
        assertScad(unitCube.alpha(0.5), "color (alpha = 0.500) {\n  \(unitCubeLine)\n}\n")
    }

    func testBooleanOperations() {
        let sphereLine = "sphere (r = 1.000);"
        assertScad(unitCube.subtract(sphere(1)), "difference () {\n  \(unitCubeLine)\n  \(sphereLine)\n}\n")
        assertScad(unitCube.add(sphere(1)), "union () {\n  \(unitCubeLine)\n  \(sphereLine)\n}\n")
        assertScad(
            unitCube + sphere(1) - cylinder(1, 1),
            """
            difference () {
              union () {
                \(unitCubeLine)
                \(sphereLine)
              }
              cylinder(h = 1.000, r1 = 1.000, r2 = 1.000, center = true);
            }

            """
        )
        assertScad(
            hull(unitCube, sphere(1), cylinder(1, 2)),
            """
            hull () {
              \(unitCubeLine)
              \(sphereLine)
              cylinder(h = 1.000, r1 = 2.000, r2 = 2.000, center = true);
            }

            """
        )
        assertScad(
            union(union(unitCube), difference(unitCube, sphere(1))),
            """
            union () {
              union () {
                \(unitCubeLine)
              }
              difference () {
                \(unitCubeLine)
                \(sphereLine)
              }
            }

            """
        )
        assertScad(intersection(unitCube, sphere(1)), "intersection () {\n  \(unitCubeLine)\n  \(sphereLine)\n}\n")
        assertScad(minkowski(unitCube, sphere(1)), "minkowski () {\n  \(unitCubeLine)\n  \(sphereLine)\n}\n")
    }

    func testCommentsPrecedeTheShapeAtTheSameIndentation() {
        assertScad(unitCube.comment("a comment"), "/* a comment */\n\(unitCubeLine)\n")
        assertScad(
            union(unitCube.comment("inner"), sphere(1)).comment("outer"),
            """
            /* outer */
            union () {
              /* inner */
              \(unitCubeLine)
              sphere (r = 1.000);
            }

            """
        )
    }

    func testNumbersArePrintedLikePrintfWithThreeDecimals() {
        let shape = cube(-0.0, -0.0004, 0.0625)
            .translate(0.1875, 2.0005, 1e9)
            .translate(123456789.123456, 1e-7, -1e-7)
            .translate(0.0005, 0.0015, 2.675)
            .translate(-1.0625, 1e300, -0.9995)
        let huge =
            "1000000000000000052504760255204420248704468581108159154915854115511802457988908195786371375080447864"
            + "043704443832883878176942523235360430575644792184786706982848387200926575803737830233794788090059368"
            + "953234970799945081119038967640880074652742780142494579258788820056842838115669472196386865459400540"
            + "160.000"
        assertScad(
            shape,
            """
            translate ([-1.062, \(huge), -1.000]) {
              translate ([0.001, 0.002, 2.675]) {
                translate ([123456789.123, 0.000, -0.000]) {
                  translate ([0.188, 2.001, 1000000000.000]) {
                    cube (size = [ -0.000, -0.000, 0.062], center = true);
                  }
                }
              }
            }

            """
        )
    }

    func testBytesAndStringAgree() {
        let shape = hull(unitCube.translate(1, 2, 3), sphere(1).color("blue"))
        XCTAssertEqual(shape.scadBytes(), Array(shape.scadString().utf8))

        var writer = ScadWriter()
        writer.write(unitCube, indentLevel: 2)
        XCTAssertEqual(writer.string, "    \(unitCubeLine)\n")
    }

    private func assertScad(_ shape: Shape, _ expected: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(shape.scadString(), expected, file: file, line: line)
    }
}
