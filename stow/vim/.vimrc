set number
set relativenumber

set tabstop=4
set expandtab

set shiftround
set shiftwidth=4
set autoindent

" Number of line below or above cursor at minimum
set scrolloff=5
set sidescrolloff=5

" PTUScript (RTRT *.ptu): syntax plugin in the vim/ folder of tree-sitter-ptuscript.
" The local checkout when present, else the copy cloned by scripts/install.sh.
" Its ftdetect/ is only read when filetype detection starts: on Debian/Ubuntu the
" system /etc/vim/vimrc already started it before this file, so load it here too.
for s:dir in ['~/projects/tree-sitter-ptuscript/vim', '~/.local/share/tree-sitter-ptuscript/vim']
  if isdirectory(expand(s:dir))
    execute 'set runtimepath+=' . fnameescape(expand(s:dir))
    if exists('g:did_load_filetypes')
      augroup filetypedetect
        runtime! ftdetect/ptuscript.vim
      augroup END
    endif
    break
  endif
endfor

syntax on
set mouse=a
set termguicolors      " Add this for truecolor if terminal supports
" colorscheme habamax      " Reliable dark builtin
colorscheme tokyonight-night  " vendored in ~/.vim/colors (folke/tokyonight.nvim)
hi Normal ctermbg=NONE  " Transparent fallback
hi Search ctermfg=Black

" Force transparency (GUI/TrueColor)
highlight Normal guibg=NONE ctermbg=NONE
highlight NonText guibg=NONE ctermbg=NONE
highlight NormalNC guibg=NONE ctermbg=NONE
highlight LineNr guibg=NONE ctermbg=NONE
highlight Folded guibg=NONE ctermbg=NONE
highlight EndOfBuffer guibg=NONE ctermbg=NONE
highlight SignColumn guibg=NONE ctermbg=NONE  " Added: Git gutter/signs column transparency

" Custom Colors
hi Search ctermfg=Black

set cursorline
set showmode
set showmatch

" Set the recommanded width of the file (0=edge of window)
" Line break: breaks by word rather than character
set textwidth=0
set wrapmargin=0
set wrap
set linebreak

" Always display the status bar (bottom)
set laststatus=1

" Incremental search
set ignorecase
set smartcase
set incsearch

set history=1000

set wildmenu
set wildmode=list:longest
set wildignore=*.docx,*.xlsx

" Set current file as the pwd when edit or tabedit
set autochdir

" Show current command
set showcmd

" Directory to save cache files and backups
set dir=~/.cache/vim backupdir=~/.cache/vim
silent! call mkdir(&dir, 'p', 0700)

" Omni completion
filetype plugin indent on
set omnifunc=syntaxcomplete#Complete
autocmd FileType c,cpp setlocal omnifunc=ccomplete#Complete
let mapleader = ' '


" C-h/j/k/l: move between vim splits, and to the tmux pane beyond the last split
" (same keys as nvim's vim-tmux-navigator, see is_vim in .tmux.conf)
function! s:Navigate(dir) abort
  let l:nr = winnr()
  execute 'wincmd ' . a:dir
  if winnr() == l:nr && !empty($TMUX)
    let l:flag = {'h': '-L', 'j': '-D', 'k': '-U', 'l': '-R', 'p': '-l'}[a:dir]
    silent call system('tmux select-pane -t ' . shellescape($TMUX_PANE) . ' ' . l:flag)
  endif
endfunction
nnoremap <silent> <C-h> :call <SID>Navigate('h')<CR>
nnoremap <silent> <C-j> :call <SID>Navigate('j')<CR>
nnoremap <silent> <C-k> :call <SID>Navigate('k')<CR>
nnoremap <silent> <C-l> :call <SID>Navigate('l')<CR>
nnoremap <silent> <C-\> :call <SID>Navigate('p')<CR>

" Title "vim" while running, so tmux sends it C-h/j/k/l even inside a container
if exists('*echoraw')
  augroup tmux_title_marker
    autocmd!
    autocmd VimEnter,VimResume * call echoraw("\e]2;vim\e\\")
    autocmd VimLeavePre,VimSuspend * call echoraw("\e]2;\e\\")
  augroup END
endif
