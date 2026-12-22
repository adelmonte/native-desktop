function switch_shell --description "Go from fish to bash"
    printf '\r\033[K'
    exec bash
end
