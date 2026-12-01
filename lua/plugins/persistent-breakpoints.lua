return {
    "Weissle/persistent-breakpoints.nvim",
    dependencies = { "mfussenegger/nvim-dap" },
    -- Load at startup: with event = "BufReadPost" the first opened file would miss its breakpoints,
    -- because the plugin registers its own BufReadPost autocmd only during setup.
    lazy = false,
    opts = {
        load_breakpoints_event = { "BufReadPost" },
    },
}
