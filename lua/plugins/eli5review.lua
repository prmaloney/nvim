-- Local plugin: ~/personal/eli5review
-- Reorders a PR into a sensible reading sequence in the quickfix list.
return {
    dir = vim.fn.expand("~/personal/eli5review"),
    cmd = { "ELI5", "ELI5Clean", "ELI5Ask" },
    opts = {
        order = "narrative",
        review = true,                                                                              -- parallel claude review → findings appended to the qflist
        claude_command = "claude --settings " .. vim.fn.expand("~/.claude/az-claude.settings.json"), -- launch Claude Code via my `cc` alias (ELI5Ask below)
        -- Python backend runs in-tree from the dir above; no install needed.
    },
    config = function(_, opts)
        require("eli5review").setup(opts)

        -- ELI5Ask: open Claude Code (`opts.claude_command`) in a tmux split,
        -- cd'd into the review worktree, seeded with the current "phase" — the
        -- last-viewed changeset / file / line / hunk from eli5review's qflist.
        vim.api.nvim_create_user_command("ELI5Ask", function()
            if not (vim.env.TMUX and vim.env.TMUX ~= "") then
                return vim.notify("ELI5Ask: not inside tmux", vim.log.levels.ERROR)
            end
            local file = vim.api.nvim_buf_get_name(0)
            local line = vim.api.nvim_win_get_cursor(0)[1]
            if file == "" then
                return vim.notify("ELI5Ask: no file in current window", vim.log.levels.ERROR)
            end

            -- worktree = git root of the current file
            local root = vim.trim(vim.fn.system({ "git", "-C", vim.fs.dirname(file), "rev-parse", "--show-toplevel" }))
            if vim.v.shell_error ~= 0 or root == "" then
                return vim.notify("ELI5Ask: not in a git worktree", vim.log.levels.ERROR)
            end
            local rel = file:sub(#root + 2)

            -- Current phase from eli5review's quickfix table (read-only).
            local md = { "# Current review phase", "", ("- File: `%s:%d`"):format(rel, line) }
            local ok, qf = pcall(require, "eli5review.qf")
            if ok and qf.entry_detail then
                local d = qf.entry_detail[vim.fn.getqflist({ idx = 0 }).idx]
                if d and d.kind == "changeset" then
                    local cs = d.cs
                    vim.list_extend(md, {
                        ("- Changeset: **CS%d — %s** (risk: %s)"):format(cs.id, cs.title or "", cs.risk or "?"),
                        "", "## What it does", cs.explanation or "",
                    })
                    for _, e in ipairs(cs.entries or {}) do
                        if e.file == rel and e.patch and #e.patch > 0 then
                            vim.list_extend(md, { "", "## Hunk in view", "```diff" })
                            vim.list_extend(md, e.patch)
                            md[#md + 1] = "```"
                            break
                        end
                    end
                elseif d and d.kind == "finding" then
                    local f = d.finding
                    vim.list_extend(md,
                        { ("- Finding: **%s** — %s"):format(f.severity or "", f.title or ""), "", f.body or "" })
                end
            end

            local path = vim.fn.stdpath("cache") .. "/eli5-phase.md"
            vim.fn.writefile(md, path)

            local cc = require("eli5review").config.claude_command or "claude"
            local prompt = ('%s "Read %s for my current PR-review context, then help me with it."'):format(cc, path)
            local pane = vim.trim(vim.fn.system({ "tmux", "split-window", "-h", "-P", "-F", "#{pane_id}", "-c", root }))
            vim.fn.system({ "tmux", "send-keys", "-t", pane, "-l", prompt }) -- literal, no Enter
        end, { desc = "Claude Code on the current review phase" })
    end,
}
