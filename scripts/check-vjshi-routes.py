#!/usr/bin/env python3
"""Validate VJshi rule syntax, format parity, scope, and route scenarios."""

from __future__ import annotations

import re
from pathlib import Path


REPO_ROOT = Path(__file__).resolve().parent.parent
SOURCE = REPO_ROOT / "sources" / "vjshi-direct-domains.txt"
SHADOWROCKET = REPO_ROOT / "rules" / "shadowrocket" / "vjshi-direct.list"
MIHOMO = REPO_ROOT / "rules" / "mihomo" / "vjshi-direct.yaml"
PLAIN = REPO_ROOT / "rules" / "domains" / "vjshi-direct.txt"

DOMAIN_PATTERN = re.compile(
    r"^(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+"
    r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$"
)
PRIMARY_RULE = ("DOMAIN-SUFFIX", "vjshi.com")


def parse_source() -> list[tuple[str, str]]:
    records: list[tuple[str, str]] = []
    for line_number, raw_line in enumerate(SOURCE.read_text(encoding="utf-8").splitlines(), 1):
        line = raw_line.split("#", 1)[0].strip()
        if not line:
            continue
        fields = line.split()
        assert len(fields) == 2, f"source line {line_number}: expected TYPE DOMAIN"
        kind, domain = fields[0], fields[1]
        assert kind in {"DOMAIN", "DOMAIN-SUFFIX"}, f"source line {line_number}: {kind}"
        assert DOMAIN_PATTERN.fullmatch(domain), f"source line {line_number}: {domain}"
        records.append((kind, domain))
    assert len(records) == len(set(records)), "source inventory contains duplicate rules"
    return [PRIMARY_RULE] + sorted(set(records) - {PRIMARY_RULE}, key=lambda item: (item[1], item[0]))


def parse_shadowrocket() -> list[tuple[str, str]]:
    records: list[tuple[str, str]] = []
    for line in SHADOWROCKET.read_text(encoding="utf-8").splitlines():
        if not line or line.startswith("#"):
            continue
        kind, domain = line.split(",", 1)
        records.append((kind, domain))
    return records


def parse_mihomo() -> list[tuple[str, str]]:
    records: list[tuple[str, str]] = []
    for line in MIHOMO.read_text(encoding="utf-8").splitlines():
        stripped = line.strip()
        if not stripped.startswith("- '") or not stripped.endswith("'"):
            continue
        kind, domain = stripped[3:-1].split(",", 1)
        records.append((kind, domain))
    return records


def matches(host: str, records: list[tuple[str, str]]) -> bool:
    host = host.lower().rstrip(".")
    for kind, domain in records:
        if kind == "DOMAIN" and host == domain:
            return True
        if kind == "DOMAIN-SUFFIX" and (host == domain or host.endswith("." + domain)):
            return True
    return False


def main() -> None:
    expected = parse_source()
    shadowrocket = parse_shadowrocket()
    mihomo = parse_mihomo()
    plain = [line for line in PLAIN.read_text(encoding="utf-8").splitlines() if line]

    assert expected[0] == PRIMARY_RULE, "first rule must cover the VJshi root suffix"
    assert shadowrocket == expected, "Shadowrocket output differs from source inventory"
    assert mihomo == expected, "Mihomo output differs from source inventory"
    assert plain == [domain for _, domain in expected], "plain-domain output differs from source"
    assert len(plain) == len(set(plain)), "plain-domain output contains duplicates"

    forbidden_broad_rules = {
        ("DOMAIN-SUFFIX", "aliyuncs.com"),
        ("DOMAIN-SUFFIX", "oss-cn-shanghai.aliyuncs.com"),
        ("DOMAIN-SUFFIX", "oss-cn-hangzhou.aliyuncs.com"),
        ("DOMAIN-SUFFIX", "soboten.com"),
    }
    assert not forbidden_broad_rules.intersection(expected), "shared provider scope is too broad"

    scenarios = {
        "vjshi.com": True,
        "www.vjshi.com": True,
        "api.vjshi.com": True,
        "restatic.vjshi.com": True,
        "mp4.vjshi.com": True,
        "future-service.vjshi.com": True,
        "vjshi.soboten.com": True,
        "vjshi-data-online-upload.oss-cn-shanghai.aliyuncs.com": True,
        "vjshi-personal-picture-online.oss-cn-hangzhou.aliyuncs.com": True,
        "evilvjshi.com": False,
        "vjshi.example.com": False,
        "soboten.com": False,
        "other.soboten.com": False,
        "oss-cn-shanghai.aliyuncs.com": False,
        "other-bucket.oss-cn-shanghai.aliyuncs.com": False,
        "hm.baidu.com": False,
        "www.googletagmanager.com": False,
        "static.howxm.com": False,
    }
    for host, expected_match in scenarios.items():
        actual_match = matches(host, expected)
        assert actual_match == expected_match, (
            f"route scenario failed for {host}: expected {expected_match}, got {actual_match}"
        )

    print(
        f"Validated {len(expected)} rules across 3 formats and {len(scenarios)} route scenarios"
    )


if __name__ == "__main__":
    main()
