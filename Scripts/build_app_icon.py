"""Package the catalog's macOS images with iconutil for the command-line build."""

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


source, output = map(Path, sys.argv[1:])
images = json.loads((source / "Contents.json").read_text())["images"]

with tempfile.TemporaryDirectory(suffix=".iconset") as iconset:
    for image in images:
        if image["idiom"] != "mac" or "filename" not in image:
            continue
        scale = image["scale"]
        suffix = "" if scale == "1x" else f"@{scale}"
        filename = f"icon_{image['size']}{suffix}.png"
        shutil.copyfile(source / image["filename"], Path(iconset) / filename)
    subprocess.run(["iconutil", "-c", "icns", "-o", output, iconset], check=True)
