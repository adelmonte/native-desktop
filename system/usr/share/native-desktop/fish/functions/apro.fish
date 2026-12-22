# search man pages
# depends on bat
function apro --description "Search man pages with fzf preview"
    set -l query "$argv"
    
    apropos -s 1 '' | \
    awk '{
        # Get the command name
        cmd = $1
        # Remove any parentheses content from command name
        sub(/ *\([^)]*\)/, "", cmd)
        
        # Get the description by removing the first field and any section number
        $1 = ""
        desc = $0
        sub(/^ *\([^)]*\) *- */, "", desc)  # Remove section number and dash
        sub(/^ */, "", desc)  # Clean up leading spaces
        
        # Format and print
        printf "%-25s %s\n", cmd, desc
    }' | \
    sort | \
    fzf --ansi \
        --nth=1 \
        --query="$query" \
        --bind 'ctrl-/:toggle-preview' \
        --preview '
            LESS_TERMCAP_mb=$(printf "\e[1;31m") \
            LESS_TERMCAP_md=$(printf "\e[1;34m") \
            LESS_TERMCAP_me=$(printf "\e[0m") \
            LESS_TERMCAP_so=$(printf "\e[7;33m") \
            LESS_TERMCAP_se=$(printf "\e[0m") \
            LESS_TERMCAP_us=$(printf "\e[4;32m") \
            LESS_TERMCAP_ue=$(printf "\e[0m") \
            GROFF_NO_SGR=yes \
            /usr/bin/man {1} 2>/dev/null | /usr/bin/col -bx | /usr/bin/bat --language man --style plain --color always --paging never || \
            echo "No documentation available"
        ' \
        --preview-window="right:60%:wrap" \
        --layout=reverse \
        --header 'Search commands (man pages) | Ctrl-/ toggle preview' \
        --tiebreak=index \
        | awk '{print $1}' | read -l result
    and commandline -i "$result"
end