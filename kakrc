# TODO: LSP Integration
#       Markdown rendering??
#       Keymapping to surround a selection (e.g. vim-surround)
#       Auto-pairs
#       Visual undo tree

# MAYBE: Set terminal var to match background color with kak (remove the transparent border)
colorscheme palenight-custom
set-option global tabstop 4

# TODO: Move to filetype kakscript when that exists
# Detect shell scripts via shebang for buffers without a filetype
hook -always global BufSetOption "filetype=" %{ try %{
    execute-keys -draft "xs#!\N+sh$<ret>"
    set-option buffer filetype sh
}}

# Convert tabs to spaces, and delete whitespace in chunks where possible
hook -group notab global BufSetOption "tabstop=\d" %{ set-option buffer indentwidth %opt{tabstop} }
hook -group notab global InsertChar   '\t'         %{ try %{ execute-keys -draft "h@" }}
hook -group notab global InsertDelete ' '          %{
    try %sh{
      ts=$((kak_opt_tabstop- 1))
      printf "%s\n" "execute-keys -draft '<esc>bs( ){$ts}(?! )<ret>d'"
    }
}

# Normal
map global normal <a-y> ":yank-to-clipboard<ret>"
map global normal <a-p> "<a-!>wl-paste<ret>"
map global normal <a-P> "!wl-paste<ret>"
map global normal <a-R> "|wl-paste<ret>"

# Menus
map global goto    d "<esc>:buffer *debug*<ret>"                -docstring "debug buffer"
map global view    w "<esc>:toggle-whitespaces<ret>"            -docstring "toggle whitespace highlighter"
map global combine m "<esc><a-z>a:merge-selected<ret>"          -docstring "merge lists"
map global combine M "<esc><a-z>a:merge-selected -trim-lf<ret>" -docstring "merge lists (trimmed)"

# User
map global user <quote> ":comment-line<ret>" -docstring "(un)comment selected lines"

# Yank selections to clipboard. Multi-selections will be merged with a newline.
define-command yank-to-clipboard %{
    merge-selected -trim-lf
    execute-keys "<a-|>wl-copy<ret>"
    try %{ delete-buffer *merge-result* }
    echo -markup "{Information}yanked %val{selection_count} selections to system clipboard"
}
