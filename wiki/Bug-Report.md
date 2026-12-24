Settings has a **BUG REPORT** page for filing a OneWoW bug. Open the hub with `/1w`, go to **Settings**, and pick **BUG REPORT** at the bottom of the left list, after the addon pages. `/1wbug` opens the same page.

The report leaves out your character name, realm, guild, and account.

## Report

1. In the Report box, write what happened, what you were doing, and how to reproduce it if you can.
2. Press the red **Press here to report** button. The copy window opens with the report selected. Press Ctrl+C, or Cmd+C on Mac.
3. Paste that text where you file the bug (Discord or GitHub). **Copy Discord link** and **Copy GitHub link** sit on the same row.

The paste includes WoW version, region, OneWoW versions, other addons, memory, and errors from this session.

## Advanced Report

Use this when you can reproduce the error.

1. Press **Start debug**. Taint logging turns on.
2. Close Settings and reproduce the error. A `/reload` keeps debug on.
3. Come back and press **Stop debug**.
4. Press **Make report** or **Press here to report**, then paste the text where you file the bug.

If the bug was a blocked action, also attach `World of Warcraft\_retail_\Logs\taint.log` (or the matching Forever Logs folder). A screenshot helps. Leave names out of it if you can.

The page shows whether taint logging is on or off. Logout turns taint logging off so the next login does not start with it on.

## Report history

The last three reports stay on the page: latest, previous, and older. Press **Copy** on a row to send that report again.

## Related

* [Getting started](Getting-Started)
* [Slash commands](Slash-Commands)
* [FAQ](FAQ)

### Sources

* [OneWoW/UI/t-bugreport.lua](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW/UI/t-bugreport.lua) — Bug Report settings page
* [OneWoW/Core/BugReport.lua](https://github.com/RickyBry/OneWoW_Suite/blob/main/OneWoW/Core/BugReport.lua) — report builder and debug session
