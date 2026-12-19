---
title: "Документация"
status: review
---

# Документация


| Документ | Аудитория / источник истины |
|---|---|
| Root README | User/developer: measured features, minimum OS, build and launch; sync actual release/version |
| User Guide | Owner: profiles, SSH, versions, routes, Explorer, safety/unknown outcome, limitations |
| Developer guide | module contracts, build/test commands, migration and logging |
| Changelog | Release deltas and supported matrices, known limitations with evidence |
| Blueprint | Project requirements and decisions; distinguish AS-IS and TO-BE |

Owner accepts product/ADR; developer updates relevant requirements, scenarios, contracts, test evidence and TODO when behavior changes. No credentials or user filesystem listing in screenshots/examples. On release compare docs with verified version and capability matrix; mark deferred options. New feature requires ID, linked acceptance and status; changes to scope/security/storage need ADR. [Roadmap](../80-roadmap/roadmap.md).
