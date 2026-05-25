# Upstream tracking

This document specifies which upstream version of DefectDojo this fork is based on, and how to sync.

## Upstream sources

| Component | Upstream repo | Pinned version | Last sync |
|---|---|---|---|
| `django-DefectDojo` | https://github.com/DefectDojo/django-DefectDojo | `2.41.4` | TBD by F2 |

## How to sync upstream

Run `scripts/sync-upstream.sh` to fetch DefectDojo into `./build/upstream/django-DefectDojo` at the pinned tag.

The script:
1. Reads pinned versions from this file (parsed from the table).
2. Clones the repo (`--depth 1 --branch <tag>`) into `./build/upstream/`.
3. Verifies SHA-256 of the source archive against `UPSTREAM_CHECKSUMS.txt` (created in F2).

## How to bump a version

1. Edit the table above with the new pinned version.
2. Run `scripts/sync-upstream.sh` to fetch.
3. Apply Physeter overlay patches from `overlay/` (introduced in F2).
4. Run full migration test against a fresh database.
5. Commit table + checksums file change.

## Why pinned versions, not branches

DefectDojo has a migration story that doesn't always survive going back and forth. Pinning lets Physeter test each bump in DEV before promoting the central instance.
