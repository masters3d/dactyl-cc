// Writes reference output of the C++ key and shape helpers for the Swift KeyGeometry tests,
// covering the code paths the dactyl program itself doesn't reach (SA caps, inverse shapes,
// connector offsets, ...).
//
// scripts/parity.sh builds and runs it in a temporary directory, then compares the results with
// Tests/KeyGeometryTests/Fixtures (or copies them there with --update-goldens). The Swift tests in
// Tests/KeyGeometryTests/CppFixtureTests.swift build the same shapes, so keep both in sync.

#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <utility>
#include <vector>

#include "key.h"
#include "scad.h"
#include "transform.h"

using namespace scad;

namespace {

// A key away from the origin with two local transforms and a parent, so every transform shows up.
Key MakeKey(const std::string& name) {
  Key key;
  key.name = name;
  key.SetParent(TransformList().Translate(1.5, -2.25, 4).RotateZ(12.5));
  key.SetPosition(12.5, -7.25, 30);
  key.t().rx = 10;
  key.t().ry = -5;
  key.t().rz = 15;
  key.AddTransform();
  key.t().y = 3.125;
  key.t().rx = -8;
  return key;
}

void WriteCaps() {
  std::vector<Shape> shapes;
  Key key = MakeKey("caps");
  shapes.push_back(key.GetCap().Comment("dsa"));
  shapes.push_back(key.GetCap(true).Comment("dsa fill_in_cap_path"));

  key.type = KeyType::SA;
  shapes.push_back(key.GetCap().Comment("sa"));

  const std::vector<std::pair<SaEdgeType, std::string>> edges = {
      {SaEdgeType::LEFT, "left"},
      {SaEdgeType::RIGHT, "right"},
      {SaEdgeType::TOP, "top"},
      {SaEdgeType::BOTTOM, "bottom"},
  };
  for (const auto& [edge, edge_name] : edges) {
    key.sa_edge_type = edge;
    key.type = KeyType::SA_EDGE;
    shapes.push_back(key.GetCap().Comment("sa edge " + edge_name));
    key.type = KeyType::SA_TALL_EDGE;
    shapes.push_back(key.GetCap().Comment("sa tall edge " + edge_name));
  }

  key.disable_switch_z_offset = true;
  key.type = KeyType::SA;
  shapes.push_back(key.GetCap(true).Comment("sa fill_in_cap_path disable_switch_z_offset"));
  key.type = KeyType::DSA;
  shapes.push_back(key.GetCap().Comment("dsa disable_switch_z_offset"));

  UnionAll(shapes).WriteToFile("caps.scad");
}

void WriteSwitches() {
  std::vector<Shape> shapes;
  Key key = MakeKey("switches");
  shapes.push_back(key.GetSwitch().Comment("switch"));
  shapes.push_back(key.GetInverseSwitch().Comment("inverse switch"));
  shapes.push_back(key.GetInverseCap().Comment("inverse cap"));
  shapes.push_back(key.GetInverseCap(40).Comment("inverse cap custom_vertical_length 40"));

  key.add_side_nub = false;
  shapes.push_back(key.GetSwitch().Comment("no side nub"));

  key.extra_width_top = 1;
  key.extra_width_bottom = 2;
  key.extra_width_left = 3;
  key.extra_width_right = 4.5;
  shapes.push_back(key.GetSwitch().Comment("extra widths"));

  key.extra_z = 2;
  shapes.push_back(key.GetSwitch().Comment("extra_z 2"));
  key.extra_z = 6;
  shapes.push_back(key.GetSwitch().Comment("extra_z 6"));
  shapes.push_back(key.GetInverseCap().Comment("inverse cap extra_z 6"));

  key.type = KeyType::SA;
  shapes.push_back(key.GetSwitch().Comment("sa switch"));
  key.disable_switch_z_offset = true;
  shapes.push_back(key.GetSwitch().Comment("disable_switch_z_offset"));

  UnionAll(shapes).WriteToFile("switches.scad");
}

struct ConnectorKeys {
  Key top_left;
  Key top_right;
  Key bottom_left;
  Key bottom_right;
};

ConnectorKeys MakeConnectorKeys() {
  ConnectorKeys keys{MakeKey("top_left"), MakeKey("top_right"), MakeKey("bottom_left"), MakeKey("bottom_right")};
  keys.top_right.SetParent(keys.top_left);
  keys.top_right.SetPosition(19, 0, 2);
  keys.bottom_left.SetParent(keys.top_left);
  keys.bottom_left.SetPosition(0, -19, -1);
  keys.bottom_left.t().rx = 15;
  keys.bottom_right.SetParent(keys.bottom_left);
  keys.bottom_right.SetPosition(19, 0.5, 0);
  keys.bottom_right.extra_width_left = 2;
  keys.bottom_right.extra_width_top = 1.5;
  return keys;
}

void WriteConnectors(const ConnectorKeys& keys) {
  const Key& top_left = keys.top_left;
  const Key& top_right = keys.top_right;
  const Key& bottom_left = keys.bottom_left;
  const Key& bottom_right = keys.bottom_right;

  const Shape sphere = Sphere(1, 12);
  std::vector<Shape> shapes;
  shapes.push_back(ConnectHorizontal(top_left, top_right).Comment("horizontal"));
  shapes.push_back(ConnectHorizontal(bottom_left, bottom_right, sphere, 0.75).Comment("horizontal offset"));
  shapes.push_back(ConnectVertical(top_left, bottom_left).Comment("vertical"));
  shapes.push_back(ConnectVertical(top_right, bottom_right, GetPostConnector(), -1).Comment("vertical offset"));
  shapes.push_back(ConnectDiagonal(top_left, top_right, bottom_right, bottom_left).Comment("diagonal"));
  shapes.push_back(
      ConnectDiagonal(top_left, top_right, bottom_right, bottom_left, Cube(1.5), 2).Comment("diagonal offset"));

  shapes.push_back(Tri(top_left.GetTopLeft(), top_right.GetTopRight(1), bottom_right.GetMiddle()).Comment("tri"));
  shapes.push_back(Tri(sphere, sphere.TranslateX(5), sphere.TranslateY(5)).Comment("tri shapes"));
  shapes.push_back(TriHull(top_left.GetMiddleTop(),
                           top_right.GetMiddleRight(),
                           bottom_right.GetMiddleBottom(),
                           bottom_left.GetMiddleLeft(),
                           sphere)
                       .Comment("tri hull"));
  shapes.push_back(TriFan(bottom_right.GetBottomRight(-1), bottom_right.GetCorners(0.5)).Comment("tri fan"));
  shapes.push_back(TriFan(sphere, {sphere.TranslateZ(3)}).Comment("tri fan with one shape"));
  shapes.push_back(TriMesh(top_left.GetCorners(1.25), sphere).Comment("tri mesh"));
  shapes.push_back(TriMesh(std::vector<Shape>{sphere, sphere.TranslateZ(3)}).Comment("tri mesh with two shapes"));

  UnionAll(shapes).WriteToFile("connectors.scad");
}

void WritePoint(FILE* file, const glm::vec3& p) {
  for (float value : {p.x, p.y, p.z}) {
    uint32_t bits;
    std::memcpy(&bits, &value, sizeof(bits));
    fprintf(file, " %.6f [%08x]", value, bits);
  }
  fprintf(file, "\n");
}

// Points transformed with the glm float math (the dactyl wall placement uses it), as bit patterns.
void WritePoints(const ConnectorKeys& keys) {
  FILE* file = fopen("points.txt", "w");
  const glm::vec3 offset_point(1.5f, -2.25f, 3.75f);
  for (const Key* key : {&keys.top_left, &keys.top_right, &keys.bottom_left, &keys.bottom_right}) {
    const std::vector<std::pair<std::string, TransformList>> transforms = {
        {"transforms", key->GetTransforms()},
        {"switch", key->GetSwitchTransforms()},
        {"top_left", key->GetTopLeft(0.5)},
        {"top_right", key->GetTopRight(-1)},
        {"bottom_right", key->GetBottomRight()},
        {"bottom_left", key->GetBottomLeft(2)},
        {"middle_top", key->GetMiddleTop()},
    };
    for (const auto& [label, transform_list] : transforms) {
      fprintf(file, "%s %s origin:", key->name.c_str(), label.c_str());
      WritePoint(file, transform_list.Apply(kOrigin));
      fprintf(file, "%s %s offset:", key->name.c_str(), label.c_str());
      WritePoint(file, transform_list.Apply(offset_point));
    }
  }
  fclose(file);
}

}  // namespace

int main() {
  WriteCaps();
  WriteSwitches();
  const ConnectorKeys keys = MakeConnectorKeys();
  WriteConnectors(keys);
  WritePoints(keys);

  // Key::description prints to stdout.
  keys.top_left.description();
  keys.bottom_right.description();
  Key empty;
  empty.name = "empty";
  empty.description();
  return 0;
}
