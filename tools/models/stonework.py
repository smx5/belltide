# Shared tools for everything we build out of stone in Blender. One unit is one stud.
import bpy, math, random
import numpy as np
from mathutils import Vector
PI = math.pi; R = random.uniform
def lin(h): return [((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3294 for c in bytes.fromhex(h)]
def mix(a, b, k): return [x + (y - x) * k for x, y in zip(a, b)]
def paint():
    m = bpy.data.materials.new("m"); m.use_nodes = True; n = m.node_tree; b = n.nodes["Principled BSDF"]
    a = n.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; n.links.new(a.outputs[0], b.inputs["Base Color"]); b.inputs["Roughness"].default_value = .95; b.inputs["Specular IOR Level"].default_value = .08
    return m
def build(name, vs, fs, tint, bevel=0): # tint(centre, normal, number of the loose piece) gives the colour of a face
    me = bpy.data.meshes.new(name); me.from_pydata(vs, [], fs); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); me.materials.append(paint())
    bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
    if bevel: b = o.modifiers.new("b", "BEVEL"); b.width, b.segments, b.limit_method, b.angle_limit = bevel, 1, "ANGLE", .6; bpy.ops.object.modifier_apply(modifier="b")
    root = list(range(len(me.vertices)))
    def find(i):
        while root[i] != i: root[i] = root[root[i]]; i = root[i]
        return i
    for e in me.edges: root[find(e.vertices[0])] = find(e.vertices[1])
    col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
    for p in me.polygons:
        c = tint(p.center, p.normal, find(p.vertices[0]))
        for l in p.loop_indices: col.data[l].color = (*c, 1)
    return o
class Pile:
    def __init__(s): s.v, s.f = [], []
    def hexa(s, c): # 8 corners: four below, four above, both the same way round
        a, b, d, up = (Vector(c[i]) for i in (0, 1, 3, 4))
        if (b - a).cross(d - a).dot(up - a) < 0: c = c[3::-1] + c[:3:-1]
        n = len(s.v); s.v += [tuple(p) for p in c]; s.f += [tuple(n + i for i in q) for q in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7))]
    def block(s, x0, x1, y0, y1, z0, z1, j=.1, lean=0):
        j = min(j, (z1 - z0) * .2); s.hexa([(x + R(-j, j) * .6, y + R(-j, j), z + R(-j, j) * .5) for z in (z0, z1) for x, y in ((x0, y0 + (lean if z == z1 else 0)), (x1, y0 + (lean if z == z1 else 0)), (x1, y1), (x0, y1))])
    def course(s, x0, x1, y0, y1, z0, z1, w=2.7, skip=0): # one row of stones with uneven joints
        n = max(1, round((x1 - x0) / w)); cut = [x0] + [x0 + (x1 - x0) * (i + R(-.18, .18)) / n for i in range(1, n)] + [x1]
        for a, b in zip(cut, cut[1:]):
            if random.random() >= skip: o = R(-.14, .14); s.block(a + .04, b - .04, y0 + o, y1 + o, z0 + .03, z1 - .03)
STONE = [lin(h) for h in ("5d6272", "6b6f7d", "545a6b", "70707a", "626a78")]; MOSS, LEAF, IRON = [lin(h) for h in ("4f5a34", "59643a")], [lin(h) for h in ("3f5a2c", "4c6a33", "5d7a3a", "34492a", "6b6a34")], lin("26252b")
def stone(c, n, k):
    random.seed(k); base = mix(random.choice(STONE), lin("3c4250"), R(0, .35)); wet = max(0, 1 - c.z / 4) * .35
    base = mix(base, lin("363a40"), wet)
    return mix(base, random.choice(MOSS), .75) if n.z > .6 and random.random() < .6 else base


def green(c, n, k): random.seed(k); return mix(random.choice(LEAF), lin("22301c"), R(0, .4))
class Leaves:
    def __init__(s): s.v, s.f = [], []
    def leaf(s, p, n, size, turn):
        n = Vector(n).normalized(); down = Vector((0, 0, -1)); d = (down - n * down.dot(n)); d = d.normalized() if d.length > .1 else Vector((R(-1, 1), R(-1, 1), 0)).normalized()
        w = n.cross(d); d, w = d * math.cos(turn) + w * math.sin(turn), w * math.cos(turn) - d * math.sin(turn); i = len(s.v); q = Vector(p)
        for a, b, c in ((-.1, 0, .05), (.25, .62, .1), (.62, .34, .26), (1.15, 0, .2), (.62, -.34, .26), (.25, -.62, .1), (.35, 0, .3)): s.v.append(tuple(q + d * a * size + w * b * size + n * c * size))
        s.f.extend((i + 6, i + a, i + b) for a, b in ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 0)))

def bake(gear, path, deep=.4): # colour and shade into one picture each, then all of them into one GLB. deep is how light the darkest corner stays
    sc = bpy.context.scene; sc.render.engine = "CYCLES"; sc.cycles.samples = 48; sc.render.bake.margin = 4
    for o in gear:
        for q in gear: q.hide_render = q is not o
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active = o
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.smart_project(angle_limit=1.15, island_margin=.002); bpy.ops.object.mode_set(mode="OBJECT"); pix = []
        for kind in ("AO", "DIFFUSE"):
            im = bpy.data.images.new(o.name + kind, 1024, 1024); im.colorspace_settings.name = "Non-Color" if kind == "AO" else "sRGB"
            nt = o.material_slots[0].material.node_tree; nd = nt.nodes.new("ShaderNodeTexImage"); nd.image = im; nt.nodes.active = nd
            bpy.ops.object.bake(type=kind, **({"pass_filter": {"COLOR"}} if kind == "DIFFUSE" else {})); pix.append(np.array(im.pixels[:]).reshape(-1, 4))
        px = pix[1].copy(); px[:, :3] *= deep + (1.05 - deep) * np.clip(pix[0][:, :1], 0, 1); im.pixels = np.clip(px, 0, 1).ravel().tolist(); im.pack()
        m = bpy.data.materials.new(o.name); m.use_nodes = True; nd = m.node_tree.nodes.new("ShaderNodeTexImage"); nd.image = im; p = m.node_tree.nodes["Principled BSDF"]; p.inputs["Roughness"].default_value = .95; m.node_tree.links.new(nd.outputs[0], p.inputs["Base Color"]); o.data.materials[0] = m
    for q in gear: q.hide_render = False
    bpy.ops.object.select_all(action="DESELECT")
    for o in gear: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_yup=True, use_selection=True, export_vertex_color="NONE", export_image_format="JPEG", export_image_quality=92)


def solid(n, v, m=None):
    bpy.ops.mesh.primitive_cube_add(size=1, location=v[0]); o = bpy.context.object; o.scale = v[1]; mt = bpy.data.materials.new(n); mt.use_nodes = True; mt.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin(v[2]), 1); mt.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1; o.data.materials.append(mt); return o
def lamp(kind, loc, e, col, size, at=(0, 0, 8)):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", kind)); l.data.energy, l.data.color = e, col; l.location = loc; bpy.context.scene.collection.objects.link(l)
    if kind == "SUN": l.data.angle = size
    else: l.data.shadow_soft_size = size
    l.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
