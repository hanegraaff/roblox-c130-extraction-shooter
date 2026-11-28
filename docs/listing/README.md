# C-130 Assault listing package

Open [index.html](index.html) from a local checkout and select the thumbnails to review the proposed Roblox listing. Use the [desktop preview](previews/desktop.jpg), [phone preview](previews/phone.jpg) and [small-card review](previews/card-sizes.jpg) to compare the title, role descriptions and image framing.

## Creator Dashboard slots

In Creator Dashboard, open the intended experience, then choose **Configurations → Places** and open the start place. Use this order for the detail-page carousel.

| Dashboard slot | File | Source |
| --- | --- | --- |
| Basic Settings → Name and Description | [Listing copy](listing-copy.txt) | Enter **C-130 Assault** as the name and paste from the hook through the controls line as one description. The start place and experience share these fields. |
| Icon → Upload image | [Square icon](exports/icon.png) | AI-generated promotional art |
| Thumbnails → Experience Detail Page, first | [The matchup](exports/01-matchup.jpg) | AI-generated promotional art |
| Thumbnails → Experience Detail Page, second | [Under the flight path](exports/02-ground.jpg) | Ground gameplay captured in Roblox Studio |
| Thumbnails → Experience Detail Page, third | [Through the thermal sight](exports/03-thermal.jpg) | C-130 operator gameplay captured in Roblox Studio |
| Thumbnails → Experience Detail Page, fourth | [Launcher ready at Vesper Radar](exports/04-launcher.jpg) | Ground gameplay captured with touch controls in Roblox Studio |
| Thumbnails → Experience Detail Page, fifth | [Cover breaks](exports/05-gunship.jpg) | AI-generated promotional art |

Copy each image’s alt text from the [export manifest](exports/manifest.json). For extra discovery variants, the two promotional banners can also go in **Thumbnails → Home Page**. The icon is 512 × 512 pixels. Each wide image is 1920 × 1080 pixels and under 3 MB. [Roblox icon specifications](https://create.roblox.com/docs/production/publishing/experience-icons) · [Roblox thumbnail specifications](https://create.roblox.com/docs/production/publishing/thumbnails)

The Ground and thermal images come from one active P33 round. The launcher image comes from the P29 three-client run with an equipped launcher and simulated iPhone controls. [P33 capture notes](../../plans/33-rewrite-readmes.md#gameplay-captures) · [P29 verification](../../plans/29-rocket-launcher-model.md#completion-record)

The preview files are for local review. The authorized public release includes saving the listing, confirming that media pass moderation and checking the live page on desktop and phone. [Public release plan](../../plans/35-public-launch.md)

## Edit and rebuild

Edit [listing.json](source/listing.json) to change the copy, image order or alt text. The original icon, matchup and thermal art plates live beside the [ImageGen prompts and reference paths](source/prompts.json). The script adds the banner wordmarks during export so the art plates stay editable. The [export manifest](exports/manifest.json) records the source and hash of each export and the Git revision of each Studio gameplay capture.

From the repository root, run the exporter with the pinned Pillow dependency in a virtual environment. The commands use the macOS command-line tools Python, which reported 3.9.6 during the export check. On another platform, use a Python installation supported by the Pillow pin.

```sh
/usr/bin/python3 -m venv build/listing-venv
build/listing-venv/bin/python -m pip install -r docs/listing/source/requirements.txt
build/listing-venv/bin/python docs/listing/source/export.py
build/listing-venv/bin/python docs/listing/source/export.py --check
```

The final command compares the rebuilt preview page, copy, image exports and manifest with the files on disk. Reopen the preview at desktop and phone widths after changing the copy or images.
