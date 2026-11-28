"""Render the offline listing and export Roblox-ready media from the reviewed sources.

Run with requirements.txt installed. The exports preserve entire gameplay frames,
use a separately editable wordmark on the art, and require no network access.
Pass --check to render in memory and compare with the delivered package.
"""

from __future__ import annotations

import argparse
import hashlib
from html import escape
from io import BytesIO
import json
from pathlib import Path
from string import Template

from PIL import Image, ImageDraw, ImageFont, ImageOps


SOURCE = Path(__file__).resolve().parent
PACKAGE = SOURCE.parent
REPO = PACKAGE.parents[1]
ICON_SIZE = (512, 512)
THUMBNAIL_SIZE = (1920, 1080)
MAX_BYTES = 3_000_000
FONT_PATH = SOURCE / "fonts/BarlowCondensed-ExtraBoldItalic.ttf"
SAMPLING = Image.Resampling.LANCZOS


def wordmark(image: Image.Image, title: str, accent: str) -> None:
    """Typeset the two title lines over the upper-left sky in the art plates."""
    designation, name = title.upper().split(maxsplit=1)
    draw = ImageDraw.Draw(image)
    draw.rectangle((135, 80, 211, 88), fill=accent)
    for text, size, top, color in [
        (designation, 159, 110, "#F4F5ED"),
        (name, 117, 240, accent),
    ]:
        font = ImageFont.truetype(str(FONT_PATH), size)
        draw.text(
            (131, top),
            text,
            fill=color,
            font=font,
            anchor="lt",
            stroke_width=2,
            stroke_fill="#10232C",
        )


def image_export(item: dict, size: tuple[int, int], title: str) -> bytes:
    """Render an icon, art plate or full gameplay frame as PNG or JPEG."""
    with Image.open(REPO / item["source"]) as original:
        source = ImageOps.exif_transpose(original).convert("RGB")
        if size == ICON_SIZE:
            result = ImageOps.fit(source, size, method=SAMPLING)
        elif item["type"] == "Studio gameplay":
            result = ImageOps.pad(source, size, method=SAMPLING, color="#0B1219")
        else:
            result = ImageOps.fit(source, size, method=SAMPLING)
            wordmark(result, title, item["color"])

    output = BytesIO()
    if size == ICON_SIZE:
        result.save(output, "PNG", optimize=True)
    else:
        result.save(output, "JPEG", quality=94, optimize=True, subsampling=0)
    data = output.getvalue()
    if len(data) >= MAX_BYTES:
        raise ValueError(f"{item['export']} must stay under {MAX_BYTES:,} bytes")
    return data


def thumbnail(item: dict, first: bool) -> str:
    """Return a labeled control with the content used when it is selected."""
    file = escape(f"exports/{item['export']}")
    pressed = str(first).lower()
    title = escape(item["title"])
    label = escape(item["label"])
    alt = escape(item["alt"])
    kind = escape(item["type"])
    return (
        f'<button type="button" aria-pressed="{pressed}" aria-controls="featured" '
        f'data-export-path="{file}" data-alt="{alt}" data-kind="{kind}" data-label="{title}">\n'
        f'            <img src="{file}" width="1920" height="1080" alt="">\n'
        f'            <span>{label}</span>\n'
        f'          </button>'
    )


def render_preview(copy: dict) -> bytes:
    """Render the file-openable preview and escape all editable text fields."""
    lead = copy["media"][0]
    fields = {
        key: escape(copy[key]) for key in ("title", "hook", "ground", "operator", "controls")
    }
    fields.update(
        icon=escape(copy["icon"]["export"]),
        icon_alt=escape(copy["icon"]["alt"]),
        lead=escape(lead["export"]),
        lead_alt=escape(lead["alt"]),
        lead_type=escape(lead["type"]),
        lead_title=escape(lead["title"]),
        thumbnails="\n          ".join(
            thumbnail(item, index == 0) for index, item in enumerate(copy["media"])
        ),
    )
    return Template((SOURCE / "index.template.html").read_text()).substitute(fields).encode("utf-8")


def render_copy(copy: dict) -> bytes:
    """Produce copy ready to review alongside the name and description fields."""
    return (
        f"{copy['title']}\n\n{copy['hook']}\n\n"
        f"GROUND TEAM\n{copy['ground']}\n\n"
        f"C-130 OPERATOR\n{copy['operator']}\n\n{copy['controls']}\n"
    ).encode("utf-8")


def render_package() -> dict[Path, bytes]:
    """Render file bytes and an audit manifest binding captures and exports by hash."""
    listing = json.loads((SOURCE / "listing.json").read_text())
    outputs = {PACKAGE / "index.html": render_preview(listing), PACKAGE / "listing-copy.txt": render_copy(listing)}
    manifest = []
    images = [(listing["icon"], ICON_SIZE)] + [(item, THUMBNAIL_SIZE) for item in listing["media"]]
    for item, size in images:
        file = PACKAGE / "exports" / item["export"]
        data = image_export(item, size, listing["title"])
        if file in outputs:
            raise ValueError(f"duplicate export file {file.name}")
        outputs[file] = data
        manifest.append({
            "export": str(file.relative_to(PACKAGE)),
            "size": list(size),
            "bytes": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
            "type": item.get("type", "AI promotional art"),
            "alt": item["alt"],
            "source": item["source"],
            "source_sha256": hashlib.sha256((REPO / item["source"]).read_bytes()).hexdigest(),
            **({"revision": item["revision"]} if "revision" in item else {}),
        })
    outputs[PACKAGE / "exports/manifest.json"] = (json.dumps(manifest, indent=2) + "\n").encode("utf-8")
    return outputs


def main() -> None:
    """Write the listing package, or exit nonzero if a delivered file differs."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="compare rendered bytes with the package")
    options = parser.parse_args()
    outputs = render_package()
    stale = []
    for file, data in outputs.items():
        if options.check:
            if not file.is_file() or file.read_bytes() != data:
                stale.append(str(file.relative_to(PACKAGE)))
        else:
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(data)
    if stale:
        raise SystemExit("Missing or stale outputs: " + ", ".join(stale))
    verb = "Verified" if options.check else "Rendered"
    print(f"{verb} {len(outputs)} listing files, including {len(outputs) - 3} media exports.")


if __name__ == "__main__":
    main()
