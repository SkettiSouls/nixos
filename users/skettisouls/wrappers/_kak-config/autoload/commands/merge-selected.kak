# Combine all selections in a scratch buffer
define-command merge-selected -params ..2 %{
    evaluate-commands -save-regs @ %sh{
      # NOTE: Inline shell gets 2 spacing
      if [ "$kak_selection_count" -eq 1 ]; then exit; fi
      while [ $# -gt 0 ]; do
        case "$1" in
          "-persist") persist=true ;;
          "-trim-lf") trim="s^\n<ret>d%" ;;
          *)          printf "fail \"1:1: 'merge-selected': unknown option '$1'\"" ;;
        esac
        shift
      done

      # Allow calling from inside the result buffer
      editcmd="edit -scratch *merge-result*"
      if [ "$kak_bufname" = "*merge-result*" ]; then editcmd="execute-keys \%<a-d>"; fi

      i=1; cmd="execute-keys "
      while [ "$i" -le "$kak_selection_count" ]; do
        cmd="$cmd<a-o>"
        i=$((i + 1))
      done

      printf "%s\n" "
      set-register @ %reg{dot}
      $editcmd
      $cmd<a-d>%<a-s>\"@Pged%$trim
      set-option buffer filetype $kak_opt_filetype
      "

      if [ -z "$persist" ]; then
        printf "%s\n" "
        hook global WinDisplay '.*' -once -group delete-merge-buffer %{
          try %{ delete-buffer *merge-result* }
        }
        "
      fi
    }
} -docstring %{
    merge-selected [<switches>]: merge selections and open the result in an ephemeral buffer
    Switches:
        -persist  do not delete buffer on focus loss
        -trim-lf  remove all trailing line feeds from result
}

complete-command merge-selected shell-script %{
  persist=false
  trimlf=false
  while [ "$#" -gt 1 ]; do
    case "$1" in
      "-persist") persist=true ;;
      "-trim-lf") trimlf=true ;;
    esac
    shift
  done

  for switch in "persist" "trimlf"; do
    eval "bool=\${$switch}"
    if "$bool"; then continue; fi
    case "$switch" in
      "trimlf") printf "%s\n" "-trim-lf" ;;
      *)        printf "%s\n" "-$switch" ;;
    esac
  done
}
