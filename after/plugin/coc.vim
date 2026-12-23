" ==============================================================================
"  coc.nvim
" ==============================================================================

" Extensions to install automatically on startup if they are missing
let g:coc_global_extensions = [
      \ 'coc-explorer',
      \ 'coc-vimlsp',
      \ 'coc-snippets',
      \ 'https://github.com/rafamadriz/friendly-snippets@main',
      \ ]

" Jump between snippet placeholders with Tab and Shift-Tab
let g:coc_snippet_next = '<tab>'
let g:coc_snippet_prev = '<s-tab>'

" Return true when the cursor is at line start or right after whitespace
function! CocCheckBackspace() abort
  let column = col('.') - 1
  return !column || getline('.')[column - 1] =~# '\s'
endfunction

" Tab / Shift-Tab cycle completion candidates; Enter confirms when menu is open
inoremap <silent><expr> <TAB>
      \ coc#pum#visible() ? coc#pum#next(1) :
      \ coc#expandableOrJumpable() ?
      \   "\<C-r>=coc#rpc#request('doKeymap', ['snippets-expand-jump', ''])\<CR>" :
      \ CocCheckBackspace() ? "\<Tab>" :
      \ coc#refresh()
inoremap <expr> <S-TAB> coc#pum#visible() ? coc#pum#prev(1) : "\<C-h>"
inoremap <silent><expr> <CR> coc#pum#visible() ? coc#pum#confirm()
      \ : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

" Trigger completion manually
inoremap <silent><expr> <C-@> coc#refresh()

" Navigate diagnostics
nmap <silent> [g <Plug>(coc-diagnostic-prev)
nmap <silent> ]g <Plug>(coc-diagnostic-next)
nmap <silent> [d <Plug>(coc-diagnostic-prev)
nmap <silent> ]d <Plug>(coc-diagnostic-next)
nmap <silent> [e <Plug>(coc-diagnostic-prev-error)
nmap <silent> ]e <Plug>(coc-diagnostic-next-error)
nmap <silent> <leader>cd <Plug>(coc-diagnostic-info)

" Code navigation
nmap <silent> gd <Plug>(coc-definition)
nmap <silent> gy <Plug>(coc-type-definition)
nmap <silent> gi <Plug>(coc-implementation)
nmap <silent> gr <Plug>(coc-references)
nnoremap <silent> gK :call CocAction('showSignatureHelp')<CR>

" Code actions, formatting and rename
nmap <silent> <leader>ca <Plug>(coc-codeaction-cursor)
xmap <silent> <leader>ca <Plug>(coc-codeaction-selected)
nnoremap <silent> <leader>cf :Format<CR>
xmap <silent> <leader>cf <Plug>(coc-format-selected)
nmap <silent> <leader>cr <Plug>(coc-rename)
nmap <silent> <F2> <Plug>(coc-rename)

" Toggle the file explorer sidebar
nnoremap <silent> <leader>e :CocCommand explorer<CR>

" Show hover documentation with K
nnoremap <silent> K :call ShowDocumentation()<CR>

function! ShowDocumentation()
  if CocAction('hasProvider', 'hover')
    call CocActionAsync('doHover')
  else
    call feedkeys('K', 'in')
  endif
endfunction

" Add :Format command to format the current buffer
command! -nargs=0 Format :call CocActionAsync('format')

" Adjust notification highlights for the current theme
function! s:SetCocNotificationHighlights() abort
  let comment = synIDattr(synIDtrans(hlID('Comment')), 'fg', 'gui')
  let accent = synIDattr(synIDtrans(hlID('Function')), 'fg', 'gui')
  if !empty(comment)
    execute 'highlight CocNotificationProgress guifg=' . comment . ' guibg=NONE'
  endif
  if !empty(accent)
    execute 'highlight CocNotificationButton guifg=' . accent
  endif
endfunction

call s:SetCocNotificationHighlights()

augroup coc_notification_colors
  autocmd!
  autocmd ColorScheme * call s:SetCocNotificationHighlights()
augroup END
