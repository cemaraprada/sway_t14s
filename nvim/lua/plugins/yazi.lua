return {
  {
    "mikavilpas/yazi.nvim",
    version = "*", -- latest stable release
    -- Must be set up at startup so `nvim <directory>` is intercepted by yazi
    lazy = false,
    dependencies = {
      { "nvim-lua/plenary.nvim", lazy = true },
    },
    keys = {
      {
        "<leader>-",
        "<cmd>Yazi<cr>",
        mode = { "n", "v" },
        desc = "Open Yazi at current file",
      },
      {
        "<leader>y",
        "<cmd>Yazi cwd<cr>",
        desc = "Open Yazi in working directory",
      },
      {
        "<leader>Y",
        "<cmd>Yazi toggle<cr>",
        desc = "Resume last Yazi session",
      },
    },
    opts = {
      -- Open yazi instead of netrw when Neovim is started with a directory
      open_for_directories = true,
      floating_window_scaling_factor = 0.9,
      yazi_floating_window_border = "rounded",
      change_neovim_cwd_on_close = false,
      keymaps = {
        show_help = "<f1>",
      },
    },
    init = function()
      -- Disable netrw so yazi can handle directory arguments (`nvim .`)
      vim.g.loaded_netrwPlugin = 1
    end,
  },
}
