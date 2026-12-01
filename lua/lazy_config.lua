-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end

vim.opt.rtp:prepend(lazypath)


-- Setup lazy.nvim
require("lazy").setup({
    require("plugins.kanagawa"),
    require("plugins.treesitter"),
    require("plugins.treesitter-modules"),
    require("plugins.treesitter-textobjects"),
    require("plugins.lspconfig"),
    require("plugins.mason"),
    require("plugins.mason-lspconfig"),
    require("plugins.blink"),
    require("plugins.lazydev"),
    require("plugins.neo-tree"),
    require("plugins.gitsigns"),
    require("plugins.whichkey"),
    require("plugins.telescope"),
    require("plugins.toggleterm"),
    require("plugins.lualine"),
    require("plugins.cmake-tools"),
    require("plugins.dap-utilities"),
    require("plugins.persistent-breakpoints"),
    require("plugins.render-markdown"),
    require("plugins.venv-selector"),
    require("plugins.smear-cursor"),
    require("plugins.octo"),

},{
    ui = {
        -- If you are using a Nerd Font: set icons to an empty table which will use the
        -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
        icons = vim.g.have_nerd_font and {} or {
            cmd = '⌘',
            config = '🛠',
            event = '📅',
            ft = '📂',
            init = '⚙',
            keys = '🗝',
            plugin = '🔌',
            runtime = '💻',
            require = '🌙',
            source = '📄',
            start = '🚀',
            task = '📌',
            lazy = '💤 ',
        },
    },
})


