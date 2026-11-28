# Military Outpost exports

This folder is the handoff between the [editable Blender depot](../../blender/military-outpost/README.md) and its [Roblox import](../../imports/military-outpost/README.md). Start with the assembled FBX to see the whole building. Open an individual wall family to see how its shape changes under damage. A **proxy** is simpler geometry used to decide where a player or shot can pass.

| Files | Contract |
| --- | --- |
| `outpost-assembly-v1.fbx`, `outpost-assembly-v1.obj` | Pristine building, furniture and outdoor dressing; named components preserve assembled placement |
| `panel-library-v1.fbx` | Canonical panel appearance meshes and collision proxies, identified by catalog names |
| `<family>-<state>.obj` | Six material/shape families in Pristine/Light/Heavy/Total; Total intentionally contains no panel triangles |
| `<family>-<state>-collision.obj` | Explicit authoritative-proxy candidates, separate from cosmetic detail |
| `<family>-fragment-1.obj` … `-4.obj` | Four material-matched bounded fragment meshes per family |
| `kit-<family>.fbx`, `kit-<family>.obj` | Eight semantic reusable props, each merged to one export mesh with a floor-centered local pivot |
| [materials.mtl](materials.mtl) | OBJ material names and relative base-color texture paths |
| [material-map.json](material-map.json) | Baked PNGs and explicit roughness/metalness/emission constants |
| `textures/*.png` | Twelve original 512×512 images, also packed into the source `.blend` |

The [panel catalog](../../blender/military-outpost/panel-catalog.json) supplies
dimensions, center pivots, state/proxy/fragment paths and the v2 identity
migration. It preserves all 25 original Outpost panel IDs/pivots while
declaring fixed apertures and one additional partition. Wall-family canonical
dimensions are 16×1×8 studs; layered roofing is 16×1×16. Face axes are X/Z,
thickness is Y. Assembly roof instances rotate those local face coordinates.
Do not infer a new panel identity from an FBX object name alone.

[reusable-kit.json](../../blender/military-outpost/reusable-kit.json) records
the utility lamp, louver vent, pallet, sealed case, stocked rack, complete
workbench/tool board, command console and chair. It maps each editable source
component to the one-mesh export and records dimensions and triangle counts.
Each reusable pivot is centered in X/Y at the evaluated bounds, with its base
at source `Z=0`.

One source unit equals one stud. OBJ retains source Z-up/front −Y coordinates.
FBX exports −Z forward/Y up; the intended Roblox local mapping is `(X, Z, −Y)`.
The assembly's intended world center is `(144, 0, 164)`. Clean Blender FBX
round trips check identities, dimensions, triangle/material assignments and
UVs; this is local format validation, not Roblox import acceptance.


The [approved source](../../../docs/evidence/p16/human-approval.json) identifies the artwork used for these exports. For exact file sizes, hashes and material assignments, consult the [package lock](../../blender/military-outpost/package-lock.json).
