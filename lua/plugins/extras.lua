-- Extra plugins cho full-stack + AI CLI workflow
return {
  -- ╔══════════════════════════════════════════════════════════╗
  -- ║          THAY THẾ VSCODE EXTENSIONS                      ║
  -- ╚══════════════════════════════════════════════════════════╝

  -- ── Turbo Console Log (thay vscode extension) ─────────
  -- g?v → insert debug print dưới cursor với biến
  -- g?V → insert ở trên cursor
  -- g?d → xóa tất cả debug lines trong file
  {
    "andrewferrier/debugprint.nvim",
    keys = {
      { "g?v", mode = { "n", "x" }, desc = "Debug print variable below" },
      { "g?V", mode = { "n", "x" }, desc = "Debug print variable above" },
      { "g?d", desc = "Delete all debug prints" },
      { "g?p", desc = "Debug print plain below" },
      { "g?P", desc = "Debug print plain above" },
    },
    opts = {
      keymaps = {
        normal = {
          variable_below = "g?v",
          variable_above = "g?V",
          plain_below = "g?p",
          plain_above = "g?P",
          delete_debug_prints = "g?d",
        },
        visual = {
          variable_below = "g?v",
          variable_above = "g?V",
        },
      },
      -- Turbo Console Log style; g?d deletes every line containing print_tag
      print_tag = "🚀 DBG",
      display_counter = false,
      filetypes = {
        javascript = { left = 'console.log("' },
        typescript = { left = 'console.log("' },
        javascriptreact = { left = 'console.log("' },
        typescriptreact = { left = 'console.log("' },
      },
    },
  },

  -- ╔══════════════════════════════════════════════════════════╗
  -- ║          AI CLI INTEGRATION                              ║
  -- ╚══════════════════════════════════════════════════════════╝

  -- The extra lazy-loads on its keys; the IDE server must run before `/ide` can find nvim
  -- provider "none": Claude runs in its own kitty window and joins via `/ide`
  {
    "coder/claudecode.nvim",
    event = "VeryLazy",
    -- track_selection off: context goes to Claude only via <leader>as / <leader>ab
    -- auto_start only inside a git repo: a project-folder nvim would also claim every repo below it,
    -- and Claude skips auto-connect when two IDEs match. Use :ClaudeCodeStart there when needed.
    opts = {
      terminal = { provider = "none" },
      track_selection = false,
      auto_start = vim.fs.root(vim.fn.getcwd(), ".git") ~= nil,
    },
    keys = function(_, keys)
      -- kitty's `cmdline:` match only sees the window's shell, so find claude among foreground processes
      local function focus_claude()
        local ok, data = pcall(vim.json.decode, vim.fn.system({ "kitty", "@", "ls" }))
        local self_id = tonumber(vim.env.KITTY_WINDOW_ID)
        if not ok or not self_id then
          return
        end
        local function is_claude(w)
          return vim.iter(w.foreground_processes):any(function(p)
            return vim.iter(p.cmdline):any(function(arg)
              return vim.fs.basename(arg) == "claude"
            end)
          end)
        end
        for _, osw in ipairs(data) do
          for _, tab in ipairs(osw.tabs) do
            local has_self = vim.iter(tab.windows):any(function(w)
              return w.id == self_id
            end)
            local target = has_self and vim.iter(tab.windows):find(is_claude)
            if target then
              vim.fn.system({ "kitty", "@", "focus-window", "--match", "id:" .. target.id })
              return
            end
          end
        end
      end
      return vim.list_extend(keys, {
        {
          "<leader>as",
          function()
            vim.cmd("ClaudeCodeSend")
            focus_claude()
          end,
          mode = "v",
          desc = "Send to Claude",
        },
        {
          "<leader>ab",
          function()
            vim.cmd("ClaudeCodeAdd %")
            focus_claude()
          end,
          desc = "Add current buffer",
        },
      })
    end,
  },

  -- ── flatten.nvim — reuse Neovim instance từ terminal ───
  -- Khi Claude Code hoặc Codex chạy `nvim file.lua` hoặc `git commit`,
  -- file mở trong Neovim instance hiện tại thay vì spawn cái mới.
  {
    "willothy/flatten.nvim",
    lazy = false,
    priority = 1001,
    opts = {
      window = {
        open = "alternate",
      },
      hooks = {
        pipe_path = function()
          -- Nested Neovim terminal (`:term`)
          if vim.env.NVIM then
            return vim.env.NVIM
          end
          -- Host = the nvim in this kitty tab (it publishes `nvim_server`, see config/autocmds.lua),
          -- so a repo's Claude never opens files in another repo's nvim
          local self_id = vim.env.KITTY_WINDOW_ID
          if not self_id then
            return
          end
          local ok, data =
            pcall(vim.json.decode, vim.fn.system({ "kitty", "@", "ls", "--match-tab", "window_id:" .. self_id }))
          if not ok or type(data) ~= "table" then
            return
          end
          for _, osw in ipairs(data) do
            for _, tab in ipairs(osw.tabs) do
              for _, w in ipairs(tab.windows) do
                local sock = w.user_vars and w.user_vars.nvim_server
                if sock and tostring(w.id) ~= self_id and vim.uv.fs_stat(sock) then
                  return sock
                end
              end
            end
          end
        end,
        post_open = function(bufnr, winnr, ft, is_blocking)
          vim.api.nvim_set_current_win(winnr)
        end,
      },
      block_for = {
        gitcommit = true,
        gitrebase = true,
      },
      integrations = {
        kitty = true,
      },
    },
  },

  -- ╔══════════════════════════════════════════════════════════╗
  -- ║          EDITOR ENHANCEMENTS                             ║
  -- ╚══════════════════════════════════════════════════════════╝

  -- ── nvim-ts-autotag — auto close/rename HTML/JSX tags ──
  { "windwp/nvim-ts-autotag", event = "InsertEnter", opts = {} },

  -- ── Colorizer — hiện màu inline cho hex/rgb ───────────
  {
    "NvChad/nvim-colorizer.lua",
    event = "BufReadPost",
    opts = {
      filetypes = {
        "css",
        "scss",
        "html",
        "javascript",
        "typescript",
        "typescriptreact",
        "javascriptreact",
        "lua",
        "toml",
        "yaml",
        "conf",
      },
      user_default_options = { tailwind = true },
    },
  },

  -- ── package-info — hiện version mới nhất inline ───────
  {
    "vuki656/package-info.nvim",
    dependencies = "MunifTanjim/nui.nvim",
    ft = "json",
    opts = {},
  },

  -- ── diffview.nvim — xem diff project như VSCode SCM ───
  -- <leader>gd mở diffview, <leader>gD đóng
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Diffview: Open" },
      { "<leader>gD", "<cmd>DiffviewClose<CR>", desc = "Diffview: Close" },
      { "<leader>gf", "<cmd>DiffviewFileHistory %<CR>", desc = "Diffview: File history" },
      { "<leader>gF", "<cmd>DiffviewFileHistory<CR>", desc = "Diffview: Branch history" },
    },
    opts = {
      enhanced_diff_hl = true,
      view = {
        default = { layout = "diff2_horizontal" },
      },
    },
  },

  -- ── git-conflict.nvim — resolve conflict inline như VSCode ───
  -- co ours, ct theirs, cb both, c0 none, ]x / [x next/prev
  {
    "akinsho/git-conflict.nvim",
    version = "*",
    event = "BufReadPre",
    opts = {},
  },

  -- ── todo-comments highlight ────────────────────────────
  -- LazyVim đã có, nhưng thêm custom keywords cho AI workflow
  {
    "folke/todo-comments.nvim",
    opts = {
      keywords = {
        AI = { icon = "🤖", color = "hint", alt = { "CLAUDE", "CODEX", "GPT" } },
      },
    },
  },
}