# Version 1.1 candidate evidence

These observations use the integrated source at `063fb677654ce84a4b1b711ca7140b751b75573f` in Roblox Studio `0.748.0.7481526`. The local document streamed the test mapping on port `34872`. Read the candidate receipt for artifact hashes, production isolation and cloud asset inventory. [Candidate receipt summary](candidate.json) · [Loaded source comparison](studio-source-parity.json) · [Acceptance and rollback record](../../../plans/40-v1-1-release-candidate.md#completion-record)

The default desktop run started with one actual Studio client and added a second at the waiting-player check. Its two clients used the production match flow and the full 120-second replay. The supplemental desktop visual run used controlled camera positions and shortened the replay to 18 seconds. Both runs passed 10 integrated cases, 224 native server cases and 30 native smoke cases on each actual client. [Default desktop report](studio-desktop-default.json) · [Desktop capture run](studio-desktop-captures.json)

The first phone attempt logged a smoke report timeout before device setup. A fresh two-client run passed all native smoke cases and exercised a single native touch press on the pedestal. It captured the lobby and live Ground play. Its operator case stopped when the disposable probe looked for touch weapon controls inside the desktop HUD. A separate SDK launch produced one of the two requested clients. The reports retain the failed and unrun cases. [Initial phone attempt](studio-phone-first-attempt.json) · [Native touch and Ground run](studio-phone-touch.json) · [Operator capture startup](studio-phone-operator-first-attempt.json)

## Captures

All captures use the same integrated candidate. The desktop viewport was 1081 × 653 with graphics set to Automatic. The phone captures used Studio’s 568 × 320 compact landscape preset with touch emulation, a 567 × 299 game viewport and Level03 graphics. The Ground camera followed the live aircraft from a fixed outdoor position. Both thermal lenses used an eye at `(216, 140, 288)` and focus at `(360, 0, 66)` in studs. The weapon selections supplied their own fields of view. Resizing the exported images preserves the original framing.

The phone operator panels are supplemental visuals from one actual client in Studio Operator preview, with a positioned R15 target. A native touch press on **105mm** switched the preview from 30° to 40°. The two-client desktop run supplies the live operator meter, actual Ground target and authoritative weapon-switch evidence. The solo preview started with the emulator enabled and reported 26 of 30 client smoke cases at a 1 × 1 camera viewport before the viewport recovered. The preview receipt preserves that result, the rendered observations and restoration of the Edit document. [Phone Operator preview receipt](studio-phone-operator-preview.json)

The optional ordinary solo follow-up passed 224 of 224 server cases and had no client report after 94.58 seconds. That client check remains unverified. The tester restored the original runners, cleared the temporary fixtures and returned the simulator and graphics settings to their starting values. [Solo follow-up](studio-solo-followup.json)

| View | Desktop | Simulated phone |
| --- | --- | --- |
| Loaded lobby bust during the countdown | [Bust](desktop-bust.jpg) | [Bust](phone-bust.jpg) |
| Red Deploy Now pedestal and sign | [Pedestal](desktop-pedestal.jpg) | [Pedestal](phone-pedestal.jpg) |
| Ground avatar and aircraft health, with rifle ammo | [Ground](desktop-ground.jpg) | [Ground](phone-ground.jpg) |
| Dark lobby exterior and white target at 30° | [30mm](desktop-operator-30mm.jpg) | [30mm preview](phone-operator-30mm.jpg) |
| Same operator pose at 40° | [105mm](desktop-operator-105mm.jpg) | [105mm preview](phone-operator-105mm.jpg) |
