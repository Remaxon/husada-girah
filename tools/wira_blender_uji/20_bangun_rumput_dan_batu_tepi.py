"""
20_bangun_rumput_dan_batu_tepi.py
Membangun 2 aset detail permukaan tanah 3D super ringan untuk MultiMeshInstance3D:
  1. assets/stage1_3d/lingkungan/rumput_klaster_3d.glb
     - 7 helai rumput pahatan tebal bergaya Ravenswatch/Ghibli yang melengkung lembut
       (zero shimmer, solid 2-sisi, super ringan ~84 segitiga untuk ratusan rumpun!)
  2. assets/stage1_3d/lingkungan/batu_tepi_jalan.glb
     - Klaster 3 batu tepi jalan/sungai berbevel pahatan (~72 segitiga, siap di-batch MultiMesh!)

Husada Girah · 13 Desember 2026
"""

import math
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

OUT_DIR = Path(r"c:\Calon Arang\assets\stage1_3d\lingkungan")
OUT_DIR.mkdir(parents=True, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_mat(name: str, rgba):
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = rgba
    bsdf.inputs["Roughness"].default_value = 0.95
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def paint_outline_mask(obj, weight: float = 0.45):
    mesh = obj.data
    while len(mesh.color_attributes) > 0:
        mesh.color_attributes.remove(mesh.color_attributes[0])
    ca = mesh.color_attributes.new(name="Color", type="BYTE_COLOR", domain="POINT")
    for v in mesh.vertices:
        ca.data[v.index].color = (weight, weight, weight, 1.0)
    mesh.color_attributes.active_color = ca
    mesh.color_attributes.render_color_index = 0
    mesh.update()


def build_grass_cluster_glb(path: Path):
    clear_scene()
    m_grass = make_mat("M_Rumput3D", (0.28, 0.44, 0.14, 1.0))
    root = bpy.data.objects.new("RumputKlasterRoot", None)
    bpy.context.collection.objects.link(root)

    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.verify()

    # 7 helai rumput melengkung tebal (lebar pangkal 0.11m, tinggi 0.36..0.58m -> terbaca indah dari 38°!)
    blades = [
        # (ox, oy, yaw, height, bend_out, width)
        (0.00, 0.00, 0.25, 0.56, 0.20, 0.115),
        (-0.14, -0.08, 1.35, 0.46, 0.24, 0.105),
        (0.15, -0.06, -0.85, 0.48, 0.25, 0.105),
        (-0.08, 0.14, 2.35, 0.44, 0.23, 0.100),
        (0.12, 0.13, -2.15, 0.42, 0.22, 0.100),
        (-0.20, 0.04, 3.05, 0.36, 0.26, 0.095),
        (0.04, -0.17, -1.55, 0.38, 0.24, 0.095),
    ]

    for ox, oy, yaw, h, bend, w in blades:
        ca, sa = math.cos(yaw), math.sin(yaw)
        side = Vector((-sa, ca, 0.0))
        fwd = Vector((ca, sa, 0.0))
        base = Vector((ox, oy, -0.03))
        # 3 tingkatan: pangkal lebar -> tengah melengkung -> ujung runcing!
        p0_l = bm.verts.new(base - side * (w * 0.5))
        p0_r = bm.verts.new(base + side * (w * 0.5))
        mid = base + fwd * (bend * 0.45) + Vector((0, 0, h * 0.54))
        p1_l = bm.verts.new(mid - side * (w * 0.34))
        p1_r = bm.verts.new(mid + side * (w * 0.34))
        tip = bm.verts.new(base + fwd * bend + Vector((0, 0, h)))

        # Satu sisi bersih (shader rumput_3d_tinta.gdshader memakai cull_disabled sehingga super ringan 2-sisi!)
        for verts, uvs in [
            ((p0_l, p0_r, p1_r, p1_l), [(0.0, 0.0), (1.0, 0.0), (0.85, 0.55), (0.15, 0.55)]),
            ((p1_l, p1_r, tip), [(0.15, 0.55), (0.85, 0.55), (0.5, 1.0)]),
        ]:
            f = bm.faces.new(verts)
            for lp, uv in zip(f.loops, uvs):
                lp[uv_layer].uv = uv

    mesh = bpy.data.meshes.new("RumputKlaster3D")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("RumputKlaster3D", mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(m_grass)
    for p in obj.data.polygons:
        p.use_smooth = True
    # Normal custom menghadap atas (+Z) agar rumput 3D menyatu mulus dengan warna tanah & bayangan pohon (trik Ghibli/Ravenswatch!)
    mesh.normals_split_custom_set_from_vertices([(0.0, 0.0, 1.0)] * len(mesh.vertices))
    paint_outline_mask(obj, 0.0)
    obj.parent = root

    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_normals=True,
        export_yup=True,
    )
    print("EXPORTED_GRASS:", path)


def build_wayside_rocks_glb(path: Path):
    clear_scene()
    m_stone = make_mat("M_BatuLumut", (0.42, 0.44, 0.36, 1.0))
    root = bpy.data.objects.new("BatuTepiRoot", None)
    bpy.context.collection.objects.link(root)

    bm = bmesh.new()
    specs = [
        ((0.0, 0.0, 0.11), (0.26, 0.22, 0.15), (0.05, -0.08, 0.3)),
        ((0.24, -0.14, 0.07), (0.16, 0.14, 0.10), (-0.1, 0.12, 1.1)),
        ((-0.20, 0.12, 0.06), (0.14, 0.12, 0.09), (0.12, 0.05, -0.6)),
    ]
    for c, (rx, ry, rz), rot in specs:
        ret = bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
        rm = Euler(rot, "XYZ").to_matrix()
        cv = Vector(c)
        for v in ret["verts"]:
            p = Vector((v.co.x * rx, v.co.y * ry, v.co.z * rz))
            if p.z < -0.02:
                p.z *= 0.45
            v.co = cv + (rm @ p)

    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    uv_layer = bm.loops.layers.uv.verify()
    for f in bm.faces:
        for lp in f.loops:
            v = lp.vert.co
            lp[uv_layer].uv = (v.x * 1.4, v.y * 1.4)

    mesh = bpy.data.meshes.new("BatuTepiJalan")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("BatuTepiJalan", mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(m_stone)
    for p in obj.data.polygons:
        p.use_smooth = False
    paint_outline_mask(obj, 0.72)
    obj.parent = root

    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        export_materials="EXPORT",
        export_image_format="NONE",
        export_vertex_color="ACTIVE",
        export_all_vertex_colors=True,
        export_attributes=True,
        export_yup=True,
    )
    print("EXPORTED_ROCKS:", path)


def main():
    build_grass_cluster_glb(OUT_DIR / "rumput_klaster_3d.glb")
    build_wayside_rocks_glb(OUT_DIR / "batu_tepi_jalan.glb")


if __name__ == "__main__":
    main()
