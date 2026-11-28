# Testing what one player sees

Studio gives each test player a separate copy of the client runner in this folder. In a two-player session, that lets one client check the thermal sight while the other checks the normal Ground view. Each reports what happened on its own device.

1. Open the local test place, start **Play**, and look in **Output** for the client TestEZ report. TestEZ is the test runner. The [client entrypoint](init.client.luau) runs the [client specs](../specs-client/README.md) against real cameras, controls and Roblox objects.
2. In the client context, the `ClientTestReport` attribute on `Players.LocalPlayer.PlayerScripts.ClientTests` records the player, discovered cases and results. A successful report has cases and zero failures, skips or errors. Check each client when using **Server & Clients**.
3. To try the roles yourself, open the test panel provided by [HumanTestPanel](HumanTestPanel.luau). For an automated multiplayer scenario, the [server runner](../server/README.md) coordinates the round and the matching client harness observes its part. [Studio walkthrough and scenario procedures](../../../docs/testing.md)

If the operator sees the wrong material but Ground sees the expected building, start with the client spec for thermal presentation and the [client package](../../../src/client/README.md).
