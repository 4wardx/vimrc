set encoding=utf-8              " internal character encoding
scriptencoding utf-8

" ==============================================================================
"  ██╗   ██╗██╗███╗   ███╗██████╗  ██████╗
"  ██║   ██║██║████╗ ████║██╔══██╗██╔════╝
"  ██║   ██║██║██╔████╔██║██████╔╝██║
"  ╚██╗ ██╔╝██║██║╚██╔╝██║██╔══██╗██║
"   ╚████╔╝ ██║██║ ╚═╝ ██║██║  ██║╚██████╗
"    ╚═══╝  ╚═╝╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝
"
"  A standalone Vim configuration
" ==============================================================================

" ==============================================================================
"  Plugins (managed by vim-plug)
" ==============================================================================

" Bootstrap vim-plug on first launch if it is missing
if empty(glob($MYVIMDIR . 'autoload/plug.vim'))
  silent execute '!curl -fLo ' . $MYVIMDIR . 'autoload/plug.vim --create-dirs'
        \ 'https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
  autocmd VimEnter * PlugInstall --sync | source $MYVIMRC
endif

call plug#begin($MYVIMDIR . 'plugged')

" Editing helpers
Plug 'jiangmiao/auto-pairs'      " auto-close pairs in insert mode
Plug 'easymotion/vim-easymotion' " jump to any character on screen
Plug 'tpope/vim-surround'        " add/change/delete surrounding pairs
Plug 'tpope/vim-commentary'      " gc to comment or uncomment
Plug 'tpope/vim-repeat'          " make plugin mappings work with .
Plug 'junegunn/vim-easy-align'   " align text on delimiters
Plug 'junegunn/goyo.vim'         " distraction-free writing mode

" Git
Plug 'tpope/vim-fugitive'        " Git command wrapper
Plug 'airblade/vim-gitgutter'    " line-level diff signs

" File navigation
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'

" Terminal
Plug 'voldikss/vim-floaterm'     " floating terminal manager

" Language server and completion
Plug 'neoclide/coc.nvim', { 'branch': 'release' }

" Look and feel
Plug 'itchyny/lightline.vim'     " lightweight status line
Plug 'sainnhe/everforest'        " Everforest color scheme
Plug 'ayu-theme/ayu-vim'         " Ayu color scheme

call plug#end()

" ==============================================================================
"  General
" ==============================================================================

set nocompatible                " use Vim defaults instead of strict Vi
set fileencoding=utf-8          " default encoding for written files
set fileformats=unix,dos,mac    " recognize these line-ending styles
set history=500                 " number of remembered commands and searches
let mapleader = " "             " leader key for custom mappings
let maplocalleader = "\\"       " local leader key

" Built-in OSC 52 clipboard provider as a fallback (e.g. over SSH)
packadd! osc52
autocmd VimEnter * ++once set clipmethod+=osc52

" ==============================================================================
"  Editing
" ==============================================================================

set backspace=indent,eol,start  " allow backspace over indent, breaks and insert start
set whichwrap+=<,>,h,l          " let horizontal motion cross line boundaries
set virtualedit=block           " free cursor movement in visual block mode
set nrformats-=octal            " treat numeric values as decimal
set autoindent                  " keep the previous line's indentation
set smartindent                 " add extra indent for block syntax
set copyindent                  " copy existing indentation characters
set preserveindent              " keep indent structure when reindenting
set expandtab                   " insert spaces instead of tab characters
set smarttab                    " tab at line start follows shiftwidth
set tabstop=8                   " tab stops every 8 columns by convention
set softtabstop=2               " spaces removed by backspace in insert mode
set shiftwidth=2                " indent width for autoindent and << >>
set shiftround                  " round shifts to multiples of shiftwidth
set formatoptions+=mB1          " CJK-aware wrapping, avoid orphan single letters
set formatoptions-=o            " don't add comment leader after o or O
set gdefault                    " :s replaces every match on a line by default
set magic                       " use magic mode for regular expressions

" ==============================================================================
"  Searching
" ==============================================================================

set ignorecase                  " match case-insensitively...
set smartcase                   " ...unless the pattern contains uppercase
set incsearch                   " preview matches as you type
set hlsearch                    " highlight all search matches

" Use ripgrep for :grep when available
if executable('rg')
  set grepprg=rg\ --vimgrep
  set grepformat=%f:%l:%c:%m
endif

" ==============================================================================
"  Files, buffers and undo
" ==============================================================================

set hidden                      " keep buffers loaded when abandoned
set confirm                     " ask before closing with unsaved changes
set autoread                    " reload files changed outside Vim
set autowrite                   " save before :make, :next and similar
set switchbuf=useopen           " reuse existing windows for quickfix jumps
set nobackup                    " don't keep backup files
set nowritebackup               " don't write a backup before overwriting
set noswapfile                  " don't create swap files
set undofile                    " persist undo history across sessions
set undolevels=10000            " maximum undo levels
let &undodir = $MYVIMDIR . 'undo/' " directory for undo files
if !isdirectory($MYVIMDIR . 'undo')
  call mkdir($MYVIMDIR . 'undo', 'p')
endif
set updatetime=200              " faster CursorHold for signs and linters
set viminfo='20,\"80            " keep 20 marks and 80 register lines

" ==============================================================================
"  Interface
" ==============================================================================

set number                      " absolute line number on the cursor line
set relativenumber              " relative line numbers on other lines
set cursorline                  " highlight the cursor line
set conceallevel=2              " hide concealed markup such as Markdown syntax
set signcolumn=yes              " always reserve space for signs
set showcmd                     " display unfinished commands
set showmode                    " display the current editing mode
set ruler                       " display cursor position
set laststatus=2                " always display the status line
set showmatch                   " briefly highlight the matching bracket
set matchtime=2                 " match highlight duration, in tenths of a second
set title                       " update the terminal window title
set mouse=a                     " enable the mouse in all modes
set termguicolors               " enable 24-bit colors
set keyprotocol+=tmux:mok2      " receive modified keys inside tmux
" Marker for wrapped continuation lines; make invisible characters visible
set showbreak=↪\ 
set list
set listchars=tab:▸\ ,trail:⋅,nbsp:␣,extends:❯,precedes:❮
set nowrap                      " keep long lines on a single screen line
set foldmethod=indent           " fold lines by indentation
set foldlevel=99                " start with all folds open
set foldtext=                   " keep folded lines plain
set scrolloff=4                 " keep four lines visible around the cursor
set sidescrolloff=8             " keep eight columns visible horizontally
set splitright                  " open vertical splits to the right
set splitbelow                  " open horizontal splits below
set splitkeep=screen            " keep screen lines stable when splitting or closing windows
set winminwidth=5               " minimum window width

" Change cursor shape depending on the current mode
let &t_SI = "\e[6 q"            " bar cursor in insert mode
let &t_SR = "\e[4 q"            " underline cursor in replace mode
let &t_EI = "\e[2 q"            " block cursor in normal mode

" Color scheme
let g:ayucolor = 'dark'
silent! colorscheme ayu
if !exists('g:colors_name')
  silent! colorscheme habamax
endif

" ==============================================================================
"  Command line and completion
" ==============================================================================

set wildmenu                    " enable command-line completion menu
set wildoptions=pum             " show matches in a popup menu instead of a horizontal bar
set wildmode=longest:full,full  " command-line completion style
set wildignorecase              " case-insensitive filename completion
set wildignore=*.o,*.obj,*.pyc,*.class,*.swp,*.bak   " skip build artifacts
set wildignore+=*/.git/*,*/.hg/*,*/.svn/*,*.DS_Store " skip VCS data
set completeopt=menu,menuone,noselect " completion popup behavior
set pumheight=10                " maximum height of the completion popup
set pummaxwidth=80              " maximum width of Vim's native completion popup

" ==============================================================================
"  Messages, bells and timeouts
" ==============================================================================

set noerrorbells                " silence the error bell
set visualbell                  " use visual bell instead of beeping
set t_vb=                       " clear the visual bell escape sequence
set timeoutlen=300              " timeout for mapped key sequences
set ttimeoutlen=10              " quick timeout for terminal key codes
set shortmess+=WcC              " trim startup and redundant messages
set lazyredraw                  " skip redraws while running mappings/macros
set ttyfast                     " assume a fast terminal connection

" ==============================================================================
"  Keymaps
" ==============================================================================

" Quickly leave insert mode
inoremap jk <Esc>
inoremap kj <Esc>

" Add undo break-points
inoremap , ,<C-g>u
inoremap . .<C-g>u
inoremap ; ;<C-g>u

" Readline-style line navigation
inoremap <C-a> <C-o>^
inoremap <C-e> <C-o>$
cnoremap <C-a> <Home>
cnoremap <C-e> <End>

" Move by screen line when no count is given
nnoremap <silent><expr> j v:count == 0 ? 'gj' : 'j'
xnoremap <silent><expr> j v:count == 0 ? 'gj' : 'j'
nnoremap <silent><expr> k v:count == 0 ? 'gk' : 'k'
xnoremap <silent><expr> k v:count == 0 ? 'gk' : 'k'
nnoremap <silent><expr> <Down> v:count == 0 ? 'gj' : 'j'
xnoremap <silent><expr> <Down> v:count == 0 ? 'gj' : 'j'
nnoremap <silent><expr> <Up> v:count == 0 ? 'gk' : 'k'
xnoremap <silent><expr> <Up> v:count == 0 ? 'gk' : 'k'

" Move lines
nnoremap <M-j> :<C-u>execute 'move .+' . v:count1<CR>==
nnoremap <M-k> :<C-u>execute 'move .-' . (v:count1 + 1)<CR>==
inoremap <M-j> <Esc>:<C-u>move .+1<CR>==gi
inoremap <M-k> <Esc>:<C-u>move .-2<CR>==gi
xnoremap <M-j> :<C-u>execute "'<,'>move '>+" . v:count1<CR>gv=gv
xnoremap <M-k> :<C-u>execute "'<,'>move '<-" . (v:count1 + 1)<CR>gv=gv

" Keep selection after indenting
xnoremap < <gv
xnoremap > >gv

" Y yanks to end of line
nnoremap Y y$

" Clear search highlight
nnoremap <silent> <M-l> :nohlsearch<CR>

" Center search results
nnoremap n nzzzv
nnoremap N Nzzzv

" Search for the visually selected text
function! VisualSearch() abort
  let saved_register = @"
  normal! gvy
  let pattern = escape(substitute(@", '\n$', '', ''), '\')
  let pattern = substitute(pattern, '\n', '\\n', 'g')
  let @/ = '\V' . pattern
  let @" = saved_register
endfunction
vnoremap <silent> * :<C-u>call VisualSearch()<CR>/<C-R>=@/<CR><CR>

" Quickfix navigation
nnoremap <silent> [q :cprevious<CR>
nnoremap <silent> ]q :cnext<CR>

" Window navigation
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Window resizing
nnoremap <C-Up>    :resize +2<CR>
nnoremap <C-Down>  :resize -2<CR>
nnoremap <C-Left>  :vertical resize -2<CR>
nnoremap <C-Right> :vertical resize +2<CR>

" Buffers
nnoremap <S-h> :bprevious<CR>
nnoremap <S-l> :bnext<CR>
nnoremap [b :bprevious<CR>
nnoremap ]b :bnext<CR>
nnoremap <silent> <leader>bb :e #<CR>
nnoremap <silent> <leader>` :e #<CR>
nnoremap <silent> <leader>bD :bd<CR>

" Files, saving and keyword lookup
nnoremap <silent> <leader>fn :enew<CR>
nnoremap <silent> <C-s> :w<CR>
inoremap <silent> <C-s> <Esc>:w<CR>
xnoremap <silent> <C-s> <Esc>:w<CR>
snoremap <silent> <C-s> <Esc>:w<CR>
nnoremap <silent> <leader>K :normal! K<CR>

" vim: set ts=2 sw=2 sts=2 et:
