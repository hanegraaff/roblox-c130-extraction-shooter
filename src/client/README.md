# What each player sees and controls

Roblox runs a copy of this package on each player's device. It reads input, draws the heads-up display (HUD), positions the camera and plays local sounds and effects. This is why the Ground team sees the building's painted walls while the operator sees the same building in dark grayscale.

## Follow the player from lobby to battlefield

The client entrypoint attaches the local controllers to the round state that the server shares with players. `RoundPanel` shows how many players are waiting and derives the countdown from the shared server deadline when enough players join. The previous result stays visible while the next lobby fills. Roblox renders the pedestal's native **Deploy Now** prompt, and `TheaterSpectating` handles the TV interaction for following a teammate. [Client entrypoint](init.client.luau) · [RoundPanel](RoundPanel.luau) · [Server prompt owner](../server/LobbyDeploymentPrompt.luau) · [TheaterSpectating](TheaterSpectating.luau)

- **On Ground**, [GroundInput](GroundInput.luau) handles local aiming and controls. [GroundCombatController](GroundCombatController.luau) sends equipment and firing requests to the server. When a player enters a compact room, [GroundIndoorCamera](GroundIndoorCamera.luau) draws the camera closer and restores the player's outdoor view on exit.
- **In the C-130**, [ThermalCameraController](ThermalCameraController.luau) handles panning, aiming and switching sights. [ThermalCosmetics](ThermalCosmetics.luau) controls which scenery details appear in that player's thermal view. Ground players in the same round keep their own view.
- **After an impact**, [WeaponImpactEffects](WeaponImpactEffects.luau) turns a server-reported contact into a local effect. [WeaponAudio](WeaponAudio.luau) handles the sound. The hit and its damage are decided in the [server package](../server/README.md).

If a touch button is hard to reach, follow it from the on-screen control to its input handler here. If the button works but the server rejects the action, follow the request into the corresponding server runtime. The [client Studio tests](../../tests/studio/specs-client/README.md) exercise actual interfaces and cameras.
