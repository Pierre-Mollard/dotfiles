-- C-h/j/k/l move between nvim splits and tmux panes (same keys as the full config)
local M = {}

M.spec = {
	src = "https://github.com/christoomey/vim-tmux-navigator",
	name = "vim-tmux-navigator",
}

-- Sets the terminal title to "nvim" while nvim runs, cleared on exit or suspend.
-- tmux reads it as the pane title to know C-h/j/k/l belong to nvim (see is_vim in .tmux.conf).
-- Unlike tmux's process check, it also works for nvim inside a container.
function M.config()
	local function set(title)
		vim.api.nvim_ui_send("\27]2;" .. title .. "\27\\")
	end
	local group = vim.api.nvim_create_augroup("tmux_title_marker", { clear = true })
	vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, {
		group = group,
		callback = function()
			set("nvim")
		end,
	})
	vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
		group = group,
		callback = function()
			set("")
		end,
	})
end

-- The plugin maps C-h/j/k/l and C-\ itself
M.keys = {}

return M
