return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    lazy = false, -- Neo-tree handles its own lazy-loading
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    keys = {
      {
        "<leader>e",
        "<cmd>Neotree toggle<cr>",
        desc = "Toggle file explorer",
      },
      {
        "<leader>E",
        "<cmd>Neotree reveal<cr>",
        desc = "Reveal current file in explorer",
      },
    },
    init = function()
      -- Open the file explorer automatically on startup.
      -- `show` displays it without moving focus away from the editor.
      vim.api.nvim_create_autocmd("VimEnter", {
        group = vim.api.nvim_create_augroup("NeotreeStartup", { clear = true }),
        callback = function()
          -- `show` displays the tree without moving focus away from the editor.
          -- `reveal=false` avoids Neo-tree's "Change cwd?" prompt when the
          -- current file is outside the working directory.
          vim.cmd("Neotree show reveal=false")
        end,
      })
    end,
    opts = {
      close_if_last_window = true,
      enable_git_status = true,
      enable_diagnostics = true,
      -- Keep the main editor window when opening files from the tree
      open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "edgy" },
      filesystem = {
        -- Let yazi.nvim handle `nvim <directory>` instead of netrw/neo-tree
        hijack_netrw_behavior = "disabled",
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = true,
        filtered_items = {
          hide_dotfiles = false,
          hide_gitignored = true,
        },
      },
      window = {
        position = "left",
        width = 32,
        mappings = {
          ["<space>"] = "none",
          ["h"] = "close_node",
          ["l"] = "open",
          ["H"] = "toggle_hidden",
        },
      },
    },
  },
}
