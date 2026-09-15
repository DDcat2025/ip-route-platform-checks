#!/usr/bin/env python3
"""Build all VJshi direct-rule formats from one reviewed source inventory."""

from __future__ import annotations

import os
import re
import tempfile
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parent.parent
SOURCE = REPO_ROOT / "sources" / "vjshi-direct-domains.txt"
SHADOWROCKET_OUTPUT = REPO_ROOT / "rules" / "shadowrocket" / "vjshi-direct.list"
MIHOMO_OUTPUT = REPO_ROOT / "rules" / "mihomo" / "vjshi-direct.yaml"
PLAIN_OUTPUT = REPO_ROOT / "rules" / "domains" / "vjshi-direct.txt"

VALID_KINDS = {"DOMAIN", "DOMAIN-SUFFIX"}
DOMAIN_PATTERN = re.compile(
    r"^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+"
    r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$"
)
PRIMARY_RULE = ("DOMAIN-SUFFIX", "vjshi.com")


def parse_source() -> list[tuple[str, str]]:
    records: set[tuple[str, str]] = set()
    for line_number, raw_line in enumerate(SOURCE.read_text(encoding="utf-8").splitlines(), 1):
        line = raw_line.split("#", 1)[0].strip()
        if not line:
            continue

        fields = line.split()
        if len(fields) != 2:
            raise ValueError(f"{SOURCE}:{line_number}: expected TYPE DOMAIN")

        kind, domain = fields[0].upper(), fields[1].lower().rstrip(".")
        if kind not in VALID_KINDS:
            raise ValueError(f"{SOURCE}:{line_number}: unsupported rule type {kind}")
        if not DOMAIN_PATTERN.fullmatch(domain):
            raise ValueError(f"{SOURCE}:{line_number}: invalid domain {domain}")

        record = (kind, domain)
        if record in records:
            raise ValueError(f"{SOURCE}:{line_number}: duplicate rule {kind} {domain}")
        records.add(record)

    if PRIMARY_RULE not in records:
        raise ValueError(f"{SOURCE}: missing required rule {' '.join(PRIMARY_RULE)}")

    return [PRIMARY_RULE] + sorted(records - {PRIMARY_RULE}, key=lambda item: (item[1], item[0]))


def atomic_write(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        mode="w", encoding="utf-8", dir=path.parent, delete=False
    ) as handle:
        handle.write(content)
        temporary_path = Path(handle.name)
    os.replace(temporary_path, path)


def build_shadowrocket(records: list[tuple[str, str]]) -> str:
    header = [
        "# NAME: VJshi Direct",
        "# FORMAT: Shadowrocket remote rule-set payload",
        "# POLICY: assign DIRECT when importing this rule-set",
        "# SOURCE: sources/vjshi-direct-domains.txt",
    ]
    rules = [f"{kind},{domain}" for kind, domain in records]
    return "\n".join(header + rules) + "\n"


def build_mihomo(records: list[tuple[str, str]]) -> str:
    header = [
        "# NAME: VJshi Direct",
        "# FORMAT: Mihomo classical rule-provider payload",
        "# POLICY: assign DIRECT in the main rules section",
        "payload:",
    ]
    rules = [f"  - '{kind},{domain}'" for kind, domain in records]
    return "\n".join(header + rules) + "\n"


def build_plain(records: list[tuple[str, str]]) -> str:
    return "\n".join(domain for _, domain in records) + "\n"


def main() -> None:
    records = parse_source()
    atomic_write(SHADOWROCKET_OUTPUT, build_shadowrocket(records))
    atomic_write(MIHOMO_OUTPUT, build_mihomo(records))
    atomic_write(PLAIN_OUTPUT, build_plain(records))
    print(f"Generated {len(records)} VJshi direct rules in 3 formats")


if __name__ == "__main__":
    main()
