# P34 — Prepare the C-130 Assault Roblox page

**Depends on** P27–P31. **Requirements** R31. [Roadmap](../roadmap.md#mvp-completion) · [Requirements](../requirements.md)

A player scanning Roblox on a phone can see the two roles and understand the hook in seconds.

## Work

- Use the exact title **C-130 Assault**. Write the short hook and description in an energetic arcade voice. A starting line to test is “One gunship. One ground crew. Bring the plane down before it finds you.” Match the final text to the tested experience and controls.
- Capture actual gameplay from the candidate showing the plane from Ground, the thermal view over destructible cover, and a launcher or medkit moment. Create an original square icon, **AI-generated wide banner images**, and thumbnail variants. Use the game’s aircraft, environment and colors as visual references so the artwork is recognizable beside the screenshots.
- Lead with an image that makes the matchup clear at a glance. Use the next images to show each role’s view. Coordinate the palette and typography across the icon and banners and keep the subjects readable in small crops. Keep editable artwork, final exports, banner generation provenance, gameplay capture revisions and listing copy together.
- Check Creator Dashboard’s current upload slots, dimensions and crop previews at production time. Prepare a polished desktop and phone listing preview for the owner. P35 owns the live listing change.

## Acceptance

1. **A1 · Content review.** Read the hook and description beside the real screenshots under the exact title **C-130 Assault**. A new reader can name both roles and their objectives. Confirm the copy describes available features and supported devices.
2. **A2 · Visual review.** Preview the complete page with its icon, AI-generated banners, gameplay screenshots and thumbnails at phone and desktop sizes. Check that the artwork and copy read together, the focal subjects survive the actual listing crops, and each export loads from the delivery package. Record the selected art and copy.

Run the applicable [project checks](../docs/testing.md) and record the source revision, environment and observed results for each criterion.

## Documentation

Give the owner a short file-to-listing-slot guide. Identify which images are AI-generated promotional art and which are captures of the tested game.

## Completion record

### 2026-11-28 · Listing preview and source package

The selected title is **C-130 Assault**. The description opens with “One gunship. One ground crew. Bring the plane down before it finds you.” It explains the Ground win by bringing down the plane and the operator win by eliminating Ground or running out the clock. It names the 2–10 player range and desktop mouse and keyboard and mobile touch controls. [Selected copy](../docs/listing/listing-copy.txt)

The selected detail-page order is the illustrated matchup, Ground under the flight path, the operator’s thermal sight, the equipped launcher on touch, and the illustrated bunker breach. The large shark-mouth aircraft is the square icon. The two banners also provide Home Page variants. Built-in ImageGen produced the original illustration plates. The separately typeset wordmarks, exact prompts, reference paths, capture revisions and file hashes are part of the editable package. [Creator Dashboard file guide](../docs/listing/README.md) · [Media manifest](../docs/listing/exports/manifest.json) · [ImageGen prompts](../docs/listing/source/prompts.json)

| Criterion | Verification and observed result |
| --- | --- |
| A1 · Content review | The independent tester read both role descriptions against the current runtime and checked all three Studio capture identities. The Ground and thermal captures share the active P33 round at `fc8febb13d25189d21d9c28a42f9f4525af5990d`. The Vesper Radar touch capture came from the three-client P29 run on `14e0056f0c01ed8a087e68e870c132e511c98e77`. The subsequent Depot placement correction affects a separate pickup. [Ground and thermal capture notes](33-rewrite-readmes.md#gameplay-captures) · [Launcher capture notes](29-rocket-launcher-model.md#completion-record) |
| A2 · Visual review | In Chrome 158.0.8127.89 on macOS 27.2.1 arm64, all seven image elements decoded and all five gallery choices passed at 1280 × 900, 390 × 844 and 320 × 720 without horizontal overflow. The tester exercised Tab, Enter and Space and verified the displayed image, source label, alt text, download target and single selected control. The 150 × 150 icon, 224 × 126 cards and 320 × 180 banners kept the focal subjects readable. The 512 × 512 PNG and five 1920 × 1080 JPEGs loaded from the offline package. The largest export is 714,633 bytes. [Desktop preview](../docs/listing/previews/desktop.jpg) · [Phone preview](../docs/listing/previews/phone.jpg) · [Small-card review](../docs/listing/previews/card-sizes.jpg) · [Browser report](../docs/listing/previews/browser-check.json) |

The signed-in Creator Dashboard showed the start place’s shared name and description, the **Icon** upload control and separate **Home Page** and **Experience Detail Page** thumbnail tabs. The package uses the current documented square and 16:9 formats. The selected media were reviewed locally using those frames. Upload, moderation and the live desktop and phone page checks remain in P35. [Roblox icon specifications](https://create.roblox.com/docs/production/publishing/experience-icons) · [Roblox thumbnail specifications](https://create.roblox.com/docs/production/publishing/thumbnails) · [Public release plan](35-public-launch.md)

`build/listing-venv/bin/python docs/listing/source/export.py --check` with Pillow 11.3.0 reproduced nine files byte for byte, including all six media exports. A disposable changed export failed the check. The technical writer verified the file-to-slot guide and rebuild instructions, linked the package from the root guide and release runbook, and checked the relative links.

`python3 scripts/verify.py` passed on package commit `12a9427d96d2666d7298b6391909eabd8f85f08e`, with 101 unit, 103 integration, 27 tooling and 81 asset tests. Both generated place hashes matched the P29 Studio candidate. This package changes listing media and documentation. The six-case, three-client P29 acceptance supplies the integrated runtime evidence. [P29 final verification](29-rocket-launcher-model.md#completion-record)

The package is available for review in [PR #96](https://github.com/hanegraaff/roblox-c130-extraction-shooter/pull/96), based on the accepted launcher candidate in PR #95. [Open the local preview](../docs/listing/index.html)
