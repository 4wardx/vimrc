" ==============================================================================
"  System clipboard
" ==============================================================================

" Use Vim's native clipboard in GUI or +clipboard builds
if has('clipboard') || has('gui_running')
  set clipboard=unnamedplus
  finish
endif

" Platform detection (executed once at startup)
let s:os_release = filereadable('/proc/sys/kernel/osrelease')
      \ ? get(readfile('/proc/sys/kernel/osrelease'), 0, '')
      \ : ''

function! s:WaylandSocketExists() abort
  if empty($WAYLAND_DISPLAY)
    return 0
  endif
  if $WAYLAND_DISPLAY =~# '^/'
    return getftype($WAYLAND_DISPLAY) ==# 'socket'
  endif
  if empty($XDG_RUNTIME_DIR)
    return 1
  endif
  return getftype($XDG_RUNTIME_DIR . '/' . $WAYLAND_DISPLAY) ==# 'socket'
endfunction

let s:has_wayland = s:WaylandSocketExists()
      \ && executable('wl-copy') && executable('wl-paste')
let s:has_xclip = !empty($DISPLAY) && executable('xclip')
let s:has_xsel = !empty($DISPLAY) && executable('xsel')
let s:has_mac = (has('mac') || has('macunix'))
      \ && executable('pbcopy') && executable('pbpaste')
let s:has_wsl = (!empty($WSL_DISTRO_NAME) || s:os_release =~? 'Microsoft')
      \ && executable('clip.exe') && executable('powershell.exe')
let s:has_windows = has('win32') && !has('win32unix')
      \ && executable('clip.exe') && executable('powershell.exe')
let s:has_win32yank = executable('win32yank.exe') || executable('win32yank')

" Helpers shared by all providers

" Convert register contents into plain clipboard text, keeping the trailing
" newline for linewise registers so paste knows the original type
function! ClipboardPayload(register_type, lines) abort
  let text = join(a:lines, "\n")
  if a:register_type =~# '^V'
    let text .= "\n"
  endif
  return text
endfunction

" Convert raw clipboard text into [register type, lines]
function! ClipboardOutputToRegister(output) abort
  let output = substitute(a:output, "\r\n", "\n", 'g')
  let linewise = output =~# "\n$"
  if linewise
    let output = substitute(output, "\n$", '', '')
  endif
  let lines = empty(output) ? [''] : split(output, "\n", 1)
  return [linewise ? 'V' : 'v', lines]
endfunction

" Wayland provider (wl-clipboard)
function! ClipboardWaylandAvailable() abort
  return s:has_wayland
endfunction

function! ClipboardWaylandCopy(register_name, register_type, lines) abort
  let command = a:register_name ==# '*' ? 'wl-copy --primary' : 'wl-copy'
  silent call system(command, ClipboardPayload(a:register_type, a:lines))
endfunction

function! ClipboardWaylandPaste(register_name) abort
  let command = a:register_name ==# '*'
        \ ? 'wl-paste --primary --no-newline'
        \ : 'wl-paste --no-newline'
  return ClipboardOutputToRegister(system(command))
endfunction

" X11 provider using xclip
function! ClipboardXclipAvailable() abort
  return s:has_xclip
endfunction

function! ClipboardXclipCopy(register_name, register_type, lines) abort
  let selection = a:register_name ==# '*' ? 'primary' : 'clipboard'
  silent call system('xclip -selection ' . selection,
        \ ClipboardPayload(a:register_type, a:lines))
endfunction

function! ClipboardXclipPaste(register_name) abort
  let selection = a:register_name ==# '*' ? 'primary' : 'clipboard'
  return ClipboardOutputToRegister(system('xclip -selection ' . selection . ' -o'))
endfunction

" X11 provider using xsel
function! ClipboardXselAvailable() abort
  return s:has_xsel
endfunction

function! ClipboardXselCopy(register_name, register_type, lines) abort
  let selection = a:register_name ==# '*' ? '--primary' : '--clipboard'
  silent call system('xsel ' . selection . ' --input',
        \ ClipboardPayload(a:register_type, a:lines))
endfunction

function! ClipboardXselPaste(register_name) abort
  let selection = a:register_name ==# '*' ? '--primary' : '--clipboard'
  return ClipboardOutputToRegister(system('xsel ' . selection . ' --output'))
endfunction

" macOS provider (pbcopy / pbpaste)
function! ClipboardMacAvailable() abort
  return s:has_mac
endfunction

function! ClipboardMacCopy(register_name, register_type, lines) abort
  silent call system('pbcopy', ClipboardPayload(a:register_type, a:lines))
endfunction

function! ClipboardMacPaste(register_name) abort
  return ClipboardOutputToRegister(system('pbpaste'))
endfunction

" Windows / WSL provider (clip.exe / PowerShell Get-Clipboard)
function! ClipboardWindowsAvailable() abort
  return s:has_wsl || s:has_windows
endfunction

function! ClipboardWindowsCopy(register_name, register_type, lines) abort
  let text = substitute(ClipboardPayload(a:register_type, a:lines),
        \ "\n", "\r\n", 'g')
  silent call system('clip.exe', text)
endfunction

function! ClipboardWindowsPaste(register_name) abort
  let output = system('powershell.exe -NoProfile -Command Get-Clipboard')
  return ClipboardOutputToRegister(output)
endfunction

" Native Windows provider using win32yank when installed
function! ClipboardWin32YankAvailable() abort
  return s:has_win32yank
endfunction

function! ClipboardWin32YankCopy(register_name, register_type, lines) abort
  let text = substitute(ClipboardPayload(a:register_type, a:lines),
        \ "\n", "\r\n", 'g')
  let executable_name = executable('win32yank.exe') ? 'win32yank.exe' : 'win32yank'
  silent call system(executable_name . ' -i', text)
endfunction

function! ClipboardWin32YankPaste(register_name) abort
  let executable_name = executable('win32yank.exe') ? 'win32yank.exe' : 'win32yank'
  return ClipboardOutputToRegister(system(executable_name . ' -o'))
endfunction

function! ClipboardRegisterProvider(name, available, copy, paste) abort
  let v:clipproviders[a:name] = {
        \ 'available': a:available,
        \ 'copy': {
        \   '+': a:copy,
        \   '*': a:copy,
        \ },
        \ 'paste': {
        \   '+': a:paste,
        \   '*': a:paste,
        \ },
        \ }
endfunction

call ClipboardRegisterProvider('wlclip',
      \ function('ClipboardWaylandAvailable'),
      \ function('ClipboardWaylandCopy'),
      \ function('ClipboardWaylandPaste'))
call ClipboardRegisterProvider('xclip',
      \ function('ClipboardXclipAvailable'),
      \ function('ClipboardXclipCopy'),
      \ function('ClipboardXclipPaste'))
call ClipboardRegisterProvider('xsel',
      \ function('ClipboardXselAvailable'),
      \ function('ClipboardXselCopy'),
      \ function('ClipboardXselPaste'))
call ClipboardRegisterProvider('pbcopy',
      \ function('ClipboardMacAvailable'),
      \ function('ClipboardMacCopy'),
      \ function('ClipboardMacPaste'))
call ClipboardRegisterProvider('winclip',
      \ function('ClipboardWindowsAvailable'),
      \ function('ClipboardWindowsCopy'),
      \ function('ClipboardWindowsPaste'))
call ClipboardRegisterProvider('win32yank',
      \ function('ClipboardWin32YankAvailable'),
      \ function('ClipboardWin32YankCopy'),
      \ function('ClipboardWin32YankPaste'))

set clipmethod=wlclip,xclip,xsel,pbcopy,winclip,win32yank
set clipboard=unnamedplus
