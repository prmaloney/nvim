return {
    'otavioschwanck/github-pr-reviewer.nvim',
    opts = {
        show_inline_diff = true, -- unified view by default, closer to GitHub's own diff
        -- "native" would already resolve to fzf-lua too (fzf.lua calls
        -- register_ui_select()), but say it explicitly rather than relying on
        -- that global monkey-patch — lets you type "15006" to filter the list.
        picker = 'fzf-lua',
        -- Defaults use <C-h/j/k/l> and <C-v>/<C-r>, which collide with tmux-pane
        -- navigation (mux.lua) and native visual-block/redo. Remapped clear of both.
        diff_view_toggle_key = '<leader>pd',
        toggle_floats_key = '<leader>pt',
        next_hunk_key = ']h',
        prev_hunk_key = '[h',
        next_file_key = ']f',
        prev_file_key = '[f',
        -- gh pr list --limit N under the hood, sorted newest-created-first, with
        -- no search/filter knob — a PR falls off once that many newer ones exist.
        -- bedrock alone sits around ~300 open PRs, so default 30 is nowhere close.
        pr_list_limit = 500,
    },
    keys = {
        { '<leader>P', '<cmd>PRReviewMenu<cr>', desc = 'PR Review Menu' },
        { '<leader>P', ':<C-u>\'<,\'>PRSuggestChange<CR>', desc = 'Suggest change', mode = 'v' },
    },
    -- All commands are created inside setup(), which only runs once lazy.nvim
    -- loads the plugin — `keys` alone doesn't cover typing them directly, so
    -- list every documented command here as an explicit load trigger.
    cmd = {
        'PR', 'PRReview', 'PRReviewMenu', 'PRReviewCleanup', 'PRInfo',
        'PRReviewComment', 'PRApprove', 'PRRequestChanges', 'PRComment',
        'PRLineComment', 'PRPendingComment', 'PRSubmitPendingComments',
        'PRListPendingComments', 'PRListAllComments', 'PRGlobalComments',
        'PRReply', 'PREditComment', 'PRDeleteComment', 'PRToggleReaction',
        'PRSuggestChange', 'PRListReviewRequests', 'PROpen',
        'PRLoadLastSession', 'PRSessionInfo', 'PRRefresh', 'PRReviewBuffer',
    },
}
