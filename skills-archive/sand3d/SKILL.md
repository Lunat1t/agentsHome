---
name: "sand3d"
description: "Create and edit procedural 3D models with the sand3d Python library over Blender bpy. Use when the user requests CAD-like parts, assemblies, articulated models, or GLB, URDF, USDA, OBJ, or STL exports using sand3d."
---

# sand3d

Use the `sand3d` Python library to describe 3D geometry as short, named programs over Blender's `bpy`.

## Authoring rules

- Write `import sand3d as s3d`; do not use wildcard imports or raw `bpy`/`bmesh` for geometry when the task calls for sand3d.
- Lengths default to millimetres. State dimensions as named parameters and derive related dimensions rather than repeating measurements.
- Build each distinct part in its own function around its origin. Put an assembly's plan first, place each part in its parent's frame once, and return `s3d.assembly(...)`.
- Select faces and edges by the names produced by their creating operation or by direction. Avoid hand-computed mesh indices and coordinates.
- Use frames and `s3d.at`, `s3d.local`, `s3d.bbox`, `s3d.grid`, `s3d.ring`, or `s3d.along` for placement and repetition. Use `s3d.copy` before reusing geometry consumed by an operation.
- For articulated models, place the part first, then define a joint on the parent frame. Build at rest and use `s3d.pose` for movement.
- Export by extension with `s3d.export(model, "name.glb")`; supported formats include GLB, URDF, USDA, OBJ, and STL.
- Read [the API reference](references/api.md) for exact verbs and signatures. For multi-part models, follow [assembly guidelines](references/guidelines.md). See [the washing machine example](examples/washing_machine.py).

## Runtime setup

The upstream library requires Blender's `bpy` module. Its documented setup supports Python 3.13 with Blender 5.2 LTS or Python 3.11 with Blender 4.5 LTS; Python 3.12 is unsupported. Install `sand3d` into the active project's environment (`pip install sand3d` or `uv add sand3d`) when the user asks to run or export a model. Do not install into the system Python. Check the project's existing environment and dependencies first.

## Source

This skill packages the API notes, modeling guidelines, and example from [Sandflow-ai/sand3d](https://github.com/Sandflow-ai/sand3d), licensed under Apache-2.0. Upstream documentation: https://sand3d.sandflow.ai/.
