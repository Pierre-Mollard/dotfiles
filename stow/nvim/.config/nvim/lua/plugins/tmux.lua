-- Sets the terminal title to "nvim" while nvim runs, cleared on exit or suspend.
-- tmux reads it as the pane title to know C-h/j/k/l belong to nvim (see is_vim in .tmux.conf).
-- Unlike tmux's process check, it also works for nvim inside a container.
local function title_marker()
  local function set(title)
    local seq = "\27]2;" .. title .. "\27\\"
    if vim.api.nvim_ui_send then
      vim.api.nvim_ui_send(seq)
    else
      io.stdout:write(seq)
    end
  end
  local group = vim.api.nvim_create_augroup("tmux_title_marker", { clear = true })
  vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = group, callback = function() set("nvim") end })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, { group = group, callback = function() set("") end })
end

return {
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
    init = title_marker,
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<C-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Window/Pane Left" },
      { "<C-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Window/Pane Down" },
      { "<C-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Window/Pane Up" },
      { "<C-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Window/Pane Right" },
      { "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Window/Pane Previous" },
    },
  },
}
