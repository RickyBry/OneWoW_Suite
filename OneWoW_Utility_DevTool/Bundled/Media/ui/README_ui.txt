OneWoW Media\ui - PNG / TGA / TGA_32 copies
Generated 2026-12-15. Your original files ui\*.tga were left exactly as they were.

TGA format: uncompressed true-colour (type 2), 32 bpp, 8-bit alpha, descriptor 0x08 (bottom-left origin), right way up, power-of-two sides.
tga and png keep the native size (all four were already powers of two). tga_32 is 32 px on the longest side with the aspect ratio kept.
UI pieces are not squared or padded.

name            original  png       tga       tga_32
bar             256x32    256x32    256x32    32x4
ui-grabber      64x64     64x64     64x64     32x32
ui-round        64x64     64x64     64x64     32x32
ui-round-soft   64x64     64x64     64x64     32x32

Texture paths (no extension), Lua string form:
  bar:
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga\\bar"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga_32\\bar"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\png\\bar"
  ui-grabber:
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga\\ui-grabber"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga_32\\ui-grabber"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\png\\ui-grabber"
  ui-round:
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga\\ui-round"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga_32\\ui-round"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\png\\ui-round"
  ui-round-soft:
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga\\ui-round-soft"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\tga_32\\ui-round-soft"
    "Interface\\AddOns\\OneWoW\\Media\\ui\\png\\ui-round-soft"

Changes:
  bar: Already 256x32, powers of two, type 2 / 32bpp / desc 0x08, bottom-left. Kept native 256x32 (not squared). Pixels identical; only the 26-byte TRUEVISION-XFILE footer of the original is not carried over. tga_32 = 32x4 (aspect kept).
  ui-grabber: Already 64x64, powers of two, type 2 / 32bpp / desc 0x08, bottom-left, upright (arc centre is top-left, matching the resize-grip comment). Kept native 64x64. Only change: RGB of fully transparent texels filled with nearby white (was near-black) so filtering does not darken edges; alpha unchanged. tga_32 = 32x32.
  ui-round: Already 64x64, powers of two, type 2 / 32bpp / desc 0x08, bottom-left. Kept native 64x64. tga is byte-identical to the original. tga_32 = 32x32.
  ui-round-soft: Already 64x64, powers of two, type 2 / 32bpp / desc 0x08, bottom-left. Kept native 64x64. tga is byte-identical to the original. tga_32 = 32x32.

Note: the addon code currently loads these as Interface\AddOns\OneWoW\Media\<name>.tga (MEDIA_BASE .. "bar.tga" etc.),
not from Media\ui. The code was not edited. To use the new copies, point the paths at Media\ui\tga\ or Media\ui\tga_32\.
Keep the originals in ui\ and the PNG copies in ui\png\ separate, so WoW does not pick a .png over a same-named .tga.
