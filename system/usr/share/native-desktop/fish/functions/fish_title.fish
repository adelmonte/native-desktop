function fish_title
    set -l command (status current-command)
    if test "$command" = "fish"
        echo $PWD
    else
        echo "$command - $PWD"
    end
end
