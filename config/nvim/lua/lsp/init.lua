local diagnostic_severity = vim.diagnostic.severity

vim.diagnostic.config({
    virtual_text = true,
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    float = { source = true },
    signs = {
        text = {
            [diagnostic_severity.ERROR] = "",
            [diagnostic_severity.WARN] = "",
            [diagnostic_severity.INFO] = "",
            [diagnostic_severity.HINT] = "",
        },
        numhl = {
            [diagnostic_severity.ERROR] = "ErrorMsg",
            [diagnostic_severity.WARN] = "WarningMsg",
        },
    },
})

local function on_attach(client, bufnr)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = bufnr, desc = '[G]oto [D]efinition' })
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, { buffer = bufnr, desc = '[G]oto [R]eferences' })
    vim.keymap.set('n', 'ca', vim.lsp.buf.code_action, { buffer = bufnr, desc = '[C]ode [A]ctions' })
    vim.keymap.set('n', 'rn', vim.lsp.buf.rename, { buffer = bufnr, desc = 'Re[N]ame' })
    vim.keymap.set('n', 'cf', function() vim.lsp.buf.format() end, { buffer = bufnr, desc = '[F]ormat buffer' })
    vim.keymap.set('n', 'K', vim.lsp.buf.hover, { buffer = bufnr, desc = 'Hover documentation' })
end

local capabilities = nil
local ok, blink = pcall(require, 'blink.cmp')
if ok then
    capabilities = blink.get_lsp_capabilities()
end

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(args)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        on_attach(client, args.buf)
        if capabilities then
            client.server_capabilities = vim.tbl_deep_extend('force', client.server_capabilities or {}, capabilities)
        end
    end,
})

return {
    on_attach = on_attach,
}
