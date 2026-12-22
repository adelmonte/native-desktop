function man --wraps man --description 'Format and display manual pages with custom colors'
    # Check for custom color variables, otherwise use Fish theme colors or fallbacks
    set -q man_blink; and set -l blink (set_color $man_blink); or set -l blink (set_color -o red)
    set -q man_bold; and set -l bold (set_color $man_bold); or set -l bold (set_color -o blue)
    set -q man_standout; and set -l standout (set_color $man_standout); or set -l standout (set_color --reverse yellow)
    set -q man_underline; and set -l underline (set_color $man_underline); or set -l underline (set_color -u green)

    # Reset sequence
    set -l end (printf "\e[0m")

    # Set termcap variables for less
    set -lx LESS_TERMCAP_mb $blink      # begin blinking
    set -lx LESS_TERMCAP_md $bold       # begin bold
    set -lx LESS_TERMCAP_me $end        # end mode
    set -lx LESS_TERMCAP_so $standout   # begin standout-mode (search highlights)
    set -lx LESS_TERMCAP_se $end        # end standout-mode
    set -lx LESS_TERMCAP_us $underline  # begin underline
    set -lx LESS_TERMCAP_ue $end        # end underline
    
    # Less options: -R (raw control chars), -s (squeeze multiple blank lines)
    set -lx LESS '-R -s'
    
    # Disable SGR for better compatibility (especially on Fedora)
    set -lx GROFF_NO_SGR yes

    # Handle MANPATH properly
    set -lx MANPATH (string join : $MANPATH)
    if test -z "$MANPATH"
        type -q manpath
        and set MANPATH (command manpath)
    end

    # Add Fish's man pages to MANPATH
    if test -d "$__fish_data_dir/man" -a -n "$MANPATH"
        set MANPATH "$__fish_data_dir/man":$MANPATH
    end

    # Call the actual man command
    command man $argv
end
