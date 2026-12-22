function fish_user_key_bindings
    # accept next path segment (up to next /)
    bind ctrl-right forward-path-component
    # accept next character of suggestion
    bind right forward-char

    bind ctrl-b switch_shell
    bind tab fzf_tab_complete

    # copyout-last (list variables by number)
    bind alt-h copy-select

    # Ctrl + r fzf
    bind --mode default ctrl-r _fzf_search_history
    bind --mode insert ctrl-r _fzf_search_history

    # symmetric ctrl-z (only works in regular mode)
    bind ctrl-z 'if commandline | string length -q; commandline -f undo; else; fg 2>/dev/null; commandline -f repaint; end'
end
