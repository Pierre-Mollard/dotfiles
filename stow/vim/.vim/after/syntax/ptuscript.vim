" PTUScript in Tokyo Night: the colours Neovim gives the same tree-sitter captures
" (read from tokyonight.nvim), so .ptu files look alike in Vim and Neovim.
" Runs after the plugin's syntax/ptuscript.vim; other colour schemes keep its links.
if get(g:, 'colors_name', '') !~# '^tokyonight'
  finish
endif

" Keywords                                                    Neovim capture
highlight ptuPreProc      guifg=#7dcfff                     " @keyword.directive
highlight ptuBlock        guifg=#bb9af7                     " @keyword.function
highlight ptuService      guifg=#bb9af7                     " @keyword.exception
highlight ptuDefine       guifg=#9d7cd8 gui=italic          " @keyword.macro
highlight ptuScope        guifg=#bb9af7                     " @keyword.conditional.ternary
highlight ptuInclude      guifg=#7dcfff                     " @keyword.import
highlight ptuFlow         guifg=#9d7cd8 gui=italic          " @keyword.coroutine
highlight ptuKeyword      guifg=#9d7cd8 gui=italic          " @keyword
highlight ptuQualifier    guifg=#9d7cd8 gui=italic          " @type.qualifier
highlight ptuMode         guifg=#9d7cd8 gui=italic          " @type.qualifier
highlight ptuConstant     guifg=#2ac3de                     " @constant.builtin

" Names and values
highlight ptuName         guifg=#2ac3de                     " @constant.builtin
highlight ptuScopeName    guifg=#e0af68                     " @string.documentation
highlight ptuFunction     guifg=#7aa2f7                     " @function.call
highlight ptuStubName     guifg=#7dcfff                     " @module
highlight ptuCondition    guifg=#7dcfff                     " @constant.macro
highlight ptuHeaderArgs   guifg=#9ece6a                     " @string
highlight ptuFormat       guifg=#2ac3de                     " @string.special
highlight ptuPath         guifg=#2ac3de                     " @string.special.path
highlight ptuString       guifg=#9ece6a                     " @string
highlight ptuNumber       guifg=#ff9e64                     " @number
highlight ptuOperator     guifg=#89ddff                     " @operator
highlight ptuPseudoVar    guifg=#f7768e                     " @variable.builtin
highlight ptuComment      guifg=#565f89 gui=italic          " @comment
highlight ptuCommentInstr guifg=#565f89 gui=italic          " @comment
highlight ptuNativeMarker guifg=#7dcfff                     " PreProc
