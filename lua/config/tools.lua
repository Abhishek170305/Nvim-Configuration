-- ONE place that lists your languages. Add a line, restart, run :ToolsInstall.
--   servers:    lspconfig server name = Mason package name   (code intelligence)
--   formatters: Mason package names                          (used by plugins/format.lua)
return {
    servers = {
        lua_ls = "lua-language-server",
        clangd = "clangd",
        basedpyright = "basedpyright",
        gopls = "gopls",
        rust_analyzer = "rust-analyzer",
        jdtls = "jdtls",
        ts_ls = "typescript-language-server",
        bashls = "bash-language-server",
        jsonls = "json-lsp",
        yamlls = "yaml-language-server",
        html = "html-lsp",
        cssls = "css-lsp",
        marksman = "marksman",
    },
    formatters = { "stylua", "ruff", "prettier", "clang-format", "shfmt", "google-java-format" },
}
