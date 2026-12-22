function getout --description "Copy terminal output to clipboard"
    if contains -- --help $argv; or contains -- -h $argv
        echo (set_color green)"Usage:"(set_color normal)" getout"
        echo
        echo "Copy terminal output to system clipboard via OSC 52."
        echo "In terminal or Kitty: copies full scrollback buffer."
        echo "Elsewhere: copies shell history (scrollback not available)."
        return 0
    end

    if set -q TERMINAL_WINDOW_ID
        printf "\033]52;c;%s\033\\" (terminal @ get-text --extent=all | base64 -w0)
    else if set -q KITTY_WINDOW_ID
        printf "\033]52;c;%s\033\\" (kitty @ get-text --extent=all | base64 -w0)
    else
        echo (set_color yellow)"Note:"(set_color normal)" Outside terminal and Kitty, only shell history is available."
        printf "\033]52;c;%s\033\\" (history | base64 -w0)
    end

    echo "Output copied to clipboard."
end
