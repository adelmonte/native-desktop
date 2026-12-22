function fish_greeting
    # Only greet in the first terminal: skip if fish is already running on another tty.
    # Interactive shells register "pid -> tty" in a runtime dir instead of asking ps,
    # which costs 5-20ms on every new terminal.
    set -l dir (set -q XDG_RUNTIME_DIR; and echo $XDG_RUNTIME_DIR; or echo /tmp)/fish-ttys-$USER
    set -l own_tty (path resolve /proc/self/fd/0)
    set -l other 0
    for f in $dir/*
        set -l pid (path basename $f)
        test "$pid" = "$fish_pid"; and continue
        if read -l comm < /proc/$pid/comm 2>/dev/null; and test "$comm" = fish
            read -l tty < $f
            test "$tty" != "$own_tty"; and set other 1
        else
            command rm -f $f
        end
    end

    if string match -qr '^/dev/(pts/|tty)' -- $own_tty
        test -d $dir; or command mkdir -p -m 700 $dir
        echo $own_tty > $dir/$fish_pid
        function __fish_tty_unregister --on-event fish_exit -V dir
            command rm -f $dir/$fish_pid
        end
    end

    test $other -eq 1; and return

    set_color 7eaDD4
    echo "󰙊 hey $USER!"
    set_color normal
end
