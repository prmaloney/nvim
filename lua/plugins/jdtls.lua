return {
    "mfussenegger/nvim-jdtls",
    ft = { "java" },
    config = function()
        local jdtls = require("jdtls")

        local function get_workspace_dir()
            local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
            return vim.fn.expand("~/.local/share/eclipse/") .. project_name
        end

        local dap_bundles = (function()
            local dap_dir = vim.fn.expand("~/.local/share/nvim-java-dap")
            local bundles = {}
            vim.list_extend(bundles, vim.split(
                vim.fn.glob(dap_dir .. "/java-debug/com.microsoft.java.debug.plugin/target/com.microsoft.java.debug.plugin-*.jar"),
                "\n", { trimempty = true }
            ))
            vim.list_extend(bundles, vim.split(
                vim.fn.glob(dap_dir .. "/vscode-java-test/java-extension/com.microsoft.java.test.plugin/target/com.microsoft.java.test.plugin-*.jar"),
                "\n", { trimempty = true }
            ))
            return bundles
        end)()

        local function on_attach(client, bufnr)
            if client.server_capabilities.inlayHintProvider then
                vim.lsp.inlay_hint.enable(true)
            end
            vim.diagnostic.config({ virtual_text = true })
            require("prmaloney.keymaps").lsp_keymaps()
            if #dap_bundles > 0 then
                jdtls.setup_dap({ hotcodereplace = "auto" })
            end
        end

        local has_cmp_lsp, cmp_lsp = pcall(require, "cmp-nvim-lsp")
        local capabilities = has_cmp_lsp and cmp_lsp.default_capabilities() or {}

        local function make_config()
            return {
                cmd = {
                    "jdtls",
                    "-data", get_workspace_dir(),
                },
                root_dir = vim.fs.root(0, { "pom.xml", "build.gradle", "build.gradle.kts", ".git" }),
                capabilities = capabilities,
                on_attach = on_attach,
                settings = {
                    java = {
                        inlayHints = { parameterNames = { enabled = "all" } },
                        format = { enabled = false }, -- conform handles formatting
                        signatureHelp = { enabled = true },
                        completion = {
                            favoriteStaticMembers = {
                                "org.junit.jupiter.api.Assertions.*",
                                "org.mockito.Mockito.*",
                            },
                        },
                        sources = {
                            organizeImports = {
                                starThreshold = 9999,
                                staticStarThreshold = 9999,
                            },
                        },
                    },
                },
                init_options = {
                    bundles = dap_bundles,
                },
            }
        end

        local group = vim.api.nvim_create_augroup("nvim-jdtls", { clear = true })
        vim.api.nvim_create_autocmd("FileType", {
            pattern = "java",
            callback = function()
                jdtls.start_or_attach(make_config())
            end,
            group = group,
        })
    end,
}
