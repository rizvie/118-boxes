"""Builds the macOS icon sizes from the iOS app icon.

iOS masks a full-bleed square into its rounded shape itself. macOS does not:
a Mac icon is expected to arrive already shaped, as a rounded tile inset on a
transparent canvas with a soft shadow beneath (Apple's grid puts an 824px tile
on a 1024px canvas). Shipping the iOS square as-is looks like a sticker that
was never cut out.

Run after make_icon.py, or whenever the iOS icon changes:
    python3 scripts/make_mac_icon.py
"""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
ICONSET = ROOT / "Sources/Assets.xcassets/AppIcon.appiconset"
SOURCE = ICONSET / "icon-1024.png"

CANVAS, TILE = 1024, 824
RADIUS = round(TILE * 0.2237)          # close to macOS's continuous corner
OFFSET = (CANVAS - TILE) // 2


def mac_master() -> Image.Image:
    art = Image.open(SOURCE).convert("RGBA").resize((TILE, TILE), Image.LANCZOS)

    # Supersample the mask so the corners are smooth, not stair-stepped.
    big = Image.new("L", (TILE * 4, TILE * 4), 0)
    ImageDraw.Draw(big).rounded_rectangle(
        (0, 0, TILE * 4 - 1, TILE * 4 - 1), radius=RADIUS * 4, fill=255)
    mask = big.resize((TILE, TILE), Image.LANCZOS)

    canvas = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    shadow_tile = Image.new("RGBA", (TILE, TILE), (0, 0, 0, 90))
    shadow.paste(shadow_tile, (OFFSET, OFFSET + 12), mask)
    canvas = Image.alpha_composite(canvas, shadow.filter(ImageFilter.GaussianBlur(14)))

    tile = Image.new("RGBA", (CANVAS, CANVAS), (0, 0, 0, 0))
    tile.paste(art, (OFFSET, OFFSET), mask)
    return Image.alpha_composite(canvas, tile)


def main() -> None:
    master = mac_master()
    images = []
    for points in (16, 32, 128, 256, 512):
        for scale in (1, 2):
            px = points * scale
            name = f"mac-{points}@{scale}x.png"
            master.resize((px, px), Image.LANCZOS).save(ICONSET / name)
            images.append({"filename": name, "idiom": "mac",
                           "scale": f"{scale}x", "size": f"{points}x{points}"})

    # Keep the iOS entry as it is and replace any previous mac entries.
    contents_path = ICONSET / "Contents.json"
    contents = json.loads(contents_path.read_text())
    contents["images"] = [i for i in contents["images"] if i.get("idiom") != "mac"] + images
    contents_path.write_text(json.dumps(contents, indent=2) + "\n")
    print(f"Wrote {len(images)} mac icon sizes to {ICONSET.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
