# One leaf for leaves in the air, white so the game can dye it. One unit is one stud, seen from both sides.
#   blender -b --factory-startup -P tools/models/leaf.py -- <file.glb>
import bpy, sys
V = [(0, -.55, 0), (.2, -.28, .05), (.27, .05, .07), (.13, .38, .02), (0, .62, -.1), (-.13, .38, .02), (-.27, .05, .07), (-.2, -.28, .05), (0, 0, -.04)]
F = [(8, i, (i + 1) % 8) for i in range(8)]
bpy.ops.wm.read_factory_settings(use_empty=True)
m = bpy.data.meshes.new("Leaf"); m.from_pydata(V, [], F); o = bpy.data.objects.new("Leaf", m); bpy.context.scene.collection.objects.link(o)
bpy.ops.export_scene.gltf(filepath=sys.argv[sys.argv.index("--") + 1], export_format="GLB", export_yup=True)
