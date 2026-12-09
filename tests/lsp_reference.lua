-- Run from the repository root:
-- nvim --headless -u NONE -i NONE -n -c "lua dofile('tests/lsp_reference.lua')"
local function run()
  vim.opt.rtp:prepend(vim.fn.getcwd())
  local theme = require("aether.theme")

  local function hl(group)
    return vim.api.nvim_get_hl_by_name(group, true)
  end

  local function setup(colors)
    theme.setup({
      terminal_colors = false,
      plugins = { all = false, auto = false },
      colors = colors,
    })
  end

  -- Default palette: selection already contrasts with fg, so it is used as is.
  setup({})
  for _, group in ipairs({ "LspReferenceText", "LspReferenceRead", "LspReferenceWrite" }) do
    assert(hl(group).background == 0x2c3040, group .. ": default background must stay the selection color")
  end

  -- Palette where selection == fg: text would be invisible on the highlight.
  setup({ bg = "#0e091d", fg = "#14B9B5", selection = "#14B9B5" })
  for _, group in ipairs({ "LspReferenceText", "LspReferenceRead", "LspReferenceWrite" }) do
    local actual = hl(group)
    assert(actual.background ~= 0x14B9B5, group .. ": background must differ from fg")
    assert(actual.background ~= actual.foreground, group .. ": foreground must differ from background")
  end

  -- Write references are drawn with `yellow`, so its contrast is checked on its own:
  -- a black selection suits the dark-yellow write text although it cannot hold fg (also black).
  setup({ bg = "#ffffff", fg = "#000000", selection = "#000000", yellow = "#997000" })
  assert(hl("LspReferenceText").background == 0xb3b3b3, "Text must be tinted: selection == fg")
  assert(hl("LspReferenceRead").background == 0xb3b3b3, "Read must be tinted: selection == fg")
  assert(hl("LspReferenceWrite").background == 0x000000, "Write must keep selection: it contrasts with yellow")

  print("PASS: lsp reference highlights")
end

local ok, err = pcall(run)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd("cquit 1")
else
  vim.cmd("qa!")
end
