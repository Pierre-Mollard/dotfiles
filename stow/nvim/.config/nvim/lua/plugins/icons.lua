-- File explorer icons (mini.icons, used by snacks explorer/picker)
-- License files: mini.icons' default glyph (U+E60A) may not render with every Nerd Font,
-- and variants like LICENSE-MIT have no entry at all -> use nf-oct-law (U+F495)
return {
  {
    "nvim-mini/mini.icons",
    opts = {
      file = {
        ["LICENSE"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENSE.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENSE.txt"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENCE"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENCE.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENCE.txt"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENSE-MIT"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENSE-APACHE"] = { glyph = "", hl = "MiniIconsYellow" },
        ["LICENSE-GPL"] = { glyph = "", hl = "MiniIconsYellow" },
        ["UNLICENSE"] = { glyph = "", hl = "MiniIconsYellow" },
        ["COPYING"] = { glyph = "", hl = "MiniIconsYellow" },
        ["COPYING.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["COPYING.txt"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license.txt"] = { glyph = "", hl = "MiniIconsYellow" },
        ["licence"] = { glyph = "", hl = "MiniIconsYellow" },
        ["licence.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["licence.txt"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license-mit"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license-apache"] = { glyph = "", hl = "MiniIconsYellow" },
        ["license-gpl"] = { glyph = "", hl = "MiniIconsYellow" },
        ["unlicense"] = { glyph = "", hl = "MiniIconsYellow" },
        ["copying"] = { glyph = "", hl = "MiniIconsYellow" },
        ["copying.md"] = { glyph = "", hl = "MiniIconsYellow" },
        ["copying.txt"] = { glyph = "", hl = "MiniIconsYellow" },
      },
      -- PTUScript (RTRT test scripts): green test tube, nf-md-test_tube (U+F0668).
      -- By extension (file explorer, pickers) and by filetype (statusline, buffers).
      extension = {
        ptu = { glyph = "󰙨", hl = "MiniIconsGreen" },
      },
      filetype = {
        ptuscript = { glyph = "󰙨", hl = "MiniIconsGreen" },
      },
    },
  },
}
