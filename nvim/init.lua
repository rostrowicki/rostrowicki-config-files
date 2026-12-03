vim.opt.termguicolors = true

-- jummidark defines almost no @markup.* colors, so markdown looks plain
local function markdown_highlights()
  local set = vim.api.nvim_set_hl
  set(0, "@markup.heading.1.markdown", { fg = "#e5c07b", bold = true })
  set(0, "@markup.heading.2.markdown", { fg = "#61afef", bold = true })
  set(0, "@markup.heading.3.markdown", { fg = "#98c379", bold = true })
  set(0, "@markup.heading.4.markdown", { fg = "#c678dd", bold = true })
  set(0, "@markup.heading.5.markdown", { fg = "#56b6c2", bold = true })
  set(0, "@markup.heading.6.markdown", { fg = "#abb2bf", bold = true })
  set(0, "@markup.strong", { bold = true })
  set(0, "@markup.italic", { italic = true })
  set(0, "@markup.strikethrough", { strikethrough = true })
  set(0, "@markup.raw", { fg = "#98c379" })
  set(0, "@markup.raw.block", { fg = "#98c379" })
  set(0, "@markup.link", { fg = "#61afef" })
  set(0, "@markup.link.label", { fg = "#61afef" })
  set(0, "@markup.link.url", { fg = "#56b6c2", underline = true })
  set(0, "@markup.list", { fg = "#e06c75" })
  set(0, "@markup.quote", { fg = "#7f848e", italic = true })
  set(0, "@punctuation.special.markdown", { fg = "#e06c75" })
  set(0, "@punctuation.delimiter.markdown", { fg = "#7f848e" })
end

vim.api.nvim_create_autocmd("ColorScheme", { callback = markdown_highlights })
vim.cmd.colorscheme("jummidark")
