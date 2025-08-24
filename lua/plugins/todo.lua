return {
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      keywords = {
        WARNING = {
          color = '#fca247',
        },
        PERF = {
          color = '#b86ee0',
        },
        NOTE = {
          color = '#668ced',
        },
        FIX = {
          color = '#eb4646',
        },
        HACK = {
          color = '#47fc53',
        }
      }
    }
  },
  {
    vim.keymap.set("n", "<leader>fd", "<cmd>TodoTelescope<CR>", { desc = "Find Todos" })
  }
}

-- TODO: what else?
-- HACK: hakting
-- PERF: freee
-- NOTE: i do be saying tings
-- FIX: don't 
-- WARNING: AAAAHHHHH
