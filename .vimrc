set nocompatible
syntax on
filetype plugin indent on

" indentation
set autoindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4

" C / C++
autocmd FileType c,cpp setlocal cindent

" Python
autocmd FileType python setlocal expandtab tabstop=4 shiftwidth=4 softtabstop=4

" C linting with gcc
autocmd FileType c setlocal makeprg=gcc\ -Wall\ -Wextra\ -pedantic\ -fsyntax-only\ %
" open quickfix with :make
autocmd FileType c nnoremap <buffer> <leader>m :make<CR>

" backspace behaves good
set backspace=indent,eol,start

" search
set ignorecase
set smartcase
set incsearch
set hlsearch

" switch buffers without saving first
set hidden

" persistent undo across sessions
set undofile

" no new comment line on return
autocmd FileType * setlocal formatoptions-=r

" UI niceties
set number
set ruler
set wildmenu
set relativenumber

set timeout
set timeoutlen=300
set ttimeout
set ttimeoutlen=10

let &t_SI = "\<Esc>[6 q"
let &t_SR = "\<Esc>[4 q"
let &t_EI = "\<Esc>[2 q"

" yank and paste use global clipboard
set clipboard=unnamed,unnamedplus

filetype plugin indent on
syntax on

" close opening brackets automatically
inoremap {<CR> {<CR>}<Esc>O

"get rid of folding
set nofoldenable

nnoremap <C-s> :w<CR>
inoremap <C-s> <Esc>:w<CR>a
vnoremap <C-s> <Esc>:w<CR>gv
