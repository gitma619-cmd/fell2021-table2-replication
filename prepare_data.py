"""Prepare the two Table 2 inputs. Only missing files use the configured Release."""
import hashlib
import shutil
import sys
import tempfile
from pathlib import Path
from urllib.request import urlopen

RELEASE = "https://github.com/YOUR_OWNER/YOUR_REPO/releases/download/YOUR_TAG"
DATA = Path(__file__).resolve().parents[1] / "data"
SHA256 = {
    "ERCOT_Final.dta": "aec9f0eca2c934bd72fc9a1df01c822de245c55f9c9b195712b80d0e177853ae",
    "MISO_Final_short.dta": "378e8fe1d13e5da4517575e80ab892e7522f79c9de8029befa450a8c95a69685",
}


def verify(path, expected, name):
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    actual = digest.hexdigest()
    if actual != expected:
        raise ValueError(f"SHA-256 mismatch for {name}. Expected {expected}, got {actual}. "
                         "Check the Release and move any incorrect local file aside before retrying.")


def prepare(messages):
    DATA.mkdir(exist_ok=True)
    for name, expected in SHA256.items():
        target = DATA / name
        if target.exists():
            verify(target, expected, name)
            messages.append(f"Verified local data/{name}")
            continue
        if "YOUR_" in RELEASE:
            raise ValueError(f"Missing data/{name}. Set RELEASE in code/prepare_data.py "
                             "or supply an authorized local copy.")
        messages.append(f"Downloading {name} from {RELEASE}")
        # Stage on the same filesystem. Failed transfers never become inputs.
        with tempfile.TemporaryDirectory(dir=DATA) as staging:
            part = Path(staging) / (name + ".part")
            with urlopen(RELEASE.rstrip("/") + "/" + name, timeout=120) as source, part.open("wb") as out:
                shutil.copyfileobj(source, out, length=1024 * 1024)
            verify(part, expected, name)
            part.replace(target)
        messages.append(f"Verified and saved data/{name}")


if __name__ == "__main__":
    messages = []
    try:
        prepare(messages)
        status = "OK"
    except (OSError, ValueError) as exc:
        messages.append(str(exc))
        status = "FAILED"
    report = "\n".join([status] + messages) + "\n"
    if len(sys.argv) > 1:
        Path(sys.argv[1]).write_text(report, encoding="utf-8")
    else:
        print(report, end="")
    sys.exit(int(status != "OK"))

