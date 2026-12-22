"""Offline vendor refresh. Only the two selected files at the pinned revision are read."""
import json
from pathlib import Path
import subprocess
import sys
root = Path(__file__).resolve().parents[1]
spec = json.loads((root / ".github/business-api.json").read_text())
for source, target in spec["copies"].items():
    ref = spec["commit"] + ":" + source
    data = subprocess.check_output(["git", "-C", sys.argv[1], "show", ref], text=True)
    for old, new in spec["rename"].items():
        data = data.replace(old, new)
    text = '" Vendored from business-api (MIT). See LICENSES-THIRD-PARTY.txt.\n' + data
    path = root / target
    if "--check" in sys.argv:
        if path.read_text() != text:
            raise SystemExit("Vendor drift in " + target)
    else:
        path.write_text(text)
