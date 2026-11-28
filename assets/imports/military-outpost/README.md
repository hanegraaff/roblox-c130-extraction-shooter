# Rebuilding the military Outpost in Roblox

The finished depot has visible shelves and wall panels, invisible surfaces that block shots, and openings a player can move through. This folder records how Studio imported each piece of the Blender model. An **import receipt** identifies the source file, Roblox asset IDs and measurements, so rebuilding the place brings back the same pieces at the same size.

Start with the assembly receipt to look up a part, then use the material records to find its finish. The [stored templates](../../models/README.md) show how the server uses the finished building. The [Blender tour](../../blender/military-outpost/README.md) shows the original rooms and their art.

<details>
<summary>Import records and reconstruction commands</summary>

| Record | Purpose |
| --- | --- |
| `assembly-fbx-receipt-v1.json` | Observed assembly MeshIds, native transforms, dimensions and actual package/owner identity |
| `library-glb-receipt-v2.json` | Observed material-split library nodes, MeshIds, transforms and package revision |
| `panel-library-materials-v2.glb` / `.json` | Equivalent derivative and measured source/node/material/UV/texture mapping |
| `material-textures-v2.json` | Twelve actual source-bound PNG color-map references and owner IDs |
| `construction-v2.json` | Normalization fits, object classification, panel counts, receipt hashes and remaining native acceptance |
| `native-mesh-requests-v1.json` | Exact mesh/fidelity profile requests and use counts |
| `native-mesh-profiles-v1.rbxm` / `.json` | Genuine engine constructor payload bank and public native roundtrip receipt |

Roblox user **2227341845** owns assembly package **73311045122621 revision 1**
and material-library package **126055228085421 revision 2**. The latter uses a
material-split GLB derivative after the FBX import lost material boundaries.
Its generator preserves every approved triangle and corner UV, maps source
`(X, Y, Z)` to Roblox `(X, Z, −Y)`, and converts UV `(U, V)` to `(U, 1−V)` for glTF.
Each source-object/material split remains identifiable. Native receipts record
actual importer transforms; normalization fits their scale/rotation/translation.
Do not infer scale from a format convention or substitute new IDs.

The twelve repaired PNG color maps preserve original texture bytes and are
assigned to white MeshParts through SurfaceAppearance. Source roughness,
metalness and emission scalar values remain attributes/metadata; equivalent
SurfaceAppearance scalar maps are not supplied. Material finish therefore needs
explicit A6 review. Source equivalence and reference validation do not prove
actual Roblox texture loading, UV orientation or identical PBR appearance.

The compiler also writes a readable material contract onto each
SurfaceAppearance: MaterialMetadataVersion 1, MaterialKey, CompiledColorMap,
CompiledNormalMap, CompiledRoughnessMap, CompiledMetalnessMap and
CompiledColorPngSha256. Ordinary server/client code uses shared `AssetMaterial`
for those attributes and never reads protected map slots/Content variants.
Compiler and artifact/Edit audits compare the real slots, metadata and approved
receipt. Actual Instance-based preload remains separate loading evidence.

MeshId and target Size alone do not reconstruct MeshPart intrinsic size or
collision data. The managed native bank contains 407 genuine engine-created
profiles: 87 PreciseConvexDecomposition and 320 Box, all with Automatic render
fidelity, covering 2,332 template uses. The compiler preserves actual InitialSize,
PhysicalConfigData, PhysicsData and AeroMeshData bytes. Pinned Lune decodes the
local RBXM without fetching cloud data; Python verifies request/receipt/bank
hashes and exact profile coverage before writing model definitions. Opaque bytes
are copied, not synthesized from normalized dimensions or source-format units.

Five readable attributes (NativeGeometryVersion, NativeMeshId, NativeMeshSize,
NativeCollisionFidelity and NativeRenderFidelity) bind public runtime checks to
that construction data. Shared AssetMesh validates public MeshSize and fidelity;
that does not prove rendered bounds, UV appearance, actual collision contacts or
replication. Source `ee19deb5` now passes its ordinary one-client 173-server/10-client
baseline, including constructor/preflight/floor fixtures; all 2,256 actual-client
Outpost MeshParts pass public AssetMesh validation. That limited runtime proof
and a corrected exterior view do not establish complete visual/physics/multiplayer
acceptance. Previous pre-constructor observations remain historical.

Check the committed reconstruction without uploading or changing files:

```sh
python3 scripts/p17_assets.py
python3 scripts/p17_library_glb.py
python3 scripts/p17_compile_outpost.py
python3 scripts/verify.py
```

To reproduce the derivative and managed templates from these same receipts:

```sh
python3 scripts/p17_library_glb.py --write
python3 scripts/p17_compile_outpost.py --write-managed
python3 scripts/check_repository.py
python3 scripts/verify.py
```

`p17_normalize.py --assembly <receipt> --output build/<report>.json` separately
exposes assembly normalization for review. Regeneration does not upload assets,
change the approved Blender source or authorize publication. New import receipts or
art revisions need matching manifest provenance and source-specific validation.

The output models live in [`assets/models`](../../models/README.md). Stable
structure, material panels, panel attachments and non-cover cosmetics have
explicit classifications. The depot has 26 panels, including one interior partition. Pristine/Light
keep panel dressing; Heavy/Total remove it. Only correctly owned PanelAttachment
MeshParts receive the 64-stud dimension / 32-stud canonical half-envelope
construction allowance, while ordinary geometry retains the 40-stud default. Exact rectangle proxies own cover,
and material fragments use the shared bounded lifecycle. The operator thermal
owner locally hides only non-cover art; ground views retain furnishings.

[Integrated Studio checks and owner review](../../../plans/17-integrate-military-outpost.md#final-native-outpost-acceptance-2026-11-20)

</details>
