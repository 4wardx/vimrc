" ==============================================================================
"  vim-easymotion
" ==============================================================================

" Replace the default <leader><leader> prefix with <leader>j
silent! unmap <Leader><Leader>
map <Leader>j <Plug>(easymotion-prefix)

" Match case only when the pattern contains uppercase letters
let g:EasyMotion_smartcase = 1
