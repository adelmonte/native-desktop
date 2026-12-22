function scan --description "Monitor Wi-Fi signal strength (RSSI) for a given SSID"
    argparse 'h/help' -- $argv
    or return

    if set -q _flag_help; or test (count $argv) -eq 0
        echo (set_color green)"Usage:"(set_color normal)" scan <wdev> <ssid>"
        echo
        echo "Monitor the signal strength (RSSI) of a Wi-Fi network."
        echo "Locks onto the SSID's frequency for rapid rescans."
        echo
        echo "Use "(set_color yellow)"iw dev"(set_color normal)" to find your wireless device (e.g. wlan0)."
        echo
        echo "Examples:"
        echo "  scan wlan0 HomeWifi"
        echo "  scan wlan0 'Coffee Shop'"
        return 0
    end

    if test (count $argv) -ne 2
        echo (set_color red)"Error:"(set_color normal)" expected 2 arguments: <wdev> <ssid>"
        echo "Run 'scan --help' for usage"
        return 1
    end

    set -l wdev $argv[1]
    set -l ssid $argv[2]
    set -l ssid_re (string escape --style=regex -- $ssid)

    # Verify the device exists
    if not iw dev $wdev info >/dev/null 2>&1
        echo (set_color red)"Error:"(set_color normal)" wireless device '$wdev' not found"
        echo "Run "(set_color yellow)"iw dev"(set_color normal)" to list available devices"
        return 2
    end

    # Lock onto the SSID's frequency for faster rescans
    echo -n "Locking on '$ssid'... "
    set -l scan_output (sudo iw dev $wdev scan 2>/dev/null)
    if test $status -ne 0
        echo ""
        echo (set_color red)"Error:"(set_color normal)" scan failed (is the device busy?)"
        return 2
    end

    # Parse BSS blocks to find the SSID and its frequency
    # iw output: BSS header, then indented fields like freq: and SSID:
    set -l freq ""
    set -l current_freq ""
    for line in $scan_output
        if string match -qr '^BSS ' $line
            set current_freq ""
        else if string match -qr '^\s*freq:' $line
            set current_freq (string match -r '\d+' $line)
        else if string match -qr "^\s*SSID: $ssid_re\$" $line
            set freq $current_freq
            break
        end
    end

    if test -z "$freq"
        echo ""
        echo (set_color red)"SSID '$ssid' not found"(set_color normal)
        return 2
    end
    echo (set_color green)"done"(set_color normal)" (freq: $freq MHz)"

    echo "Monitoring signal strength... (Ctrl+C to stop)"

    while true
        set -l result (sudo iw dev $wdev scan freq $freq 2>/dev/null)

        # iw puts signal before SSID in each BSS block, so track last seen signal
        set -l sig ""
        set -l last_signal ""
        for line in $result
            if string match -qr '^BSS ' $line
                set last_signal ""
            else if string match -qr '^\s*signal:' $line
                set last_signal (string match -r -- '-?[\d.]+' $line)
            else if string match -qr "SSID: $ssid_re\$" $line
                set sig $last_signal
                break
            end
        end

        if test -n "$sig"
            # Color-code signal strength
            set -l color red
            if test "$sig" -ge -50 2>/dev/null
                set color green
            else if test "$sig" -ge -70 2>/dev/null
                set color yellow
            end
            echo (set_color $color)"$sig dBm"(set_color normal)
        else
            echo (set_color red)"--- dBm"(set_color normal)
        end

        sleep 1
    end

end
