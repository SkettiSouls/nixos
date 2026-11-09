# Load the standard plugins from `%val{runtime}/autoload`
evaluate-commands %sh{
  if ! [ -d "${kak_runtime}/autoload" ]; then exit; fi

  # Newline separated list of regex to *exclude* from autoload
  exclusions="detection/modeline.kak"

  find -L "${kak_runtime}/autoload" -type f -name '*\.kak' \
    | grep -v -e "${exclusions}" \
    | sed 's/.*/try %{ source "&" } catch %{ echo -debug Autoload: could not load "&" }/'
}
