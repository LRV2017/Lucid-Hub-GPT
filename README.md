# Lucid Hub GPT

**Lucid Hub 1.0.0** is a modular Luau developer companion for Roblox Studio and experiences you own or are explicitly authorized to test.

> **Scope:** This repository is not an exploit executor. It does not ship live-game cheats, executor injection, anti-cheat bypasses, hidden remote hooks, third-party purchase spoofing, or tools that disrupt other players. Its diagnostics and simulations are opt-in and operate inside an owned development experience.

## Status

This project is being built from scratch. The initial release prioritizes a polished, configurable UI shell and safe, testable developer tools. Features are labelled by implementation and compatibility status; no placeholder operation is reported as successful.

## Design

- Deep charcoal surfaces with a restrained purple undertone.
- Seven live accent presets: Violet, Cyan, Rose, Amber, Emerald, Ice, and Mono.
- Draggable window, sidebar navigation, search, notifications, keyboard shortcuts, and responsive sizing.
- RightShift toggles visibility; Ctrl+K focuses search; Escape closes transient panels.
- Reduced-motion and low-effects settings.

## Supported environment

- Roblox Studio test sessions and LocalScripts within experiences you own or are authorized to test.
- Standard Roblox Luau APIs only.
- No executor-specific globals or injected runtime APIs are required.

## Planned modules

| Area | Initial scope |
|---|---|
| Core / lifecycle | Single initialization, cleanup registry, safe module boundaries |
| UI / navigation | Window, sidebar, search, notifications, theme and scale controls |
| Session diagnostics | Place/universe IDs, player count, elapsed session, client performance snapshot where available |
| Instance explorer | Read-only inspection of explicitly selected instances in the current place |
| Remote monitor | Opt-in instrumentation for remotes you own, using explicit wrapper calls in your own code |
| Purchase test lab | Local test adapter that simulates app-level callbacks; never represents a real Roblox purchase |
| Catalog / passes | Developer-supplied manifest and metadata display; no undocumented enumeration |
| Music | Authorized Roblox audio asset IDs only; no ripping or bundled copyrighted tracks |
| Game registry | Verified metadata and clear per-game status; no empty game exploit pages |
| Configuration | Theme, keybind, favorites, UI scale and profile persistence where supported |

## Project structure

```
src/
  Bootstrap.client.lua
  Core/
  UI/
  Components/
  Navigation/
  Modules/
    Session/
    Visuals/
    Diagnostics/
    InstanceExplorer/
    RemoteMonitor/
    PurchaseLab/
    Catalog/
    Music/
    GameRegistry/
  Themes/
  Config/
  Shared/
docs/
tests/
```

## Development

The source is organized as Roblox Luau modules. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for integration details and [docs/FEATURE-MATRIX.md](docs/FEATURE-MATRIX.md) for tested/partial/unavailable status.

## Safety and data handling

Remote inspection is passive and limited to instrumentation explicitly placed in code you control. Purchase testing uses a local adapter and never calls or fakes Roblox Marketplace completion signals. The project does not collect credentials, cookies, authentication tokens, or private player data.

## License

A license has not yet been selected. Do not assume this repository grants permission to redistribute third-party assets.
