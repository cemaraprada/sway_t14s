return {
  {
    "folke/edgy.nvim",
    event = "VeryLazy",
    init = function()
      -- Recommended by edgy: a global statusline lets sidebars collapse fully,
      -- and splitkeep avoids the main splits jumping when a side pane opens.
      vim.opt.laststatus = 3
      vim.opt.splitkeep = "screen"
    end,
    keys = {
      {
        "<leader>ue",
        function()
          require("edgy").toggle()
        end,
        desc = "Toggle edgebar panes",
      },
      {
        "<leader>uE",
        function()
          require("edgy").select()
        end,
        desc = "Select an edgebar pane",
      },
    },
    opts = {
      left = {
        {
          title = "Neo-Tree",
          ft = "neo-tree",
          size = { width = 32 },
          filter = function(buf)
            return vim.b[buf].neo_tree_source == "filesystem"
          end,
        },
      },
      bottom = {
        { ft = "qf", title = "QuickFix" },
        {
          ft = "help",
          title = "Help",
          size = { height = 0.4 },
          filter = function(buf)
            return vim.bo[buf].buftype == "help"
          end,
        },
      },
      options = {
        left = { size = 32 },
        right = { size = 32 },
        bottom = { size = 10 },
        top = { size = 10 },
      },
    },
  },
}
