function display_bottom_bar --description 'Display the bottom status bar'
    # Atomic lock using mkdir (avoids race condition)
    set -l lock_dir "$HOME/.cache/bottom_bar_lock"

    # Clean stale locks (older than 5 seconds)
    if test -d "$lock_dir"
        set -l lock_age (math (command date +%s) - (path mtime "$lock_dir"; or echo 0))
        if test $lock_age -gt 5
            command rm -rf "$lock_dir" 2>/dev/null
        else
            # Check if it's our lock
            test -f "$lock_dir/pid"; and read -l lock_pid < "$lock_dir/pid"
            test "$lock_pid" != "$fish_pid"; and return
        end
    end

    # Try to acquire lock atomically
    if not command mkdir "$lock_dir" 2>/dev/null
        # Lock exists and is fresh, check if ours
        test -f "$lock_dir/pid"; and read -l lock_pid < "$lock_dir/pid"
        test "$lock_pid" = "$fish_pid"; or return
    end
    echo $fish_pid > "$lock_dir/pid" 2>/dev/null
    set -q __bottom_bar_hidden; and return
    set -q __bottom_bar_rendering; and return
    set -g __bottom_bar_rendering 1
    
    # Get dimensions from the tty itself ($COLUMNS/tput can be stale when inherited via exec)
    set -l size (command stty size </dev/tty 2>/dev/null | string split ' ')
    set -l lines $size[1]
    set -l cols $size[2]
    test -n "$lines"; or set lines (test -n "$LINES"; and echo $LINES; or echo 24)
    test -n "$cols"; or set cols (test -n "$COLUMNS"; and echo $COLUMNS; or echo 80)

    if test $cols -lt 50; or test $lines -lt 5
        set -e __bottom_bar_rendering
        return
    end
    
    set -l bg (set_color -b 2E3440)
    set -l gray1 (set_color -b 485B6A)
    
    set -l separator \uE0BA
    set -l now (command date +%s)

    # === CACHED DATA ===

    # Date - 60s cache
    if not set -q __bottom_bar_date_cache; or test (math $now - $__bottom_bar_date_time) -gt 60
        set -g __bottom_bar_date_cache (command date "+%a, %B %d, %Y" 2>/dev/null || echo "Unknown")
        set -g __bottom_bar_date_time $now
    end
    set -l date $__bottom_bar_date_cache
    
    # Uptime - 30s cache
    if not set -q __bottom_bar_uptime_cache; or test (math $now - $__bottom_bar_uptime_time) -gt 30
        set -g __bottom_bar_uptime_cache (command uptime -p 2>/dev/null | string replace -r '^up ' '' | string replace -r ' minutes?' ' min' || echo "Unknown")
        set -g __bottom_bar_uptime_time $now
    end
    set -l uptime $__bottom_bar_uptime_cache
    
    # Updates - file cache shared by all shells (native list takes ~300ms), recounted
    # in the background whenever native's database or repo lists are newer than it.
    # No segment while there is no count: the first shell, or no repo to ask
    set -l updates_file "$HOME/.cache/fish/native_upgradable"
    set -l updates
    test -f "$updates_file"; and read updates < "$updates_file"
    set -l native_mtimes (path mtime /var/lib/native/native.db /var/cache/native/repos/*)
    if not test -f "$updates_file"; or test (math "max("(string join , -- $native_mtimes 0)")") -gt (path mtime "$updates_file")
        command mkdir -p (path dirname "$updates_file")
        # setsid leaves it to init, which reaps it; as fish's own child it stays
        # a zombie until the next command
        command setsid --fork fish -c "
            if set -l upgradable (command native list --upgradable 2>/dev/null)
                count \$upgradable > '$updates_file.$fish_pid'
            else
                echo > '$updates_file.$fish_pid'
            end
            command mv '$updates_file.$fish_pid' '$updates_file'
        " >/dev/null 2>&1
    end
    
    # Battery - 10s cache with icon lookup; empty on machines without one
    if not set -q __bottom_bar_battery_cache; or test (math $now - $__bottom_bar_battery_time) -gt 10
        set -l battery ""
        set -l battery_icon "󰂎"

        for supply in /sys/class/power_supply/*
            # Mice and headsets are batteries too, with scope Device
            read -l type < $supply/type 2>/dev/null; and test "$type" = Battery; or continue
            set -l scope
            test -e $supply/scope; and read scope < $supply/scope
            test "$scope" = Device; and continue
            read -l bat_status < $supply/status 2>/dev/null
            read -l bat_capacity < $supply/capacity 2>/dev/null
            test -n "$bat_capacity"; or continue

            # Fast icon lookup
            if string match -q "Charging" "$bat_status"
                set battery_icon "󱐋"
            else if string match -q -r "Not charging|Full" "$bat_status"
                set battery_icon "󰚥"
            else
                # Use array lookup for speed
                set -l icons "󰁺" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹"
                set -l idx (math "min(10, max(1, ceil($bat_capacity / 10)))")
                set battery_icon $icons[$idx]
            end
            set battery "$bat_capacity%"
            break
        end

        set -g __bottom_bar_battery_cache "$battery"
        set -g __bottom_bar_battery_icon_cache "$battery_icon"
        set -g __bottom_bar_battery_time $now
    end
    set -l battery $__bottom_bar_battery_cache
    set -l battery_icon $__bottom_bar_battery_icon_cache
    
    # Private IP - 30s cache, faster extraction
    if not set -q __bottom_bar_private_ip_cache; or test (math $now - $__bottom_bar_private_ip_time) -gt 30
        set -l private_ip (command ip -4 -o addr show scope global 2>/dev/null | string match -rg '^\S+\s+\S+\s+\S+\s+([^/\s]+)')[1]
        test -z "$private_ip"; and set private_ip Offline
        set -g __bottom_bar_private_ip_cache $private_ip
        set -g __bottom_bar_private_ip_time $now
    end
    set -l private_ip $__bottom_bar_private_ip_cache
    
    # === BUILD BAR ===
    # Save cursor, disable autowrap, and move to bottom
    echo -en "\033[s\033[?7l\033[$lines;0H\033[K$bg"
    
    # One segment each: icon colour, icon, text. Backgrounds alternate.
    set -l segments
    test -n "$updates"; and set -a segments ED6B72 󰚰 "$updates"
    test -n "$battery"; and set -a segments E89B6B "$battery_icon" "$battery"
    set -a segments EACB8B 󰃭 "$date" 9BCA96 󰅐 "$uptime" 81A1C1 󰩟 "$private_ip"

    set -l bar_content
    set -l from 2E3440
    set -l to 5A6B7A
    for i in (seq 1 3 (count $segments))
        set -l icon (set_color $segments[$i] -b $to)
        set -l text (set_color normal -b $to)
        set bar_content "$bar_content"(set_color $to -b $from)"$separator$icon "$segments[(math $i + 1)]" $text"$segments[(math $i + 2)]" "
        set from $to
        test $to = 5A6B7A; and set to 485B6A; or set to 5A6B7A
    end
    
    # Calculate visible length
    set -l visible_length (string length --visible "$bar_content")
    
    if test $visible_length -ge $cols
        # Truncate
        echo -n (string shorten --max (math $cols - 1) --char "..." -- "$bar_content")
    else
        # Right-align
        set -l spaces (math $cols - $visible_length)
        test $spaces -gt 0; and printf "\033[%dC" $spaces
        echo -n "$bar_content"
    end
    
    # Fill rest and restore
    echo -en "$gray1\033[K"
    set_color normal
    echo -en "\033[?7h\033[u\r"
    
    set -e __bottom_bar_rendering
end

# Cleanup on exit
function __cleanup_bottom_bar --on-event fish_exit
    set -e __bottom_bar_rendering
    set -e __bottom_bar_hidden

    set -l lock_dir "$HOME/.cache/bottom_bar_lock"
    if test -d "$lock_dir"
        test -f "$lock_dir/pid"; and read -l lock_pid < "$lock_dir/pid"
        test "$lock_pid" = "$fish_pid"; and command rm -rf "$lock_dir" 2>/dev/null
    end
end

function reset_bottom_bar_global --description "Reset bottom bar locks and cache"
    command rm -rf "$HOME/.cache/bottom_bar_lock" 2>/dev/null
    echo "Bottom bar reset - will show in next fresh terminal"
end
