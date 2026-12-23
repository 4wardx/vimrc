" ==============================================================================
"  gitgutter
" ==============================================================================

" Disable the plugin's default mappings; custom mappings are defined below
let g:gitgutter_map_keys = 0

" Colored block signs
let g:gitgutter_sign_added = '▎'
let g:gitgutter_sign_modified = '▎'
let g:gitgutter_sign_removed = '▏'
let g:gitgutter_sign_removed_first_line = '▔'
let g:gitgutter_sign_removed_above_and_below = '▁'
let g:gitgutter_sign_modified_removed = '▎'

" Close the hunk preview window with Escape
let g:gitgutter_close_preview_on_escape = 1

call gitgutter#highlight#define_signs()

" Navigate hunks
nmap <silent> [h <Plug>(GitGutterPrevHunk)
nmap <silent> ]h <Plug>(GitGutterNextHunk)

" Stage, reset and preview hunks
nmap <silent> <leader>ghs <Plug>(GitGutterStageHunk)
xmap <silent> <leader>ghs <Plug>(GitGutterStageHunk)
nmap <silent> <leader>ghr <Plug>(GitGutterUndoHunk)
nmap <silent> <leader>ghp <Plug>(GitGutterPreviewHunk)
nmap <silent> <leader>ghd :GitGutterDiffOrig<CR>
nmap <silent> <leader>ghb :Git blame<CR>

" Select the current hunk
omap ih <Plug>(GitGutterTextObjectInnerPending)
xmap ih <Plug>(GitGutterTextObjectInnerVisual)
