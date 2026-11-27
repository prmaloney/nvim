local apfel_port = 11535

local function ensure_apfel_server()
    if vim.fn.executable('apfel') == 0 then
        return
    end

    vim.system(
        { 'curl', '-sS', '-m', '1', 'http://127.0.0.1:' .. apfel_port .. '/health' },
        {},
        function(res)
            if res.code ~= 0 then
                vim.system(
                    { 'apfel', '--serve', '--port', tostring(apfel_port) },
                    { detach = true }
                )
            end
        end
    )
end

return {
    'pablopunk/pi.nvim',
    config = function()
        require('pi').setup({
            binary = { 'pi', '--no-tools' },
            provider = 'apple',
            model = 'apple-foundationmodel',
        })

        ensure_apfel_server()

        vim.keymap.set('n', '<leader>pp', ':PiAsk<CR>', { desc = 'Ask pi' })
        vim.keymap.set('v', '<leader>pp', ':PiAskSelection<CR>', { desc = 'Ask pi (selection)' })
    end
}
