-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- ╔══════════════════════════════════════════════════════════╗
-- ║               KITTY TAB TITLE SYNC                       ║
-- ╚══════════════════════════════════════════════════════════╝

local function get_project_name()
  local cwd = vim.fn.getcwd()
  local parts = {}
  for part in cwd:gmatch("[^/]+") do
    table.insert(parts, part)
  end
  local n = #parts
  if n >= 2 then
    local repo = parts[n]:gsub("%-", " ")
    local org = parts[n - 1]:gsub("%-", " ")
    return org .. " – " .. repo
  end
  return parts[n] and parts[n]:gsub("%-", " ") or ""
end

-- Skipped in a flatten guest (nvim spawned by Claude/git as $EDITOR): its VimLeave would clear the host tab's title
if not require("flatten").is_guest() then
  local kitty_group = vim.api.nvim_create_augroup("KittyTabTitle", { clear = true })

  local function set_tab_title()
    vim.fn.system("kitty @ set-tab-title '" .. get_project_name() .. "'")
  end

  -- LazyVim loads this file on VeryLazy (after VimEnter) when nvim starts without file args
  if vim.v.vim_did_enter == 1 then
    set_tab_title()
  else
    vim.api.nvim_create_autocmd("VimEnter", { group = kitty_group, callback = set_tab_title })
  end

  vim.api.nvim_create_autocmd("VimLeave", {
    group = kitty_group,
    callback = function()
      vim.fn.system("kitty @ set-tab-title ''")
    end,
  })

  -- Published as kitty user var `nvim_server` so kitty's open-actions can open clicked file links in this nvim
  if vim.env.KITTY_WINDOW_ID and vim.v.servername ~= "" then
    vim.fn.system({ "kitty", "@", "set-user-vars", "nvim_server=" .. vim.v.servername })
    vim.api.nvim_create_autocmd("VimLeave", {
      group = kitty_group,
      callback = function()
        vim.fn.system({ "kitty", "@", "set-user-vars", "nvim_server" })
      end,
    })
  end

  -- Put nvim in the main (left) pane of kitty's Tall layout. `move_window_to_top` always acts on the
  -- tab's active window, so the match only lets it run when that window is this nvim (else exit 1, ignored).
  if vim.env.KITTY_WINDOW_ID then
    vim.fn.system({
      "kitty",
      "@",
      "action",
      "--match",
      "id:" .. vim.env.KITTY_WINDOW_ID .. " and state:active",
      "move_window_to_top",
    })
  end
end

-- snacks.scroll fires WinScrolled per animation frame and render-markdown re-renders on each, so fast scrolling stutters
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(ev)
    vim.b[ev.buf].snacks_scroll = false
  end,
})

-- OpenKey (patched fork) composes Telex by sending <BS> + chars, which normal mode runs as commands; keep it English outside insert mode
local function openkey(mode)
  vim.system({
    "osascript",
    "-l",
    "JavaScript",
    "-e",
    ('ObjC.import("Foundation"); $.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObjectUserInfoDeliverImmediately("com.tuyenmai.openkey.mode", "%s", $(), true)'):format(
      mode
    ),
  })
end

local openkey_group = vim.api.nvim_create_augroup("OpenKeyMode", { clear = true })
vim.api.nvim_create_autocmd("InsertLeave", {
  group = openkey_group,
  callback = function()
    openkey("english")
  end,
})
vim.api.nvim_create_autocmd("FocusGained", {
  group = openkey_group,
  callback = function()
    if not vim.fn.mode():find("^i") then
      openkey("english")
    end
  end,
})
-- FocusLost/VimLeave hand the saved mode back so other kitty panes (e.g. Claude) keep Vietnamese
vim.api.nvim_create_autocmd({ "InsertEnter", "FocusLost", "VimLeave" }, {
  group = openkey_group,
  callback = function()
    openkey("restore")
  end,
})
openkey("english")
