function ls --wraps eza --description "List files with eza"
    eza --color=auto --sort=type --icons=always --time-style='+%m/%d/%y | %H:%M' --oneline --group-directories-last --hyperlink --absolute=on --smart-group --header --mounts --octal-permissions $argv
end
