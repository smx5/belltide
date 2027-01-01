# Starter for a Belltide model. Run without a window:
#   blender -b --factory-startup -P tools/blender_model.py -- <out folder> <name>
# Writes <name>.glb and a picture, <name>.png. Copy this file for a real model and replace build().
import bpy, sys, math, os
out, name = sys.argv[sys.argv.index("--") + 1:][:2]
os.makedirs(out, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(n, rgb, rough=0.6, metal=0.0):
    m = bpy.data.materials.new(n); m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*rgb, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    return m

def skin(n, joints, bones, m):
    """A body grown round a skeleton: joints = [(x, y, z, thickness)], bones = [(a, b)]. Use for creatures, never stacked boxes."""
    me = bpy.data.meshes.new(n); me.from_pydata([j[:3] for j in joints], bones, []); ob = bpy.data.objects.new(n, me)
    bpy.context.collection.objects.link(ob); bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    ob.modifiers.new("Skin", "SKIN")
    for v, j in zip(me.skin_vertices[0].data, joints): v.radius = (j[3], j[3])
    me.skin_vertices[0].data[0].use_root = True
    s = ob.modifiers.new("Sub", "SUBSURF"); s.levels = s.render_levels = 1
    d = ob.modifiers.new("Low", "DECIMATE"); d.ratio = 0.5 # chunky, flat faces: the Belltide look
    for x in list(ob.modifiers): bpy.ops.object.modifier_apply(modifier=x.name)
    me.materials.append(m); return ob

def build():
    hide = mat("Hide", (0.05, 0.05, 0.075))
    skin("Hound", [(0,0,3,.75),(0,-1.6,3.3,.95),(0,1.7,2.9,.55),(0,-2.7,4.1,.5),(0,-3.5,4.2,.55),(0,-4.6,3.9,.28),
        (.7,-1.7,1.7,.34),(.75,-1.9,.2,.22),(-.7,-1.7,1.7,.34),(-.75,-1.9,.2,.22),(.6,2,1.6,.32),(.6,1.7,.2,.2),(-.6,2,1.6,.32),(-.6,1.7,.2,.2),(0,3.4,3.6,.14)],
        [(0,1),(0,2),(1,3),(3,4),(4,5),(1,6),(6,7),(1,8),(8,9),(2,10),(10,11),(2,12),(12,13),(2,14)], hide)

build()
tris = sum(len(p.vertices) - 2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons)
bpy.ops.export_scene.gltf(filepath=os.path.join(out, name + ".glb"), export_format="GLB", export_yup=True)
sc = bpy.context.scene
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (11, -12, 6.5)
look = bpy.data.objects.new("Look", None); look.location = (0, -0.5, 2.5); sc.collection.objects.link(look)
c = cam.constraints.new("TRACK_TO"); c.target = look
for loc, e, col in (((6, -8, 10), 1500, (1, .85, .65)), ((-8, 6, 8), 1800, (.5, .5, 1))):
    l = bpy.data.objects.new("L", bpy.data.lights.new("L", "AREA")); l.data.energy, l.data.color, l.data.size = e, col, 4
    l.location = loc; sc.collection.objects.link(l); t = l.constraints.new("TRACK_TO"); t.target = look
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (.16, .14, .24, 1)
sc.render.engine = "CYCLES"; sc.cycles.samples = 12; sc.cycles.use_denoising = False
sc.render.resolution_x, sc.render.resolution_y = 640, 400
sc.render.filepath = os.path.join(out, name + ".png"); bpy.ops.render.render(write_still=True)
print("MODEL", name, "triangles", tris)
