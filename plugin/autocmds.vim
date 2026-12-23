" ==============================================================================
"  Autocommands
" ==============================================================================

" Create the parent directory of the file being written
function! AutoCreateDirectory() abort
  let file = expand('<afile>')
  if empty(file) || file =~# '^\a\a\+:[\\/][\\/]'
    return
  endif
  let directory = fnamemodify(file, ':p:h')
  if !isdirectory(directory)
    call mkdir(directory, 'p')
  endif
endfunction

" Briefly highlight yanked text
function! HighlightYank() abort
  if v:event.operator !=# 'y'
    return
  endif
  let start = getpos("'[")
  let end = getpos("']")
  if start[1] == 0 || end[1] == 0
    return
  endif
  let positions = []
  for line_number in range(start[1], end[1])
    let first_column = line_number == start[1] ? start[2] : 1
    let last_column = line_number == end[1]
          \ ? max([first_column, end[2]])
          \ : max([1, strlen(getline(line_number))])
    call add(positions, [line_number, first_column, max([1, last_column - first_column + 1])])
  endfor
  let match_id = matchaddpos('Search', positions)
  call timer_start(150, function('RemoveYankHighlight', [match_id]))
endfunction

" Remove the temporary yank highlight
function! RemoveYankHighlight(match_id, ...) abort
  silent! call matchdelete(a:match_id)
endfunction

augroup file_change_check
  autocmd!
  autocmd FocusGained * if &buftype !=# 'nofile' | checktime | endif
augroup END

augroup last_cursor_position
  autocmd!
  autocmd BufReadPost *
        \ if line("'\"") > 0 && line("'\"") <= line('$') |
        \   execute "normal! g`\"" |
        \ endif
augroup END

augroup auto_create_directory
  autocmd!
  autocmd BufWritePre * call AutoCreateDirectory()
augroup END

augroup highlight_yank
  autocmd!
  autocmd TextYankPost * call HighlightYank()
augroup END
