" ==============================================================================
"  vim-floaterm
" ==============================================================================

" Toggle the terminal with Ctrl-/
let g:floaterm_keymap_toggle = '<C-/>'

" tmux sends Ctrl-/ as the raw Ctrl-_ code
nnoremap <silent> <C-_> :FloatermToggle<CR>
tnoremap <silent> <C-_> <C-\><C-N>:FloatermToggle<CR>
