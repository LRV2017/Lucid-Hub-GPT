# Feature coverage matrix

Status meanings:

- **Complete** — implemented in source; still requires an in-Studio run before release.
- **Partial** — useful foundation exists, but integration or validation remains.
- **Unavailable** — intentionally not implemented.

| Feature | Status | Notes |
|---|---|---|
| Modular bootstrap and cleanup | Complete | Guarded initialization; Janitor cleanup |
| Draggable window and navigation | Complete | Standard Roblox GUI APIs |
| Searchable sidebar | Complete | Filters page navigation |
| RightShift visibility toggle | Complete | Local UI visibility |
| Ctrl+K search focus | Complete | Local keyboard shortcut |
| Minimize and close controls | Complete | Close hides; keybind reopens |
| Seven accent themes | Partial | Palette and live refresh; full component restyling needs visual QA |
| UI scaling | Partial | UIScale-based proportional layout; visual QA at target resolutions pending |
| Notifications | Complete | Bounded local queue and toast UI |
| Camera FOV preference | Complete | Local camera only; no saved profile |
| Center reticle | Complete | Local UI cosmetic |
| Session snapshot | Complete | Place/universe IDs, player count, uptime, optional stats |
| Instance explorer | Partial | Read-only roots, child filter, summary; no deep lazy tree yet |
| Remote monitor | Partial | Manual instrumentation only; not an automatic event logger |
| Purchase test lab | Complete | Local simulated BindableEvent only |
| Developer catalog | Partial | Searchable manifest display; no remote enumeration |
| Audio player | Partial | Queue and controls; permissions and playback require Studio verification |
| Experience registry | Partial | Searchable UI and verified-entry framework; empty until maintained by the project owner |
| Top 100 live popularity ranking | Unavailable | No current ranking was retrieved for this build; no unverified popularity order is claimed |
| Per-game automation / cheat modules | Unavailable | Not included; no third-party gameplay manipulation |
| Persistent profiles / filesystem | Unavailable | JSON helpers only; no executor filesystem or automatic persistence |
| Executor capability detection | Unavailable | No executor runtime support |
| Live-game cheats / exploit movement | Unavailable | Excluded from this developer toolkit |
| Aim assistance / hitbox manipulation / ESP cheats | Unavailable | Excluded from this developer toolkit |
| Purchase spoofing against live experiences | Unavailable | Not implemented |
| Automatic hidden remote interception | Unavailable | Not implemented |

## Validation state

Source has been committed, but this environment does not run Roblox Studio or the Luau runtime. No feature is represented as engine-tested yet. Follow [TESTING.md](TESTING.md) before publishing a release.