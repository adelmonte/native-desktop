function who-owns --description 'Find which package owns a command'
    if test (count $argv) -eq 0
        echo "Usage: who-owns <command>"
        return 1
    end

    for a in $argv
        if string match -q '*/*' -- $a
            native owns $a
        else if set -l p (command -v $a)
            native owns $p
        else
            echo "who-owns: $a: not a file or a command" >&2
        end
    end
end
