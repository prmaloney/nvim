return {
    "ThePrimeagen/99",
    config = function()
        local _99 = require("99")

        local cwd = vim.uv.cwd()
        local basename = vim.fs.basename(cwd)

        _99.setup({
            logger = {
                level = _99.DEBUG,
                path = "/tmp/" .. basename .. ".99.debug",
                print_on_error = true,
            },

            provider = require('99.providers').ClaudeCodeProvider,
            model = "claude-haiku-4-5",

            -- must be inside CWD for provider sandbox permissions
            tmp_dir = "./.99tmp",

            completion = {
                custom_rules = {
                    "scratch/custom_rules/",
                },

                source = "cmp",
            },

            md_files = {
                "AGENT.md",
            },
        })

        vim.keymap.set("n", "<leader>os", function()
            _99.search()
        end)
        vim.keymap.set("n", "<leader>oo", function()
            _99.open()
        end)
        vim.keymap.set("n", "<leader>ovi", function()
            _99.vibe()
        end)
        vim.keymap.set("v", "<leader>ov", function()
            _99.visual()
        end)
        vim.keymap.set("n", "<leader>ol", function()
            _99.view_logs()
        end)
        vim.keymap.set("n", "<leader>oi", function()
            _99.info()
        end)
        vim.keymap.set("n", "<leader>ox", function()
            _99.stop_all_requests()
        end)
    end,
}
