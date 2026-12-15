# OneWoW icons v2

169 white icons drawn for the **OneWoW** World of Warcraft Retail addon, plus 25 solid
color swatches (a circle and a square of each).

**These are original artwork made for OneWoW.** Every glyph was written by hand from its own
geometry (lines, arcs, circles and rounded rectangles on a 24-unit grid, defined in
`icons.py`). No paths from any icon library or icon font were used.

## License

The files in this folder are under [CC0 1.0](LICENSE.md). Anyone may copy, modify, and
distribute them for any purpose. Credit is not required.

The white icons are pure white (#FFFFFF) on a fully transparent background, with edges done
only in the alpha channel. Tint them to any theme with `Texture:SetVertexColor`.

The files under `swatch/` are the exception: solid colors, transparent outside the shape.
Do not call `SetVertexColor` on a swatch.

## Design language: "open corner"

- 24-unit grid, 2-unit stroke, round caps and joins, 2.5-unit corner radius on boxes.
- **Signature detail:** enclosing shapes (rings and frames) are left open at the
  **top-right corner**, like a small notch. You see it on info, help, circle_check, window,
  popup, account, filter_button and the ring of every `_circle` icon. Pages
  (note_character, note_account) carry a folded top-right corner, so the top-right is always
  the "special" corner of the set.
- Solid shapes (the arrows, the nav triangles, favorite_filled, small cursors) use the same soft, rounded joins.
- OneWoW's own cursor is a dart with a notched tail. It appears in click_more, mouse_click,
  double_click, drag_move and hold.

## Folder contents

| Path | What it is |
| --- | --- |
| `LICENSE.md` | Public-domain dedication (CC0 1.0) for everything in this folder. |
| `tga/` | **64x64** 32-bit uncompressed TGA with alpha. Copy these into the addon. |
| `tga_32/` | **32x32** versions (same names), for small UI elements. The cursor is drawn solid here so it stays legible. |
| `svg/` | Source SVGs (24x24 viewBox) |
| `png/` | 64x64 PNG previews (not for use in game) |
| `swatch/` | Solid circles and squares. `svg/`, `png/`, `tga/` (64), `tga_32/` (32). Not for tinting. |
| `preview_all.png` | Every icon labeled and grouped, the swatches, plus 24 px and 16 px checks |
| `icons.py` | The hand-written glyph geometry |
| `build.py`, `make_preview.py`, `verify.py` | Build every output, make the preview, and check formats and arrow directions |

TGA format: image type 2 (uncompressed true-colour), 32 bpp BGRA, 8 alpha bits, bottom-left
origin (descriptor 0x08, the standard TGA origin), no colour map.

Rebuild (needs Python with `resvg-py` and Pillow):
`python3 build.py && python3 verify.py && python3 make_preview.py`

## Installation

Copy the `.tga` files from `tga/` (or `tga_32/`) into:

    InterfaceAddOnsOneWoWMediaIcons
The file names are the same as the earlier set, so existing paths keep working.

> **Important:** WoW only loads *new* texture files after a **full client restart**.
> `/reload` is not enough.

## Lua usage

~~~lua
local tex = frame:CreateTexture(nil, "ARTWORK")
tex:SetSize(20, 20)
tex:SetTexture("Interface\AddOns\OneWoW\Media\Icons\edit")  -- no file extension
tex:SetVertexColor(1, 0.82, 0)  -- tint to your theme colour
~~~

Icon-path lookup table (any icon name below works as the key):

~~~lua
local ICON_PATH = "Interface\AddOns\OneWoW\Media\Icons\"

OneWoW.Icons = setmetatable({}, {
    __index = function(t, name)
        local path = ICON_PATH .. name
        rawset(t, name, path)
        return path
    end,
})

function OneWoW.SetIcon(texture, name, r, g, b, a)
    texture:SetTexture(OneWoW.Icons[name])
    texture:SetVertexColor(r or 1, g or 1, b or 1, a or 1)
end

-- OneWoW.SetIcon(button.icon, "pin", 1, 0.82, 0)
-- OneWoW.SetIcon(navLeft.icon, "arrow_left_circle")
~~~

## Icon list

### Set 1 (47)

| File | Description |
| --- | --- |
| `edit` | Pencil over a baseline |
| `settings` | Gear: ring with six teeth |
| `pin` | Push pin |
| `unpin` | Push pin with a slash |
| `favorite` | Star outline |
| `favorite_filled` | Solid star |
| `alert` | Triangle with ! |
| `popup` | Open-corner window with an arrow leaving it |
| `window` | Window with title bar |
| `close` | X |
| `add` | Plus |
| `remove` | Minus |
| `search` | Magnifier |
| `refresh` | Clockwise circular arrow |
| `undo` | Hooked back arrow |
| `lock` | Closed padlock |
| `unlock` | Open padlock |
| `visible` | Open eye |
| `hidden` | Closed eye with lashes |
| `info` | Open ring with i |
| `help` | Open ring with ? |
| `check` | Check mark |
| `circle_check` | Open ring with check |
| `trash` | Trash can |
| `filter` | Funnel |
| `sort` | Shortening lines with a down arrow |
| `menu` | Three lines |
| `list` | Bulleted list |
| `more` | Three dots |
| `more_vertical` | Three vertical dots |
| `drag` | Grip dots |
| `move` | Four-way arrows around a dot |
| `copy` | Two sheets |
| `clipboard` | Clipboard |
| `save` | Floppy disk |
| `download` | Arrow into tray |
| `upload` | Arrow out of tray |
| `link` | Two chain links |
| `bell` | Bell |
| `expand` | Chevron down |
| `collapse` | Chevron up |
| `chevron_left` | Chevron left |
| `chevron_right` | Chevron right |
| `minimize` | Arrows inward |
| `maximize` | Arrows outward |
| `home` | House |
| `user` | Person |

### Set 2 (18, each also as `<name>_circle`)

The `_circle` version puts the glyph, scaled to 60%, inside the open-corner ring.

| File (plain / circled) | Description |
| --- | --- |
| `solo` / `solo_circle` | One person |
| `duo` / `duo_circle` | Two people |
| `party` / `party_circle` | Three people |
| `warband` / `warband_circle` | Swallow-tail banner |
| `account` / `account_circle` | Person on an ID card |
| `note_character` / `note_character_circle` | Page with a person (character only) |
| `note_account` / `note_account_circle` | Page with a globe (account wide) |
| `click_more` / `click_more_circle` | Cursor with a plus |
| `mouse_click` / `mouse_click_circle` | Cursor with click rays |
| `double_click` / `double_click_circle` | Cursor with a 2 |
| `drag_move` / `drag_move_circle` | Cursor with four-way arrows |
| `drag_hand` / `drag_hand_circle` | Grabbing hand |
| `hold` / `hold_circle` | Cursor with a clock |
| `filter_button` / `filter_button_circle` | Funnel in an open-corner square |
| `arrow_left` / `arrow_left_circle` | Solid arrow left |
| `arrow_right` / `arrow_right_circle` | Solid arrow right |
| `arrow_up` / `arrow_up_circle` | Solid arrow up |
| `arrow_down` / `arrow_down_circle` | Solid arrow down |

Notes:
- `solo` and `user` are the same glyph.
- `drag` is the grip-dots handle and `drag_hand` is the grabbing hand.
- The circled versions are detailed. Show them at 20 px or larger where you can.

### Set 3 (86)

Plain glyphs only. Same white-on-transparent treatment as set 1.

| File | Description |
| --- | --- |
| `nav_left` | Solid triangle left (back) |
| `nav_right` | Solid triangle right (forward) |
| `nav_up` | Solid triangle up |
| `nav_down` | Solid triangle down |
| `paste` | Arrow into a page |
| `cut` | Scissors |
| `group` | Four people |
| `duel` | Crossed swords |
| `map` | Folded map with a route |
| `minimap` | Round map with a player arrow |
| `boss` | Skull |
| `elite` | Dragon head |
| `player` | Person in a helm |
| `npc` | Person with a speech bubble |
| `mob` | Horned creature (trash mob) |
| `dropdown` | Open square with a caret |
| `manage` | Three sliders |
| `categories` | Four tiles |
| `system_menu` | Menu in an open square |
| `quest` | Scroll |
| `collections` | Chest |
| `mount` | Horse |
| `pet` | Paw |
| `note_saved` | Page with a check (note saved) |
| `reset` | Counterclockwise arrow over a baseline |
| `notify` | Bell with a badge |
| `question` | Question mark |
| `waypoint` | Diamond marker |
| `path` | Route with an arrow |
| `location` | Map pin |
| `rally` | Flag with a muster dot |
| `flag` | Pennant |
| `here` | Crosshair |
| `there` | Arrow pointing at a ring |
| `soon` | Hourglass |
| `image_missing` | Picture with a slash |
| `default` | Picture placeholder |
| `bank` | Vault door |
| `bag` | One satchel |
| `bags` | Bag bar, center pack taller |
| `warband_camp` | Campfire. The swallow-tail `warband` banner stays as it was |
| `vendor` | Stack of coins |
| `merchant` | Person with a coin |
| `poi_flight` | Bird in flight (flight master) |
| `poi_hearth` | Flame in a ring (inn) |
| `poi_mail` | Envelope |
| `poi_auction` | Gavel |
| `poi_portal` | Oval portal |
| `poi_dungeon` | Arched door |
| `poi_stable` | Horseshoe |
| `poi_repair` | Anvil |
| `poi_treasure` | Cut gem |
| `poi_boat` | Sailboat |
| `tank` | Shield |
| `healer` | Plus in a circle |
| `dps` | Sword |
| `tracker` | Two footprints |
| `herb` | Leaf |
| `ore` | Pickaxe |
| `bnet` | Three linked nodes |
| `token` | Coin with a slot |
| `reputation` | Medallion on ribbons |
| `friendly` | Smile |
| `enemy` | Scowl |
| `max_level` | Crown |
| `max` | Arrow stopped by a ceiling |
| `finished` | Trophy |
| `completed` | Check in a rounded square |
| `active` | Play mark in a circle |
| `in_works` | Hammer |
| `mouse_left` | Mouse, left button pressed |
| `mouse_right` | Mouse, right button pressed |
| `alliance` | Lion on a shield |
| `horde` | Tusks on a shield |
| `letter` | Written page |
| `letter_sealed` | Envelope with a seal |
| `letter_open` | Open envelope |
| `mailbox` | Mailbox, flag up |
| `mailbox_down` | Mailbox, flag down |
| `mailbox_open` | Mailbox, door open |
| `yinyang` | Yin yang |
| `clock` | Clock face |
| `timer` | Countdown timer |
| `stopwatch` | Stopwatch |
| `alarm` | Alarm clock |
| `hourglass` | Hourglass with sand. The simple mark is still `soon` |

Names already in set 1 or 2, and the file to use:

| Asked for | File |
| --- | --- |
| Left / Right / Up / Down, arrow with a tail | `arrow_left` `arrow_right` `arrow_up` `arrow_down` |
| Chevron | `chevron_left` `chevron_right`; up is `collapse`, down is `expand` |
| Menu | `menu` |
| Config | `settings` |
| Edit, Save, Copy | `edit` `save` `copy` |
| Click, double click, drag, hold, move | `mouse_click` `double_click` `drag` `hold` `move` |
| Add, minus, remove | `add` `remove` |
| Party, warband banner, solo, doubles | `party` `warband` `solo` `duo` |
| Warband campfire | `warband_camp` |
| Bank, bag, bags, vendor, merchant | `bank` `bag` `bags` `vendor` `merchant` |
| Map POIs | `poi_flight` `poi_hearth` `poi_mail` `poi_auction` `poi_portal` `poi_dungeon` `poi_stable` `poi_repair` `poi_treasure` `poi_boat` |
| Roles | `tank` `healer` `dps` |
| Trackers | `tracker` `herb` `ore` |
| Boss, trash mob, account | `boss` `mob` `account` |
| Battle.net-style link, token, reputation | `bnet` `token` `reputation` |
| Friendly, enemy | `friendly` `enemy` |
| Max level, max, finished, completed, active, in the works | `max_level` `max` `finished` `completed` `active` `in_works` |
| Mouse, left click, right click | `mouse_left` `mouse_right` |
| Alliance, Horde | `alliance` `horde` |
| Letter, sealed letter, open letter | `letter` `letter_sealed` `letter_open` |
| Mailbox | `mailbox` `mailbox_down` `mailbox_open`. Map envelope is `poi_mail` |
| Yin yang | `yinyang` |
| Clock, timer, stopwatch, alarm | `clock` `timer` `stopwatch` `alarm` |
| Search | `search` |
| Hourglass | `hourglass`. The simpler mark is `soon` |
| Delete | `trash` |
| Pin, star, help | `pin` `favorite` `help` |
| Filter, home | `filter` `home` |
| Character only, account wide | `note_character` `note_account` |
| Alert, popup | `alert` `popup` |
| Plain bell | `bell` |

### Swatches

25 colors, each as `circle_<color>` and `square_<color>` under `swatch/tga/` (64) and `swatch/tga_32/` (32).

`red` `orange` `gold` `yellow` `lime` `green` `emerald` `forest` `mint` `teal` `cyan` `sky` `blue` `indigo` `purple` `violet` `pink` `magenta` `brown` `tan` `white` `silver` `grey` `slate` `black`

`black` is `#16181D` so it still reads on a dark panel. Leave `SetVertexColor` at white.
