syntax on
filetype plugin indent on
let mapleader = " "

" indentation
set autoindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
autocmd FileType c,cpp setlocal cindent

" :make checks C syntax
autocmd FileType c setlocal makeprg=gcc\ -Wall\ -Wextra\ -pedantic\ -fsyntax-only\ %

" no new comment line on return
autocmd FileType * setlocal formatoptions-=r

set backspace=indent,eol,start
set hidden
set undofile
set nofoldenable
set clipboard=unnamed,unnamedplus

" search
set ignorecase
set smartcase
set incsearch
set hlsearch

" UI
set number
set relativenumber
set ruler
set wildmenu

set timeout
set timeoutlen=300
set ttimeout
set ttimeoutlen=10

" cursor: bar in insert mode, underline in replace mode, block otherwise
let &t_SI = "\<Esc>[6 q"
let &t_SR = "\<Esc>[4 q"
let &t_EI = "\<Esc>[2 q"

" mappings
inoremap {<CR> {<CR>}<Esc>O
nnoremap <silent> <Esc> :nohlsearch<CR><Esc>

vnoremap < <gv
vnoremap > >gv
xnoremap <leader>p "_dP

nnoremap <leader>w :w<CR>
nnoremap <leader>q :q<CR>
nnoremap <C-s> :w<CR>
inoremap <C-s> <Esc>:w<CR>a
vnoremap <C-s> <Esc>:w<CR>gv

nnoremap n nzzzv
nnoremap N Nzzzv
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz

nnoremap <expr> j v:count == 0 ? 'gj' : 'j'
nnoremap <expr> k v:count == 0 ? 'gk' : 'k'
