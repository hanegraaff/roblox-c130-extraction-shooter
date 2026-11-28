# Models the server places in the game

Imagine a fresh round starting after the last team destroyed the hangar roof. The server needs an intact building to start from. Rojo puts the models in this folder into **ServerStorage.Assets**, a private shelf of originals. The server makes working copies and places them in **Workspace**, the world players see.

| Model | How it is used |
| --- | --- |
| [C-130 body](C130.model.json) and [painted skin](C130PaintedSkin.rbxm) | The server combines the body, flight markers and painted exterior into the aircraft. Its visible shape and the surfaces used to check shots serve different purposes. |
| [Depot launcher](DepotLauncher.model.json) | The same model can rest on a floor or sit in a player's hands. Named points mark where it touches the ground, where to grip it and where its visible launch effect starts. |
| [Salt Flats Hangar](SaltFlatsHangar.rbxm) and [panel variants](SaltFlatsPanelVariants.rbxm) | The building starts intact. As a panel takes damage, the server can install the corresponding pieces with a visible opening. Vesper, Sandbreak and the Seedship also have building and damage models here. |
| [Military Outpost](MilitaryOutpost.model.json) and [material panels](MaterialPanels.model.json) | The depot combines permanent stairs and furnishings with replaceable wall and roof sections. A damaged wall can open a route while the stairs remain usable. |

The [game mapping](../../default.project.json) also places the [exported medkit](../exports/medkit/README.md) on the same shelf. To change the look of a model, find its editable source in the [asset guide](../README.md) and regenerate its game version. To change when it appears or resets, follow the [server package tour](../../src/server/README.md).
