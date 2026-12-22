function rm --wraps rm --description "Safe rm with interactive confirmation"
    if isatty stdin; and isatty stdout
        command rm -I $argv
    else
        command rm $argv
    end
end
