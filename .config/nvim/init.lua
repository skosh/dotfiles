vim.loader.enable()

_G.Skosh = require("skosh.utils")

require("skosh.config.options")
-- Lua keymaps record their file and line for `:verbose map` only while 'verbose' > 0.
vim.o.verbose = 1
require("skosh.config.keymaps")
vim.o.verbose = 0
require("skosh.config.autocmds")
require("skosh.config.commands")

require("skosh.lazy")
