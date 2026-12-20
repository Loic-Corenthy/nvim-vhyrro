return {
    "rebelot/kanagawa.nvim",
    config = function()
        require("kanagawa").setup({
            transparent = true,
            colors = {
                theme = {
                    all = {
                        ui = {
                            -- Without this the sign/number column keeps a solid background
                            bg_gutter = "none",
                        },
                    },
                },
            },
            overrides = function(colors)
                return {
                    -- Render **bold** markdown text in orange
                    ["@markup.strong"] = { fg = colors.palette.surimiOrange, bold = true },
                }
            end,
        })
        vim.cmd.colorscheme("kanagawa")
    end,
}
