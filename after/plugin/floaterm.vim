" ==============================================================================
"  vim-floaterm
" ==============================================================================

" Blend the floaterm border with the current theme
function! s:SetFloatermHighlight() abort
  let background = synIDattr(synIDtrans(hlID('Normal')), 'bg', 'gui')
  let foreground = synIDattr(synIDtrans(hlID('Comment')), 'fg', 'gui')
  let command = 'highlight FloatermBorder'
  if !empty(foreground)
    let command .= ' guifg=' . foreground
  endif
  if !empty(background)
    let command .= ' guibg=' . background
  endif
  execute command
endfunction

call s:SetFloatermHighlight()

augroup floaterm_colors
  autocmd!
  autocmd ColorScheme * call s:SetFloatermHighlight()
augroup END
