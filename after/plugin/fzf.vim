" ==============================================================================
"  fzf
" ==============================================================================

" Open fzf in a normal bottom split buffer instead of a floating popup window
let g:fzf_layout = { 'down': '~40%' }

" Use ripgrep as the source of file candidates when available
if executable('rg')
  let $FZF_DEFAULT_COMMAND = 'rg --files --hidden --follow --glob "!.git/*"'
endif

" Match fzf colors with the active colorscheme
function! s:SetFzfColors() abort
  let g:fzf_colors = {
        \ 'fg':      ['fg', 'Normal'],
        \ 'bg':      ['bg', 'Normal'],
        \ 'hl':      ['fg', 'Comment'],
        \ 'fg+':     ['fg', 'Normal'],
        \ 'bg+':     ['bg', 'Visual'],
        \ 'hl+':     ['fg', 'Statement'],
        \ 'info':    ['fg', 'PreProc'],
        \ 'prompt':  ['fg', 'Conditional'],
        \ 'pointer': ['fg', 'Exception'],
        \ 'marker':  ['fg', 'Keyword'],
        \ 'spinner': ['fg', 'Label'],
        \ 'header':  ['fg', 'Comment'],
        \ }
endfunction

call s:SetFzfColors()

augroup fzf_colors
  autocmd!
  autocmd ColorScheme * call s:SetFzfColors()
augroup END

" Switch buffer and search
nnoremap <silent> <leader>, :Buffers<CR>
nnoremap <silent> <leader>/ :RG<CR>
nnoremap <silent> <leader>: :History:<CR>
nnoremap <silent> <leader><space> :Files<CR>

" Find
nnoremap <silent> <leader>fb :Buffers<CR>
nnoremap <silent> <leader>ff :Files<CR>
nnoremap <silent> <leader>fF :execute 'Files' fnameescape(expand('%:h'))<CR>
nnoremap <silent> <leader>fg :GFiles<CR>
nnoremap <silent> <leader>fr :History<CR>

" Git
nnoremap <silent> <leader>gc :Commits<CR>
nnoremap <silent> <leader>gs :GFiles?<CR>

" Search
nnoremap <silent> <leader>s/ :History/<CR>
nnoremap <silent> <leader>sb :Lines<CR>
nnoremap <silent> <leader>sc :History:<CR>
nnoremap <silent> <leader>sC :Commands<CR>
nnoremap <silent> <leader>sg :RG<CR>
nnoremap <silent> <leader>sh :Helptags<CR>
nnoremap <silent> <leader>sj :Jumps<CR>
nnoremap <silent> <leader>sk :Maps<CR>
nnoremap <silent> <leader>sm :Marks<CR>
nnoremap <silent> <leader>sw :Rg <C-r><C-w><CR>

" Search the visually selected text with ripgrep
function! FzfGrepVisual() abort
  let saved_register = @"
  normal! gvy
  let query = substitute(@", '\n$', '', '')
  let @" = saved_register
  if empty(query)
    return
  endif
  call fzf#vim#grep(
        \ 'rg --column --line-number --no-heading --color=always --smart-case -- '
        \ . fzf#shellescape(query),
        \ fzf#vim#with_preview(), 0)
endfunction
xnoremap <silent> <leader>sw :<C-u>call FzfGrepVisual()<CR>

" Colorscheme picker
nnoremap <silent> <leader>uC :Colors<CR>
