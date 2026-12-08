-- PTUScript (RTRT test scripts, *.ptu): my own tree-sitter grammar,
-- https://github.com/Pierre-Mollard/tree-sitter-ptuscript
--
-- Installed like any other parser (ensure_installed / :TSInstall ptuscript). LazyVim then
-- turns on highlighting, indent and folds for the ptuscript filetype by itself.
-- Source: the local checkout when it exists (grammar development: queries are linked, so
-- query edits apply on the next file open), else the GitHub repo (any other machine).
-- After changing grammar.js: `tree-sitter generate` in the repo, then `:TSInstall! ptuscript`.

local local_repo = vim.fn.expand("~/projects/tree-sitter-ptuscript")

vim.filetype.add({ extension = { ptu = "ptuscript" } })

return {
  "nvim-treesitter/nvim-treesitter",
  init = function()
    -- nvim-treesitter reads custom parsers on this event, before installing anything
    vim.api.nvim_create_autocmd("User", {
      pattern = "TSUpdate",
      callback = function()
        local install_info = { queries = "queries/ptuscript" }
        if vim.uv.fs_stat(local_repo .. "/src/parser.c") then
          install_info.path = local_repo
        else
          install_info.url = "https://github.com/Pierre-Mollard/tree-sitter-ptuscript"
        end
        require("nvim-treesitter.parsers").ptuscript = { install_info = install_info }
      end,
    })
  end,
  opts = { ensure_installed = { "ptuscript" } },
}
