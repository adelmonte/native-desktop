function tldr --description 'Query cht.sh for command cheat sheets'
    # Show help
    if test (count $argv) -eq 0; or contains -- $argv[1] --help -h
        echo "Usage: tldr <query>"
        echo ""
        echo "Examples:"
        echo "  tldr xargs              # Get help on xargs"
        echo "  tldr python/:learn      # Language tutorials"
        echo "  tldr go/zip+lists       # Programming questions"
        return 0
    end
    
    # Build query
    set -l query (string join "+" -- $argv)
    
    # Query cht.sh (with 10s timeout)
    set -l result (command curl -s --max-time 10 "https://cht.sh/$query" 2>/dev/null)
    
    if test -n "$result"; and not string match -q "*404 NOT FOUND*" "$result"
        printf '%s\n' $result
        return 0
    else
        echo "❌ Not found: $query" >&2
        return 1
    end
end