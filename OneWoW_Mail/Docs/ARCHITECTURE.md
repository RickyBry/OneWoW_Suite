# OneWoW Mail — Architecture

Standalone LoD load unit that replaces the Blizzard mailbox UI with a OneWoW_GUI shell. Mail owns the shipment model, editor and send queue for both Mail and Shopping List. Item selection uses an explicit list or `OneWoW.PredicateEngine` search rules.

Player overview and install: [`../README.md`](../README.md).

## Load & lifecycle

- TOC: `OneWoW_Mail.toc` (`RequiredDeps: OneWoW`, `LoadOnDemand: 1`)
- Manifest: `OneWoW/Core/AddonLoader.lua` (`/1wmail`)
- FirstRun: standalone catalog entry with datastores Storage, Character
- Init: `OneWoW_Mail:OnAddonLoaded` / `OnPlayerLogin` (no suite lifecycle `RegisterEvent`)
- Gameplay: `MAIL_SHOW` / `MAIL_CLOSED` / `MAIL_INBOX_UPDATE` on the Shell frame

## Modules

| Area | Role |
|------|------|
| `UI/Shell.lua` | Hide Blizzard `MailFrame`, tab host (Inbox / Compose / Shipments / Activity); `useBlizzardUI` chrome swap (WoW UI / One UI) |
| `UI/Inbox.lua` | Filtered collect buttons, selection, Shift-loot / Ctrl-return |
| `UI/Compose.lua` | OneWoW Compose chrome; hidden native `SendMailFrame` via NativeSend; success/fail → RunLog |
| `Engine/NativeSend.lua` | Activate/deactivate `SetSendMailShowing` + park Blizzard send frame |
| `Core/Database.lua` | Migrate existing shipments and Farming orders into the shared shipment model |
| `Engine/Shipments.lua` | Shipment records, edits, Quick-to-Advanced conversion and per-item progress |
| `UI/Shipments.lua` | One panel instance per host: combined list, Quick summary, Advanced editor and delete confirmation |
| `UI/QuickShipment.lua` | Named sender, tracked recipient, quantities, duration, personal top-up and review settings |
| `UI/ShipmentItems.lua` | Exact item list editor shared by Quick and Advanced: ID input, item drops and quantities |
| `UI/Activity.lua` | Pending-review groups, session activity log, process/discard, chat mirror |
| `Engine/Collect.lua` | `C_Mail.IsCommandPending` paced take; COD/GM skip; per-mail + pass summary → RunLog |
| `Engine/MailClassify.lua` | AH invoice + subject classification |
| `Engine/AddressBook.lua` | Alts (all realms) + normalize + suggestions |
| `Engine/ShipmentEvaluator.lua` | Expand role → per-member plans; specific items or PE match; keep/max/restock and role distribution → jobs |
| `Engine/AutoRun.lua` | Session success map `shipmentId → roleId → charKey`; skip already-successful role members; stands down while `useBlizzardUI` |
| `Engine/SendResult.lua` | Ack listener for `MAIL_SEND_SUCCESS` / `MAIL_FAILED`; captures mail `UI_ERROR_MESSAGE` for the activity log |
| `Engine/SendQueue.lua` | Sequential `SendMail` jobs; success/fail → RunLog |
| `Engine/RunLog.lua` | Session activity log; optional chat mirror (`mirrorLogToChat`); errors always print |

## Shipment model

- Quick (crate) and Advanced (envelope) are views of the same records. A Quick shipment binds the creating sender to one tracked alt and stores a quantity for each item ID. **Advanced Settings** converts the record in place, retaining its sender and progress. Advanced shipments support role targets, gold, scheduling and either search rules or specific items.
- New Quick shipments default to `auto_preview`. At the sender's OneWoW mailbox, **Activity > Process** releases the reviewed send. Disabling review allows automatic sending. Migration keeps automatic sending for existing Farming orders. Manual sending requires an open mailbox.
- **Until Filled** carries outstanding quantities across visits. **Until Stopped** repeats each visit. Count progress on confirmed sends, not when a plan is built. Personal top-up limits the plan to the recipient's shortfall.

## Role-targeted shipments

- Roles live in core (`OneWoW.AltScope` / `OneWoW_DB.global.roles`); Mail does not depend on AltTracker hub UI.
- Shipment fields: `targetKind` (`char`|`role`), `target` / `targetRoleId`, `roleDistribute` (`fill_first`|`round_robin`|`equal_split`), `crossRealm` (`send`|`cancel`|`warbound`, missing = `send`).
- Plan-time expand to N recipients (exclude self); keep/cap/restock apply per recipient; shared sender pool uses `roleDistribute` when underfunded.
- `restockSources` (`bags` / `bank` / `warband` / `guild`) is recipient-owned stock for top-up, not sender pull. Sender always mails from bags. Missing `warband` migrates to `true`. In-transit always counts. `shipments.schema_version` and per-row `editedAt` (`time()` on player edit). AutoRun `sessionDone` is memory-only. Soulbound is forced off at plan time.

## Cross-unit

- `OneWoW.Disenchant` — `#disenchantable` / `#de` (PE keyword)
- `OneWoW_Mail_API.CreateShipmentsPanel(parent)` mounts the complete panel in each host. Mail and Shopping List have separate frames but share shipment records. The delete confirmation covers both hosts; it does not delete a Farming item or recall mail.
- `OneWoW_Mail_API.OpenQuickShipment(itemID, quantity, parent)` opens the Quick editor from Shopping List's Farming tab with one item and quantity prefilled. After saving, the shipment is independent of the originating list.
- Storage observes confirmed sends across mailbox UIs and reconciles the recipient's inbox. `GetMailSummary` separates incoming letters from scanned mail. Item top-ups count non-C.O.D. attachments in both sets. Quick shipments require a tracked recipient. Their top-ups require a bag snapshot and count personal bags and bank, not shared banks.

## Branding

- TOC / Manage Features: `Interface\Icons\achievement_guildperk_gmail`
- UI atlas: `Crosshair_mail_*`
