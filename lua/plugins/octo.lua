return {
  "pwntester/octo.nvim",
  cmd = "Octo",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope.nvim", -- or fzf-lua / snacks, set picker accordingly
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    {
      "<localleader>gf",
      function()
        -- Octo's gf opens the file with :e in the current window, which breaks the review layout: use a new tab instead
        if not vim.api.nvim_buf_get_name(0):match("^octo://") then
          vim.notify("Not in an Octo buffer", vim.log.levels.WARN)
          return
        end

        local octo_buf = vim.api.nvim_get_current_buf()
        vim.cmd("tab split")
        require("octo.navigation").go_to_file()

        -- File not found: Octo has already reported the error, drop the extra tab
        if vim.api.nvim_get_current_buf() == octo_buf then
          vim.cmd("tabclose")
        end
      end,
      desc = "Octo: open file in a new tab",
    },
  },
  opts = {},
}

