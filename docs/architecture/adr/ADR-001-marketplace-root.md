---
type: adr
title: "ADR-001: Install the marketplace plugin from the repository root"
description: Keep skills, agents and hooks in the installed payload across clients.
domain: packaging
status: accepted
id: ADR-001
timestamp: 2026-12-30T04:15Z
tags: [marketplace, packaging]
related: [CONTRIBUTING.md]
---

# ADR-001 — Install from the repository root

## Context

A clean Codex install of the subdirectory plugin reported success but copied only
the manifests. Its skills, agents and hooks were directory symlinks pointing
outside the source directory. The Claude validator also skipped those links.

## Decision

Set the marketplace source to `./`. Keep the original directories at the root
and retain the subdirectory manifests for compatibility. Both clients can
install the root with real directories. CI checks the source and all versions.

## Alternatives and consequences

Copying the library into the subdirectory would create a second source to
maintain. A generated distribution would require an extra build before local
installs. Root installs also copy repository documentation, so use a clean
checkout for local marketplaces. Verify a release in empty client caches.
