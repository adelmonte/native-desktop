function copycat --description "Display file contents and copy to clipboard"
    argparse 'h/help' -- $argv
    or return

    if set -q _flag_help; or test (count $argv) -eq 0
        echo (set_color green)"Usage:"(set_color normal)" copycat <file> [file2 ...]"
        echo
        echo "Display file contents and copy them to the system clipboard via OSC 52."
        return 0
    end

    set -l files
    for file in $argv
        if test -f "$file"
            set -a files $file
        else
            echo (set_color red)"Not found:"(set_color normal)" $file" >&2
        end
    end
    test (count $files) -gt 0; or return 1

    # Read once, display and copy
    set -l content (command cat $files)

    if test -z "$content"
        echo (set_color yellow)"No content to copy."(set_color normal)
        return 1
    end

    printf '%s\n' $content
    printf "\033]52;c;%s\033\\" (printf '%s\n' $content | base64 -w0)
end
