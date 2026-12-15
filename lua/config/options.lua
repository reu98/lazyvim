-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Only values that differ from LazyVim's defaults (see link above)
vim.opt.scrolloff = 8 -- LazyVim: 4
vim.opt.conceallevel = 0 -- Hiện rõ markdown symbols, JSON quotes (LazyVim: 2)
vim.opt.winblend = 10 -- Floating window hơi trong suốt
vim.opt.softtabstop = 2

-- ── Disable mouse trong Neovim — bạn dùng keyboard ─────
-- (comment lại nếu muốn mouse)
-- vim.opt.mouse = ""

-- ── Neovide (nếu bao giờ dùng) ─────────────────────────
if vim.g.neovide then
  vim.o.guifont = "FiraCode Nerd Font Mono:h14"
  vim.g.neovide_transparency = 0.92
end

vim.g.loaded_perl_provider = 0
vim.g.python3_host_prog = vim.fn.expand("~/.local/share/nvim/py-provider/bin/python")

vim.filetype.add({
  filename = {
    ["docker-compose.yml"] = "yaml.docker-compose",
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["compose.yml"] = "yaml.docker-compose",
    ["compose.yaml"] = "yaml.docker-compose",
  },
})
vim.treesitter.language.register("yaml", "yaml.docker-compose")
