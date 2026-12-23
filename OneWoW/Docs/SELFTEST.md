# Self-test (`/1wdt selftest`)

An opt-in smoke test for the suite. It opens each load unit's main surface, checks that it shows, takes a screenshot, runs the unit's own checks, and records every new Lua error, `ADDON_ACTION_BLOCKED` / `ADDON_ACTION_FORBIDDEN`, taint and secret-value problem. Results go to the DevTool SavedVariables, then the UI reloads so the file is written.

It ships in every release but does nothing in normal play: the registry is a table, and the command only exists when `OneWoW_Utility_DevTool` is enabled (it ships disabled).

## Run it

| Command | Effect |
|---|---|
| `/1wdt selftest` or `/1wdt selftest all` | Every area, mount step first, `ah` and `vendor` last |
| `/1wdt selftest bags mail` | Only the named areas |
| `/1wdt selftest list` | Print the registered area names |

`ah` and `vendor` skip unless the auction house or a merchant window is already open. The test never opens them; a person (or the test PC, with the mount's own buttons) does.

## Registering an area

Each load unit lists a `SelfTest.lua` last in its TOCs. Core keeps that file in `UI/Test/`. QoL, AltTracker, DevTool, and the other load units list root `SelfTest.lua`. Leftover `UI/Test/SelfTest.lua` copies in QoL and AltTracker, and `GUI/Test/SelfTest.lua` in DevTool, are not loaded by those TOCs. It calls:

```lua
OneWoW.SelfTest.Register(area, openFn, closeFn, frameGetter, opts)
```

| Argument | Meaning |
|---|---|
| `area` | Unique key, lowercase |
| `openFn(tab)` | Show the surface. Return `false, reason` when a precondition is missing (the step skips) |
| `closeFn()` | Hide it again |
| `frameGetter(tab)` | The surface: a Frame, or a table whose `IsShown()` says whether it is up |
| `opts.tabs` | Optional `function() return { names } end`; one step per name |
| `opts.checks` | Optional list of `{ name, run }`; `run()` returns `true`, or `false, reason` |

`OneWoW.SelfTest.HubSection(moduleName[, tab])` returns the four values for a hub module (`alttracker`, `notes`, `trackers`, `qol`, `catalog`), so those units register in one line. Standalone areas also exist: `bags`, `mail`, `shoppinglist`, `directdeposit`, `core`, `vendor`, `ah`, `devtool`, and the `alttracker_*` store slices.

## Result format

`OneWoW_UtilityDevTool_DB.global.selftest.runs[]` keeps the last `keepRuns` runs (default 5), newest last.

| Field | Meaning |
|---|---|
| `schema`, `runId`, `status` | `status` is `running`, `done` or `aborted` (over `maxSeconds`) |
| `started`, `finished`, `durationSec`, `startedText` | Epoch seconds and a readable start time |
| `build` | Game version, build, TOC, flavor, locale, suite version, loaded addon versions |
| `mountName`, `mounted`, `zone` | The configured mount, whether the player ended up mounted, and the zone |
| `steps[]` | `id`, `area`, `tab`, `status` (`pass`, `fail`, `skip`), `reason`, `ms`, `errors[]`, `checks[]`, `shots[]` |
| `errors[]` | `type` (`lua`, `taint`, `secret`, `warning`), `addon`, `message`, `stack`, `count` |
| `trailing[]` | Errors that arrived after the last step |
| `summary` | `pass`, `fail`, `skip` and error counts per type |

Warnings are recorded but do not fail a step. Secret error text is replaced by the ErrorLogger placeholder before it is stored.

`shots[]` holds the expected screenshot file name (`WoWScrnShot_MMDDYY_HHMMSS`, within a second of the call) from `Screenshot()`.

## Settings

Stored in `OneWoW_UtilityDevTool_DB.global.selftest`: `mountName` (blank by default; a collected mount's journal name for the mount step), `maxSeconds`, `settleSeconds`, `screenshots`, `reloadWhenDone`, `keepRuns`.

## Classification

ErrorLogger captures errors; `ErrorAnalyzer:Analyze` names the root cause. `SECRET_VALUE` is `secret`; `ADDON_ACTION_*`, `TAINT` and `SECURE_ACTION` are `taint`; `LUA_WARNING` is `warning`; anything else is `lua`.

## Related

### Sources

- https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW/Core/SelfTestRegistry.lua
- https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW_Utility_DevTool/Modules/SelfTestRunner.lua
