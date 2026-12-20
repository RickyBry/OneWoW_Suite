# Icon Designer Button

Module id: `iconbrowser` · Folder: `Modules/external/iconbrowser/`

Adds an Icon Designer button to macro, bank tab, guild bank tab, equipment-set, and transmog-outfit popups. It sets the preview; Blizzard still owns the selector and final save. On by default.

OneWoW Bags bank tabs use a cloned settings menu (`OneWoW_BankTabSettingsMenu`). Right-click a bank tab to open it — the same IconSelector template hook covers that menu. Guild-bank tabs still open stock `GuildBankPopupFrame`.

## Catalog

Icon names and category bits come from **LibRPMedia-1.2** (Unlicense, Meorawr), vendored under `Libs/LibRPMedia/` (Mainline data only). Do not edit those files.

## Conflict

If the standalone **IconBrowser** addon is loaded, this module does not inject. Disable that addon to use the OneWoW picker.

## Using the shared picker

`OneWoW_GUI:ShowIconPickerDialog({ fileIDOnly = true, onAccept = callback })`
passes a single game file ID to the callback. The shared gallery gets optional
names and category filters from `OneWoW_QoL_API.GetIconCatalog()` when the
module is active. Without it the gallery uses the client’s macro icon lists.
