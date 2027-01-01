# Checks how a model is put together, before anyone judges how it looks.
#   blender -b --factory-startup -P tools/model_check.py -- <model.glb>
# For each piece: loose = separate lumps in one mesh, stuck = lumps pushed into each other (should be one surface),
# open = edges with nothing behind them (fine on thin cloth only), uv = has a texture layout, flat = layout faces with no area.
import bpy, bmesh, sys
from mathutils.bvhtree import BVHTree
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=sys.argv[sys.argv.index("--") + 1])
T = dict(tris=0, loose=0, stuck=0); bad = []
for o in sorted((o for o in bpy.data.objects if o.type == "MESH" and not o.name.startswith("Icosphere")), key=lambda o: o.name):
    b = bmesh.new(); b.from_mesh(o.data); bmesh.ops.triangulate(b, faces=b.faces)
    uv = b.loops.layers.uv.active; flat = 0
    if uv:
        for f in b.faces:
            p, q, r = (l[uv].uv for l in f.loops)
            flat += abs((q.x-p.x)*(r.y-p.y)-(r.x-p.x)*(q.y-p.y)) < 1e-10
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=.0005); b.faces.ensure_lookup_table()
    seen, lumps = set(), []
    for f in b.faces:
        if f in seen: continue
        seen.add(f); st, lump = [f], []
        while st:
            g = st.pop(); lump.append(g)
            for e in g.edges:
                for h in e.link_faces:
                    if h not in seen: seen.add(h); st.append(h)
        lumps.append(lump)
    trees = []
    for L in lumps[:150]:
        ix, vs, fs = {}, [], []
        for f in L:
            t = []
            for v in f.verts:
                if v not in ix: ix[v] = len(vs); vs.append(v.co.copy())
                t.append(ix[v])
            fs.append(t)
        trees.append(BVHTree.FromPolygons(vs, fs))
    stuck = sum(bool(trees[i].overlap(trees[j])) for i in range(len(trees)) for j in range(i))
    op = sum(len(e.link_faces) == 1 for e in b.edges); n = len(b.faces)
    T["tris"] += n; T["loose"] += len(lumps); T["stuck"] += stuck
    print(f"PIECE {o.name:24} tris {n:5} loose {len(lumps):3} stuck {stuck:3} open {op:4} uv {'yes' if uv else 'NO'} flat {flat}")
    if stuck: bad.append(f"{o.name}: {stuck} stuck")
    if not uv: bad.append(f"{o.name}: no uv")
    b.free()
print("TOTAL", T); print("LOOK AT", "; ".join(bad) or "nothing")
