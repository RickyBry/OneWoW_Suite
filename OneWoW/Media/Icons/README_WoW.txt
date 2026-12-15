OneWoW icons - World of Warcraft texture notes
================================================
Generated 2026-12-15

FOLDERS (this folder = Interface\AddOns\OneWoW\Media\Icons\)
  png\      source art (512x512 mostly, 784 files). NOT loaded by the game - reference only.
  tga      256 x 256 game textures, 784 files (except Bar-White, 256x32).
  tga_32\   32 x 32 game textures (small/list icons), 784 files (except Bar-White, 32x4).
  Icons_Preview_01..12.png   contact sheets (12 = the 5 icons added later) (name + image, rendered from the tga files)
  IconBrowser.html           searchable browser; copy buttons for name / tga path / tga_32 path / Lua string
  IconList.csv               name, png path, tga path, tga_32 path
  OneWoW_IconList.lua        tables OneWoW_IconList (256px) and OneWoW_IconList32 (32px): name -> texture path

FILE FORMAT (every .tga)
  Truevision TGA, image type 2 (uncompressed true-colour), 32 bits per pixel (BGRA),
  8-bit alpha (straight / non-premultiplied), image descriptor 0x08 (bottom-left origin), no colour map,
  no image ID, no RLE.
  Sizes: tga = 256x256, tga_32 = 32x32. Both edges are powers of two, square, far below WoW's 1024 limit.
  Transparent pixels carry the colour of the nearest opaque pixel (edge bleed) so bilinear filtering
  does not create dark/black halos when an icon is scaled in-game.
  File names: letters, digits and hyphens only (e.g. Lock-Closed), longest 29 characters, no spaces,
  no duplicates ignoring case.

WOW RULES THESE FILES FOLLOW
  - Each dimension must be a power of two (256x256, 32x32).
  - Max size 1024 x 1024 for TGA/BLP; 32-bit RGBA TGA is needed for transparency (RLE would also be accepted).
  - Reference the file WITHOUT extension. (Only PNG needs ".png" in the path; that is why the png folder must
    never be used as a texture path and why no .png sits next to a .tga.)
  - Restart WoW completely after adding or replacing texture files (/reload is not enough for NEW files).
  - Sources: warcraft.wiki.gg/wiki/TGA_files, warcraft.wiki.gg/wiki/API:TextureBase_SetTexture,
    WoWInterface thread t=42139 (1024 max) and t=44040 (no extension, restart).

PATH CONVENTION
  Interface\AddOns\OneWoW\Media\Icons\tga\<Name>
  Interface\AddOns\OneWoW\Media\Icons\tga_32\<Name>
  Forward slashes also work (Interface/AddOns/OneWoW/Media/Icons/tga/<Name>); paths are case-insensitive.
  In a Lua string every backslash is doubled.

USAGE
  local tex = frame:CreateTexture(nil, "ARTWORK")
  tex:SetSize(32, 32)
  tex:SetTexture("Interface\\AddOns\\OneWoW\\Media\\Icons\\tga\\Lock-Closed")

  -- small version
  tex:SetTexture("Interface\\AddOns\\OneWoW\\Media\\Icons\\tga_32\\Lock-Closed")

  -- from the generated list
  tex:SetTexture(OneWoW_IconList["Lock-Closed"])
  tex:SetTexture(OneWoW_IconList32["Lock-Closed"])

  -- inline in text / chat (path, height, width)
  local s = "|TInterface\\AddOns\\OneWoW\\Media\\Icons\\tga_32\\Lock-Closed:16:16|t"

NOTES ON SIZING
  - Normal icons: the 512px art was downscaled 2x (Lanczos, premultiplied alpha); subject is ~224px on the 256 canvas.
  - 256px sources used as they were; 64px colour swatches (Circle-*, Square-*) were enlarged 4x.
  - 23 full-bleed or non-square sources (the 72x72 *-Ring-Flat, Compass, Compass-Gold, Recipe-Scroll-Ring,
    Recipe-Scroll-Gold-Ring, Shield-One-*, Sparkle-Glint, Ring-Outline-Flat*) were fitted to 224px and centred on a
    transparent 256x256 square so they match the others. Several were enlarged 3x+ so they look softer than the
    512px art; regenerate the artwork at 512 if you need them sharper. The list is in tga_rules.csv.

ADDED LATER (2026-12-15)
  5 icons were added, bringing each folder to 784: Bar-White, Circle-White2, Glow-White, Shield-One-Blue,
  Slashes-Curved. They were normalised to match the set (see tga_rules.csv and preview sheet 12).
  tga = 256x256 type 2 desc 0x08, tga_32 = 32x32, png = 256x256 copies, except Bar-White, a status-bar
  texture kept at 256x32 in tga and png, with a 32x4 tga_32.
  8 duplicates that were sent with them were removed (Recycle Bin).
