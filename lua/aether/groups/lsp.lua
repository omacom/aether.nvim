-- Lsp plugin support for Aether colorscheme
local Util = require("aether.utils")

local M = {}

---WCAG relative luminance of a hex color
---@param hex string
---@return number
local function luminance(hex)
  local function channel(i)
    local v = tonumber(hex:sub(i, i + 1), 16) / 255
    return v <= 0.03928 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(2) + 0.7152 * channel(4) + 0.0722 * channel(6)
end

---Background for LSP reference highlights drawn with the given text color.
---Palettes where `selection` is close to that color would make the highlighted
---text unreadable, so tint the background towards `bg` in that case.
---@param c table
---@param text string Foreground color the highlight is drawn with
---@return string
local function reference_bg(c, text)
  local l1, l2 = luminance(c.selection), luminance(text)
  local ratio = (math.max(l1, l2) + 0.05) / (math.min(l1, l2) + 0.05)
  if ratio >= 3 then
    return c.selection
  end
  return Util.blend_bg(c.selection, 0.3, c.bg)
end

---@type aether.HighlightsFn
function M.get(c, opts)
  local reference = reference_bg(c, c.fg)
  local reference_write = reference_bg(c, c.yellow)

  -- stylua: ignore
  return {
    -- Diagnostics
    DiagnosticError                  = { fg = c.bright_red },
    DiagnosticWarn                   = { fg = c.warning },
    DiagnosticInfo                   = { fg = c.info },
    DiagnosticHint                   = { fg = c.hint },
    DiagnosticUnnecessary            = { fg = c.muted },
    DiagnosticVirtualTextError       = { fg = c.bright_red, bg = Util.blend_bg(c.error, 0.1) },
    DiagnosticVirtualTextWarn        = { fg = c.warning, bg = Util.blend_bg(c.warning, 0.1) },
    DiagnosticVirtualTextInfo        = { fg = c.bright_blue, bg = Util.blend_bg(c.info, 0.1) },
    DiagnosticVirtualTextHint        = { fg = c.hint, bg = Util.blend_bg(c.hint, 0.1) },
    DiagnosticUnderlineError         = { undercurl = true, sp = c.error },
    DiagnosticUnderlineWarn          = { undercurl = true, sp = c.warning },
    DiagnosticUnderlineInfo          = { undercurl = true, sp = c.info },
    DiagnosticUnderlineHint          = { undercurl = true, sp = c.hint },

    -- LSP Semantic Tokens
    ["@lsp.type.class"]              = { link = "Structure" },
    ["@lsp.type.decorator"]          = { link = "Function" },
    ["@lsp.type.enum"]               = { link = "Type" },
    ["@lsp.type.enumMember"]         = { fg = c.orange },
    ["@lsp.type.function"]           = { link = "Function" },
    ["@lsp.type.interface"]          = { link = "Structure" },
    ["@lsp.type.macro"]              = { link = "Macro" },
    ["@lsp.type.method"]             = { link = "Function" },
    ["@lsp.type.namespace"]          = { link = "Include" },
    ["@lsp.type.parameter"]          = { link = "@variable.parameter" },
    ["@lsp.type.property"]           = { fg = c.bright_cyan },
    ["@lsp.type.struct"]             = { link = "Structure" },
    ["@lsp.type.type"]               = { link = "Type" },
    ["@lsp.type.typeParameter"]      = { link = "Typedef" },
    ["@lsp.type.variable"]           = { link = "@variable" },

    -- LSP References and Definitions
    LspReferenceText                 = { bg = reference, fg = c.fg },
    LspReferenceRead                 = { bg = reference, fg = c.fg },
    LspReferenceWrite                = { bg = reference_write, fg = c.yellow, bold = true },
    LspSignatureActiveParameter      = { fg = c.orange, bold = true },
    LspCodeLens                      = { fg = c.muted },
    LspInlayHint                     = { fg = c.muted, bg = Util.blend_bg(c.muted, 0.1) },
  }
end

return M
