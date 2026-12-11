-- Run from the repository root:
-- nvim --headless -u NONE -i NONE -n -c "lua dofile('tests/selection_groups.lua')"
local function run()
  vim.opt.rtp:prepend(vim.fn.getcwd())
  local theme = require("aether.theme")
  local groups = { "QuickFixLine", "WildMenu", "DiffText" }
  local count = 0

  local function check(label, opts, foreground, background, quickfix_bold)
    opts = vim.tbl_deep_extend("force", {
      terminal_colors = false,
      plugins = { all = false, auto = false },
    }, opts)
    local colors = theme.setup(opts)
    for _, group in ipairs(groups) do
      -- Compatible with the project's minimum Neovim 0.8 version.
      local actual = vim.api.nvim_get_hl_by_name(group, true)
      local expected_fg = foreground and tonumber(foreground:sub(2), 16) or nil
      assert(actual.foreground == expected_fg, label .. ": " .. group .. " foreground")
      assert(actual.background == tonumber(background:sub(2), 16), label .. ": " .. group .. " background")
      local expected_bold = group == "QuickFixLine" and quickfix_bold ~= false
      assert((actual.bold or false) == expected_bold, label .. ": " .. group .. " bold")
    end
    count = count + 1
    return colors
  end

  check("defaults", {}, "#dfe6eb", "#4a5366")

  -- The aetheria palette: the selection color is also the normal foreground.
  local colors = check("selection matches the normal foreground", {
    colors = {
      bg = "#0e091d", fg = "#14B9B5", selection = "#14B9B5",
      selection_foreground = "#0e091d", selection_background = "#14B9B5",
    },
  }, "#0e091d", "#14B9B5")
  assert(vim.api.nvim_get_hl_by_name("Normal", true).foreground == 0x14B9B5,
    "text outside the groups must keep its foreground")
  assert(colors.bg_visual == colors.selection and colors.diff.text == colors.selection,
    "shared selection-derived colors must remain unchanged")
  local change = vim.api.nvim_get_hl_by_name("DiffChange", true)
  assert(change.foreground == nil and change.background ~= 0x14B9B5,
    "DiffChange must stay a background-only tint")

  check("independent selection colors with transparency", {
    transparent = true,
    colors = {
      fg = "#445566", selection = "#112233",
      selection_foreground = "#eeeeee", selection_background = "#334455",
    },
  }, "#eeeeee", "#334455")

  check("missing selection overrides retain palette defaults", {
    colors = { fg = "#abcdef", selection = "#123456" },
  }, "#dfe6eb", "#4a5366")

  check("on_colors customization", {
    on_colors = function(c)
      c.selection_foreground = "#ffffff"
      c.selection_background = "#223344"
    end,
  }, "#ffffff", "#223344")

  check("on_highlights customization", {
    on_highlights = function(hl)
      for _, group in ipairs(groups) do
        hl[group] = { fg = "#abcdef", bg = "#123456" }
      end
    end,
  }, "#abcdef", "#123456", false)

  check("restore background-only highlights", {
    on_highlights = function(hl, c)
      hl.QuickFixLine = { bg = c.bg_visual, bold = true }
      hl.WildMenu = { bg = c.bg_visual }
      hl.DiffText = { bg = c.diff.text }
    end,
  }, nil, "#2c3040")

  check("reload clears previous custom colors", {}, "#dfe6eb", "#4a5366")
  print("PASS: " .. count .. " selection group cases")
end

local ok, err = pcall(run)
if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd("cquit 1")
else
  vim.cmd("qa!")
end
