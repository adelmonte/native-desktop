# ( Shows current Dir at top for clicking )
function lsa --wraps eza --description "List files with parent dir link"
    eza --color=auto --sort=type --icons=always --time-style='+%m/%d/%y | %H:%M' --oneline --group-directories-last --hyperlink --absolute=on --smart-group --header --mounts --octal-permissions -d ..
    eza --color=auto --sort=type --icons=always --time-style='+%m/%d/%y | %H:%M' --oneline --group-directories-last --hyperlink --absolute=on --smart-group --header --mounts --octal-permissions
end
