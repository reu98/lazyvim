-- Snacks.nvim — file picker & explorer config
return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      -- Dotfiles and gitignored files stay hidden until one toggle reveals both
      actions = {
        toggle_all = function(picker)
          local show = not picker.opts.hidden
          picker.opts.hidden = show
          picker.opts.ignored = show
          picker.list:set_target()
          picker:find()
        end,
      },
      win = {
        input = { keys = { ["<a-h>"] = { "toggle_all", mode = { "i", "n" } } } },
        list = { keys = { ["<a-h>"] = "toggle_all" } },
      },
      sources = {
        -- The files source has no `include`, so gitignored files opened often come from a second rg listing
        files = { finder = false, multi = { "files_tracked", "files_pinned" } }, -- finder = false lets `multi` take over
        files_tracked = { finder = "files", format = "file" },
        files_pinned = {
          -- Empty once ignored files are toggled on, or they would show twice
          finder = function(opts, ctx)
            return opts.ignored and {} or require("snacks.picker.source.files").files(opts, ctx)
          end,
          format = "file",
          cmd = "rg",
          args = {
            "--no-ignore",
            "--hidden",
            "-g",
            ".env*",
            "-g",
            ".dev.vars",
            "-g",
            "!**/node_modules/**",
          },
        },
        explorer = {
          exclude = { "/.git", "/.codegraph" }, -- leading "/" so `x.git` still shows
          include = { "/specs" }, -- globally gitignored, still want it visible
          win = { list = { keys = { ["H"] = "toggle_all" } } },
        },
      },
    },
    image = {
      enabled = true,
    },
  },
}
