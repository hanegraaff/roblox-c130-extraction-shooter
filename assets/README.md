# Game art and world assets

When you walk from the lobby into a round, the art you see comes from several places in this folder. The layout supplies positions, the building models supply what those places look like, and the server adds the behavior. To see how those pieces fit together, follow one asset from the artist's desk into the game.

## Follow the Salt Flats Hangar

1. **Edit the scene.** The artist works on the shell, fighters, stairs and gallery in Blender. The scene also has lights and saved camera views for reviewing the model. [Hangar scene and tour](blender/plane-hangar/README.md)
2. **Export the geometry.** A GLB is a portable 3D file. The assembled export carries the hangar and its furnishings, and separate exports hold the damage variants. [Hangar exports](exports/plane-hangar/)
3. **Bring it into Roblox.** Studio imports the geometry as meshes. The import record preserves the scale, orientation, placement and Roblox asset IDs needed to reproduce the building. This is where you can check why the doors face the center of the map. [Salt Flats import guide](imports/salt-flats/README.md)
4. **Place it in a round.** Rojo includes the game-ready models in the place file. The server installs the hangar on its site and can restore it when a round ends. [Stored models](models/README.md) · [World layout](world/README.md)

## Find the right source

| Folder | What you can change or learn here |
| --- | --- |
| [blender](blender/) | Editable scenes for the landmarks, aircraft, lobby and handheld props. Start here for a change to a model's shape or paint. |
| [exports](exports/) | Portable geometry, review renders and, for some props, the Roblox model itself. The [medkit](exports/medkit/README.md) shows how to identify the version the game uses. |
| [imports](imports/) | Native Studio import records, placement data and directly mapped scenery. The [district guide](imports/districts/README.md) identifies the stock trees, cacti and roadside props. |
| [models](models/README.md) and [world](world/README.md) | Templates the server can copy and the level data that tells it where things belong. |
| [presentation](presentation/) | Material palettes used by the operator's thermal view. Ground players see the original painted buildings. |

## Register an asset

Use the [asset manifest](manifest.json) to trace a game object back to its source, license, local file and any uploaded Roblox asset ID. Record the actual owner for uploaded content. Changes to a model, texture or export also need updated file hashes where the manifest tracks them. The [game mapping](../default.project.json) is the definitive list of which files enter the release place.

<details>
<summary>Manifest fields for an asset contributor</summary>

| Field | Meaning |
| --- | --- |
| `id` | Unique stable internal name |
| `kind` | World, model, mesh, texture, animation, audio, editable source, material or catalog |
| `source` | Original source URL or description of local authoring |
| `author` | Author/owner attribution |
| `license` | Actual license or project-owned statement; never guess |
| `local_path` | Repository-relative source/export path, or null for cloud-only material |
| `roblox_asset_id` | Actual uploaded numeric ID as a string, or null |
| `upload_owner` | Actual account/group owner, or null until uploaded |
| `sha256` | Required lowercase content digest for every Blender source/export file; optional for legacy primitive assets |

</details>

For simple authored Roblox parts in a `.model.json` file, store the pose in `CFrame`. The first three numbers give the position in studs and the remaining nine give the orientation. This example places an unrotated part four studs above the origin.

```json
"CFrame": [0, 4, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]
```

Run `python3 scripts/check_repository.py` from the repository root to check paths and manifest coverage. The [artifact checker](../scripts/inspect_build.py) inspects the built place. Open it in Studio to check the model at player scale.

## Thermal presentation for buildings

A Ground player can see a painted door frame and an operator can see its dark silhouette. Both need to see through the same open doorway. Review a building once at avatar height and again from both aircraft sights.

- Keep the frame, solid walls, roof, large attached details and each damage stage readable. Separate shapes can handle collision and shot checks for a decorative mesh.
- Use `ThermalNonCover` on independently placed decorations or fragments that would otherwise conceal a visible player. Attach details that belong to a wall to its damage state so they disappear when that section falls.
- Keep exposed players white and the thermal scenery dark. An imported model can use a `ThermalBrightness` value between 0 and 1. For a legacy mesh texture, `ThermalSurfacePalette` names a shared palette and `ImportMaterialKey` selects the matching surface. Check the normal Ground materials again after switching roles. [Thermal presentation code](../src/client/ThermalCosmetics.luau)
- In Studio, compare a player behind a wall, in an open doorway and behind a newly damaged panel. Check movement and shots through the opening, then start a new round and inspect the restored wall. [Studio testing procedures](../docs/testing.md)
