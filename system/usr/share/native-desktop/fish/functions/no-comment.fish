function no-comment --description "Remove comments and blank lines from files or stdin"
    argparse 'h/help' -- $argv
    or return

    if set -q _flag_help
        echo (set_color green)"Usage:"(set_color normal)" no-comment [file ...]"
        echo
        echo "Strip '#' comments (at line start or after whitespace) and blank lines."
        echo "Reads from files if given, otherwise from stdin."
        echo
        echo (set_color cyan)"Examples:"(set_color normal)
        echo "  no-comment /etc/fstab"
        echo "  no-comment config1.conf config2.conf"
        echo "  cat file.conf | no-comment"
        return 0
    end

    if test (count $argv) -gt 0
        for file in $argv
            if not test -f "$file"
                echo (set_color red)"Not found:"(set_color normal)" $file" >&2
                continue
            end
            sed -E 's/(^|[[:space:]])#.*$//; /^[[:space:]]*$/d' "$file"
        end
    else
        sed -E 's/(^|[[:space:]])#.*$//; /^[[:space:]]*$/d'
    end
end
