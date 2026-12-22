function _fzf_search_history --description "Search command history. Replace the command line with the selected command."
    # Set default time format if not specified
    if not set --query fzf_history_time_format
        set -f fzf_history_time_format "%a, %b %d, %Y %H:%M:%S"
    end

    # Make sure fzf uses fish for preview commands
    set -lx SHELL (command --search fish)

    # Pull in history from other fish sessions (errors in private mode)
    if test -z "$fish_private_mode"
        builtin history merge
    end

    # Time and command are separated by " │ "; non-greedy so commands containing │ survive
    set -f time_prefix_regex '^.*? │ '

    # fzf is relaunched after deletions so the list reflects them. Deleting happens
    # here, in this shell, so the entries don't come back when this session saves history.
    while true
        set -f output (
            builtin history --null --show-time="$fzf_history_time_format │ " |
            fzf --read0 \
                --print0 \
                --multi \
                --expect=del \
                --bind=tab:toggle+down \
                --scheme=history \
                --layout=reverse \
                --query=(commandline) \
                --preview="string replace --regex '$time_prefix_regex' '' -- {} | fish_indent --ansi" \
                --preview-window="top:3:wrap" \
                --header='ENTER: use | DEL: delete | TAB: select | ^ prefix search | $ suffix | ! negate | '"'"' exact' \
                $fzf_history_opts |
            string split0
        )

        # Aborted: fzf prints nothing
        if test (count $output) -lt 2
            break
        end

        set -f commands_selected (string replace --regex $time_prefix_regex '' -- $output[2..])

        if test "$output[1]" = del
            for cmd in $commands_selected
                builtin history delete --exact --case-sensitive -- $cmd
            end
            builtin history save
            continue
        end

        commandline --replace -- $commands_selected
        break
    end

    commandline --function repaint
end
