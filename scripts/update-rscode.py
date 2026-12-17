#!/usr/bin/env python3
"""Update the pinned RSCode release from upstream nix/release.json."""

import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = ROOT / "pkgs/rscode/package.nix"
RELEASE_URL = "https://raw.githubusercontent.com/rokartur/rscode/main/nix/release.json"
SYSTEMS = ("x86_64-linux", "aarch64-linux")


def main() -> None:
    request = urllib.request.Request(
        RELEASE_URL,
        headers={"User-Agent": "nixos-config-rscode-updater"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        release = json.load(response)

    version = release.get("version")
    hashes = release.get("hashes")
    if not isinstance(version, str) or not re.fullmatch(r"[0-9]+(?:\.[0-9]+)+", version):
        raise SystemExit("Upstream release.json contains an invalid version.")
    if not isinstance(hashes, dict):
        raise SystemExit("Upstream release.json does not contain a hashes object.")

    for system in SYSTEMS:
        if not isinstance(hashes.get(system), str):
            raise SystemExit(f"Upstream release.json is missing the {system} hash.")
        if not re.fullmatch(r"sha256:[0-9a-fA-F]{64}", hashes[system]):
            raise SystemExit(f"Upstream supplied an invalid SHA-256 hash for {system}.")

    content = PACKAGE.read_text()
    version_pattern = r'(?m)^  version = "[^"]+";'
    if re.search(version_pattern, content) is None:
        raise SystemExit("Could not find the package version declaration.")
    updated = re.sub(
        version_pattern,
        f'  version = "{version}";',
        content,
        count=1,
    )

    for system in SYSTEMS:
        pattern = (
            rf'("{re.escape(system)}" = \{{\n'
            rf'(?:(?!^    }};).)*?^      hash = ")[^"]+(";)'
        )
        updated, count = re.subn(
            pattern,
            lambda match: match.group(1) + hashes[system] + match.group(2),
            updated,
            count=1,
            flags=re.MULTILINE | re.DOTALL,
        )
        if count != 1:
            raise SystemExit(f"Could not update the hash for {system}.")

    if updated != content:
        PACKAGE.write_text(updated)
        print(f"Updated RSCode package to {version}.")
    else:
        print(f"RSCode is already up to date ({version}).")


if __name__ == "__main__":
    main()
