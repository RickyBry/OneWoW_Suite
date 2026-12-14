# License

Copyright (c) 2024 Ignored Society LLC
https://onewow.net/

The contents of this addon, excluding third-party components listed below,
community QoL modules that name their own license, and the icon set in
Media/Icons, are copyrighted to Ignored Society LLC with all rights reserved.

This is not an OSI open-source license. The source is public so you can
inspect it and contribute.

World of Warcraft and related game data are copyright Blizzard
Entertainment. This file does not grant any rights in Blizzard intellectual
property. Ignored Society LLC claims copyright only in original OneWoW code and in the
original arrangement of shipped tables, not in Blizzard's underlying game
data.

Third-party libraries and fonts remain under their own licenses. See
Third-party components below. Community QoL modules that name their own
license keep that license. Credit for those modules stays with the author.

The icon set in Media/Icons is dedicated to the public domain under CC0 1.0.
See Media/Icons/LICENSE.md. Anyone may copy, modify, and distribute those
files for any purpose, with no credit required.

## Contributions

Submitting a pull request does **not**, by itself, make Ignored Society
LLC the exclusive owner of your work.

By submitting, you grant Ignored Society LLC a right to include,
change, modify, and ship that work as part of official OneWoW at any time.

- If you **name a license** (for a module: a `LICENSE` file in that folder,
  recorded in MODULE_CREDITS.md), that license controls your work. Ignored
  Society LLC's right to the copy in this repo is **non-exclusive**; you keep
  your rights elsewhere. A named license must still be compatible with
  shipping inside official OneWoW.
- If you **do not name a license**, the submission is a contribution to
  Ignored Society LLC. That copy becomes part of the OneWoW codebase
  under this LICENSE.md.

## QoL modules

Each module under `OneWoW_QoL/Modules/external/<id>/` is credited by the
`author` string in that folder's `module.lua` (shown in the in-game Details
dialog). List community modules in the OneWoW Suite MODULE_CREDITS list.

- If `author` is omitted or empty, credit is Ignored Society LLC.
- If `author` is a team credit (for example `Ignored Society LLC`, `OneWoW`,
  or a person's name on a team-written module), that is in-game credit.
  Those folders are OneWoW codebase unless listed in MODULE_CREDITS.md with
  a named license. Copyright stays with Ignored Society LLC.
- A **community** `author` keeps credit while we maintain and edit the
  shipped module. Giving it to OneWoW is not exclusive ownership; see
  **Contributions** above.
- If Ignored Society LLC later **rewrites** the module (the shipped code is
  no longer that author's work), Details credit becomes Ignored Society LLC.
  The original author keeps **concept** credit in MODULE_CREDITS.md.

## You may

1. Install and use OneWoW in World of Warcraft Retail from official
   distribution (CurseForge, the Discord community zip, or this
   repository's releases).
2. Read the source.
3. Modify it for **private personal use** only. Do not distribute those
   modifications.
4. Fork this repository on GitHub **in order to send pull requests** to the
   official project (bug fixes, translations, features, and original QoL
   modules).
5. Write **original** QoL modules under
   `OneWoW_QoL/Modules/external/<id>/` (see
   OneWoW_QoL/DEVELOPERS.md in the OneWoW Suite repository) and submit them as
   pull requests. Put your name in `author` so players see it in Details.
   Name a license in the module folder if you want to keep your own terms;
   otherwise it is a contribution to the OneWoW codebase. The team may edit
   the shipped copy at any time. Credit stays with you until a complete
   rewrite (then concept credit). See **Contributions** and **QoL modules**.
6. Call published `_API` surfaces from other addons (for example OneWoW
   Bags overlays). Integrate; do not copy OneWoW source. Credit OneWoW if
   you depend on it.

## You may not

1. Distribute a modified OneWoW (CurseForge, Wago, GitHub releases, zip, or
   renamed addon folders). A GitHub fork exists for pull requests, not as a
   second product.
2. Copy OneWoW core, Bags, Catalog, shipped databases, GUI toolkit, or
   other suite code into another addon or product, commercially or otherwise.
3. Use OneWoW code or shipped data for a commercial product, or redistribute
   that code or data, except as granted above.
4. Use OneWoW code without keeping copyright notices and credit to
   Ignored Society LLC, or strip a community module author's credit
   (see the OneWoW Suite MODULE_CREDITS list).
5. Use a modified copy of OneWoW except privately.
6. Claim the work as your own or remove the OneWoW name from a copy.

All rights not granted above are reserved.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
DEALINGS IN THE SOFTWARE.

## Third-party components

These keep their own licenses. A download of one addon may not include every file.

- LibStub. Public Domain.
- CallbackHandler-1.0. Ace3 (BSD-style).
- LibDataBroker-1.1. Upstream (tekkub).
- LibDBIcon-1.0. Upstream (WowAce).
- LibSharedMedia-3.0. LGPL v2.1.
- LibRPMedia-1.2. Unlicense.
- Bundled fonts ship with OneWoW. Their licenses are in OneWoW/Media/Fonts/FONT_LICENSES.txt in the OneWoW Suite repository.

TradeSkillMaster, Auctionator, Pawn, Baganator, Masque, and AllTheThings are not shipped. They are optional when a player already has them installed.
