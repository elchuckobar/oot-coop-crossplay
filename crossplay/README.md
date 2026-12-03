# Crossplay: Mac (nxnative) + Windows (Fritchii)

This repository is a copy of [carlosxfi/oot-remake-multiplayer-macos](https://github.com/carlosxfi/oot-remake-multiplayer-macos)
(the Squadala! Mac port, network protocol 16; commit in `../UPSTREAM_COMMIT.txt`), which builds on
[daurosk/oot-remake-multiplayer](https://github.com/daurosk/oot-remake-multiplayer). GPL-3.0, see `../LICENSE`.

What this copy adds:

- `.github/workflows/windows-kit.yml`: builds the Windows emulator kit (Fritchii at `lichii/PIN` with
  `lichii/patches`, the co-op server, and the kit from `tools/release/make_kit.ps1`) as a workflow artifact.
  Upstream retired the emulator kit; this builds it from the same code the Mac build uses, so both speak the
  same protocol. Fritchii runs on GPUs without mesh shaders (GTX 10 series) through its compute fallback.
- `crossplay/setup-mac.sh`: one run that builds the puppet pack, the nxnative co-op libraries and the
  "OOT Co-op" launcher on an Apple Silicon Mac.
- The kit's updater points to this repository and `auto_update = no`, so a kit never switches to an upstream
  release with another protocol.
- Upstream workflows are kept unchanged in `upstream-workflows/` (not run here).

Guides (German): [ANLEITUNG-MAC.md](ANLEITUNG-MAC.md), [ANLEITUNG-WINDOWS.md](ANLEITUNG-WINDOWS.md).

No game files, keys, firmware or anything extracted from the game belong in this repository, its issues or its
artifacts (see `../AGENTS.md`).
