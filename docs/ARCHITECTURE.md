# Architecture

## Runtime model

Lucid Hub runs as a standard Roblox LocalScript in a place you own or are authorized to test. The project is mapped by Rojo into `StarterPlayerScripts`; no executor injection or executor-specific globals are used.

## Layers

- **Bootstrap** creates services once, handles startup errors, and owns teardown.
- **Core** contains lifecycle cleanup, validated runtime preferences, theme values, and notifications.
- **UI** contains reusable primitives and the navigable application shell.
- **Modules** contain isolated diagnostics and developer utilities.
- **Shared** contains feature metadata shared by the UI and project tooling.

## Lifecycle

Every long-lived object should expose `Destroy()` or `Cleanup()`. The Janitor runs cleanup in reverse registration order. Module failures are isolated at bootstrap boundaries; cleanup errors are reported rather than silently swallowed.

## Remote monitoring

RemoteMonitor deliberately does not install metamethod hooks, monkey-patch Roblox APIs, inspect executor environments, or automatically capture unrelated traffic. Instrument only calls in code you own:

```lua
local monitor = require(path.To.RemoteMonitor).new()

local function sendMatchRequest(remote, matchId)
    monitor:Record(remote, "Outbound", matchId)
    remote:FireServer(matchId)
end
```

The example is an explicit record call added beside your own code. Never use captured arguments to replay or manipulate traffic in an experience you do not control.

## Purchase test lab

PurchaseLab emits a local BindableEvent with `Status = "SIMULATED"`. It does not call MarketplaceService, fire Roblox purchase completion signals, mint currency, or grant entitlements. Use the emitted event to test your own UI states and mocked analytics.

## Catalog manifest

Roblox does not provide a supported general-purpose API for arbitrary experiences to enumerate every gamepass or developer product. Populate `CatalogManifest.lua` with IDs and metadata maintained by the experience owner. Missing data should remain missing rather than being fabricated.

## Music

MusicPlayer creates a Sound in SoundService and accepts numeric Roblox audio asset IDs supplied by the developer. Playback depends on Roblox asset permissions, availability, and the experience's audio configuration. The repository includes no audio files.

## Configuration

Preferences are validated in memory. JSON import/export helpers are provided so a host project can choose a persistence mechanism. This client package does not claim filesystem access or automatic cross-session persistence.

## Extension rules

1. Keep features modular and provide teardown for every connection, task, and Instance.
2. Label compatibility honestly.
3. Never call a feature complete until it has been tested in a Roblox Studio session.
4. Keep diagnostics read-only by default.
5. Do not add exploit injection, anti-cheat bypass, unauthorized remote manipulation, purchase spoofing, or disruptive player targeting.
