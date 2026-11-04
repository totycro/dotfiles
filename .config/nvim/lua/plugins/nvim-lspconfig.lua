-- neovim plugin: nvim-lspconfig

return {
    'neovim/nvim-lspconfig',
    dependencies = {
        'williamboman/mason.nvim',
        'williamboman/mason-lspconfig.nvim',
        'j-hui/fidget.nvim',
        'tamago324/nlsp-settings.nvim',
        -- 'rafamadriz/friendly-snippets',
        'L3MON4D3/LuaSnip',
        'nanotee/sqls.nvim',
        'nvim-telescope/telescope.nvim',
    },
    ft = {
        "bash",
        "css",
        "dockerfile",
        "go",
        "html",
        "json",
        "jsonc",
        "javascript",
        "lua",
        "markdown",
        "terraform",
        "perl",
        "python",
        "sh",
        "sql",
        "typescript",
        "yaml",
        "php",
    },
    config = function()
        -- Install LSP servers
        local servers = {
            bashls = {},
            cssls = {},
            docker_language_server = {},
            gopls = {},
            terraformls = {},
            ansiblels = {},
            html = {},
            --html = {},
            --jsonls = {},
            lua_ls = {
                Lua = {
                    workspace = { checkThirdParty = false },
                    telemetry = { enable = false },
                    diagnostics = { globals = { 'vim' } },
                },
            },
            -- marksman = {},
            perlnavigator = {},
            pylsp = {},
            ruff = {},
            sqls = {},
        }

        -- Language servers
        --ocal lspconfig = require('lspconfig')
        local capabilities = vim.lsp.protocol.make_client_capabilities()
        capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

        -- nlsp-settings for local settings
        local nlspsettings = require('nlspsettings')

        nlspsettings.setup({
            config_home = vim.fn.stdpath('config') .. '/nlsp-settings',
            local_settings_dir = '.nlsp-settings',
            local_settings_root_markers_fallback = { '.git' },
            append_default_schemas = true,
            loader = 'json'
        })
        
        function on_attach(client, bufnr)
          local function buf_set_option(...) vim.api.nvim_buf_set_option(bufnr, ...) end
          buf_set_option('omnifunc', 'v:lua.vim.lsp.omnifunc')
        end

        -- automatically add src to path for python projects (is there a better way?)
        vim.lsp.config("pylsp", {
            on_init = function(client)
                local root = client.config.root_dir
                if not root then return end

                client.settings = vim.tbl_deep_extend("force", client.settings, {
                    pylsp = {
                        plugins = {
                            jedi = { extra_paths = { root .. "/src" } },
                        },
                    },
                })
                client.config.settings = client.settings
                client:notify("workspace/didChangeConfiguration", {
                    settings = client.settings,
                })
            end,
        })


        --local global_capabilities = vim.lsp.protocol.make_client_capabilities()
        --global_capabilities.textDocument.completion.completionItem.snippetSupport = true

        --lspconfig.util.default_config = vim.tbl_extend("force", lspconfig.util.default_config, {
        --  capabilities = global_capabilities,
        --})

        -- TODO: on_attach should be set via mason_lspconfig, but setup_handlers is gone
        -- https://github.com/tamago324/nlsp-settings.nvim
        -- however maybe it's just not necessary?
        -- https://github.com/mason-org/mason-lspconfig.nvim/issues/545

        -- Setup Mason so it can manage external tooling
        local mason = require('mason')
        mason.setup()
        local mason_lspconfig = require('mason-lspconfig')
        mason_lspconfig.setup {
            ensure_installed = vim.tbl_keys(servers),
        }

        -- Manually set up sqls
        --lspconfig.sqls.setup {
        --    on_attach = function(client, bufnr)
        --        require('sqls').on_attach(client, bufnr)
        --    end
        --}

        -- LSP status info
        require("fidget").setup()

        -- LSP keymaps
        vim.keymap.set("n", '<Leader>lI', ":Mason<CR>", { desc = "Mason LSP installer" })
        vim.keymap.set("n", '<Leader>li', ":LspInfo<CR>", { desc = "LSP Info" })
        vim.keymap.set("n", '<Leader>ls', ":LspStart<CR>", { desc = "LSP start" })
        vim.keymap.set("n", '<Leader>lR', ":LspRestart<CR>", { desc = "Restart LSP" })
        vim.keymap.set("n", '<Leader>lS', ":LspStop<CR>", { desc = "LSP stop" })
        vim.keymap.set("n", '<Leader>rn', vim.lsp.buf.rename, { desc = "LSP rename" })
        vim.keymap.set("n", '<Leader>lf', vim.lsp.buf.format, { desc = "LSP format buffer" })
        vim.keymap.set("n", '<Leader>la', vim.lsp.buf.code_action, { desc = "LSP code-action" })
        vim.keymap.set("n", 'K', vim.lsp.buf.hover, { desc = "Show docs" })
        vim.keymap.set("n", '[d', vim.diagnostic.goto_prev, { desc = "Diagnostics, goto previous" })
        vim.keymap.set("n", ']d', vim.diagnostic.goto_next, { desc = "Diagnostics, goto next" })
        vim.keymap.set({ "n", "i" }, '<C-s>', vim.lsp.buf.signature_help, { desc = "Show signature" })
        -- See trouble
        -- gD = { vim.lsp.buf.declaration, "Goto declaration" },
        -- gd = { vim.lsp.buf.definition, "Goto definition" },
        -- gi = { vim.lsp.buf.implementation, "Goto implementation" },
        -- gr = { vim.lsp.buf.references, "references" },


        -- autoformat only .py file for now
        vim.api.nvim_create_augroup('AutoFormatting', {})
        -- vim.api.nvim_create_autocmd('BufWritePre', {
        --     pattern = '*.py',
        --     group = 'AutoFormatting',
        --     callback = function()
        --         vim.lsp.buf.format({ async = false })
        --     end,
        -- })
        vim.api.nvim_create_autocmd('BufWritePre', {
            pattern = '*.go',
            group = 'AutoFormatting',
            callback = function()
                vim.lsp.buf.format({ async = false })
            end,
        })



        -- highlight symbol under cursor
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            --buffer = 0,
            pattern = '*.py',
            callback = function()
                vim.lsp.buf.document_highlight()
            end,
        })
        vim.api.nvim_create_autocmd("CursorMoved", {
            --buffer = 0,
            pattern = '*.py',
            callback = function()
                vim.lsp.buf.clear_references()
            end,
        })

        -- highlight symbol under cursor
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            --buffer = 0,
            pattern = '*.go',
            callback = function()
                vim.lsp.buf.document_highlight()
            end,
        })
        vim.api.nvim_create_autocmd("CursorMoved", {
            --buffer = 0,
            pattern = '*.go',
            callback = function()
                vim.lsp.buf.clear_references()
            end,
        })
        end,

}
