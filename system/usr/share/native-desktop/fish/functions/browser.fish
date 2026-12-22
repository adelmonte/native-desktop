# Launch file-browser-tui in its own terminal window, at the given path or here
function browser --description 'file-browser-tui in its own window'
    set -l target (pwd)
    set -q argv[1]; and set target $argv[1]
    file-browser-tui-terminal $target &>/dev/null &
    disown
end
