# Upstream compatibility notes

Refreshed for the isolated engine-update test branch on 2026-12-18. These are source-level observations, not Windows runtime certification.

## Source pin
- Repository: https://github.com/ThePhaseless/Byparr
- Test branch pin: `d2db622b3bed759807cc588756c6e7bad5fc5fd4` (3 December 2026).
- Latest published stable release previously checked: v3.1.1 (5 November 2026).
- Licence: GNU GPL-3.0; preserve upstream `LICENSE` and notices.
- Python requirement: exactly Python 3.14.x.
- Upstream project metadata still reports package version 0.1.0; identify this source snapshot by commit, not package version.
- Dependencies include FastAPI 0.162.*, invisible-playwright >=0.15.0, Playwright 1.64.*, playwright-captcha 0.1.*, Pydantic 2.*, pydantic-settings 2.*, trafilatura 2.3.*, and tzlocal 5.*.

## Reviewed upstream changes
- 4 November 2026: GeoIP and public-egress lookups were memoized where appropriate and warmed during FastAPI startup rather than repeated for every browser launch; failures use retry/backoff behaviour.
- 4 November 2026: timezone lookup errors fall back to the host timezone.
- 5 November 2026: dependency pins were tightened and an invalid `log_level` argument was removed from FastAPI construction.
- 5 November 2026: v3.1.1 changed tini subreaper behaviour for container process management. This is Linux/container-specific, not a Windows fix.
- 3 December 2026: `lxml-html-clean` was updated to 0.4.7 as a security maintenance change.

## HTTP surface and health semantics
The upstream interface includes `GET /`, `GET /health`, `POST /v1`, `POST /load`, `GET /docs`, and `GET /openapi.json`.

**Do not use `/health` as a lightweight process probe.** It performs browser-backed work. The manager should distinguish process state, API reachability (for example `/openapi.json`), and an explicit browser-operation test.

## Windows and integration status
This is a native Windows 11 manager target, not a Docker deployment. The repository currently contains the desktop UI and source-preparation script, but not a completed Windows service supervisor or finished installer. Pinning or downloading upstream source does not prove its browser runtime works on Windows.

Prowlarr's FlareSolverr integration must not be assumed compatible with Byparr's native `POST /v1` schema. Compare current request/response contracts and build an explicit adapter only if required. Jackett support also needs independent end-to-end validation. Both integrations remain experimental until tested.

## Required test gates
1. Prepare source using the exact commit in `UPSTREAM.lock.json`.
2. Install dependencies in an isolated environment using Python 3.14.x.
3. Verify import/startup and `/openapi.json` on Windows 11.
4. Run sequential and concurrent browser requests, including Prowlarr-like traffic.
5. Test browser process exit, pipe closure, timeout handling and recovery.
6. Confirm clean shutdown and no orphan browser processes.
7. Test Prowlarr and Jackett against their actual supported API contracts.
8. Keep the existing stable installation and source backup available for rollback.

This branch is a source-refresh and test-preparation step, not a claim that all gates have passed.
