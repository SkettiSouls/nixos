# MAYBE: Region highlighter(?) to have separate indentation for `%sh{}` blocks
define-command toggle-whitespaces %{
    try %{
        add-highlighter buffer/whitespace show-whitespaces -spc " " -lf ""
    } catch %{
        remove-highlighter buffer/whitespace
    } catch %{
        # NOTE: *SHOULD* be unreachable
        echo -markup "{Error}Error: Whitespace highlighter not found?"
    }
}

# Highlight indentation on buffers with a filetype.
hook -always global BufSetOption "filetype=\N+" %{ toggle-whitespaces }

# Highlight trailing whitespace (Error face)
add-highlighter global/trailing   regex        \h+$      0:Error
add-highlighter global/softwrap   wrap         -word     -indent
add-highlighter global/numberline number-lines -relative -hlcursor

# Status Line
set-option      global modelinefmt '%val{bufname} %val{cursor_line}:%val{cursor_char_column} '
set-option -add global modelinefmt '{{context_info}} {{mode_info}} '
set-option -add global modelinefmt '{StatusLineMode}%sh{ date +%I:%M\ %p }{}'

# Remove empty line padding and swap clippy for a cat
set-option global ui_options terminal_assistant=cat terminal_padding_char=

# Highlight comment tags
# NOTE: %opt{comment_block_begin} will break the regex when the option isn't set (kak files)
hook global BufSetOption "comment_line\N+" -always -group comment-tags %{
    add-highlighter -override global/comment-tags regex \
    "(?:%opt{comment_line}|/\*)[ \t]*(?:(TODO|MAYBE)|(NOTE|IMPORTANT)|(FIXME|BUG)|(HACK|DEBUG|WARNING))(:)?" \
    1:TodoTag 2:NoteTag 3:FixMeTag 4:DebugTag 5:+a
}
