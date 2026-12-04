# Testing checklist

## Automated-in-Studio smoke test

After importing the project, run this from the Studio client Command Bar:

\`\`\`lua
local tests = require(game:GetService("Players").LocalPlayer.PlayerScripts.LucidHub.Tests.SmokeTests)
assert(tests())
\`\`\`

The smoke test checks configuration validation, Janitor cleanup, local purchase simulation, explicit remote logging, catalog search, session snapshot shape, and audio queue insertion. It does not play audio or contact Marketplace services.

## Import

1. Install the Rojo toolchain.
2. From the repository root, run `rojo build -o LucidHub.rbxlx`.
3. Open the generated place or connect Rojo to a blank Studio test place.
4. Confirm `Bootstrap.client.lua` is under `StarterPlayer > StarterPlayerScripts`.

## UI smoke test

- Confirm the Lucid window appears once.
- Drag the title bar and verify the window follows the pointer.
- Verify Home, Visuals, Session, Explorer, Remote Monitor, Purchase Lab, Catalog, Experience Registry, Music, Feature Status, and Settings navigate.
- Verify sidebar search filters page labels.
- Verify RightShift hides/shows the window.
- Verify Ctrl+K focuses search.
- Verify Escape releases search focus.
- Verify minimize, restore, and close/reopen behavior.
- Check all seven accent presets and low-effects preference.
- Check 80%, 100%, and 115% scaling on the target screen resolution.

## Module tests

- **Session:** confirm place ID, universe ID, player count, uptime, and optional performance values render without errors.
- **Explorer:** browse Workspace and other roots; select a child and move to its parent; ensure there are no mutation controls.
- **Remote monitor:** in a private test place, add a manual `Record` call beside a remote call in code you own; verify only explicit records appear.
- **Purchase Lab:** submit invalid IDs, valid IDs, and each supported item type; confirm output always says SIMULATED and no Marketplace prompt opens.
- **Catalog:** add test-only manifest records, search by name/ID, and sort by price; confirm an empty manifest reports zero items.
- **Music:** add a known audio asset you are allowed to use; verify add, play, pause, resume, next, previous, stop, and permission failure behavior.
- **Cleanup:** destroy the LocalScript or remove the player; ensure the ScreenGui and Sound instance are removed and connections stop firing.

## Release gate

Do not mark a module engine-tested until all applicable checks pass in Studio. Attach the Studio version, test place context, device resolution, and any failure logs to the release notes.