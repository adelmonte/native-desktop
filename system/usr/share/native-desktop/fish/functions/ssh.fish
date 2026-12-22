function ssh --description "Interactive SSH with config management"
    # Only our own flags are handled here, and only in first position; everything
    # else (-p, -L, remote commands, ...) is passed through to ssh untouched
    if contains -- "$argv[1]" -h --help
        echo (set_color green)"Usage:"(set_color normal)" ssh [options] [user@]host"
        echo
        echo (set_color cyan)"Options:"(set_color normal)
        echo "  --copy-id       Copy SSH key to remote host"
        echo "  -h, --help      Show this help"
        echo
        echo (set_color cyan)"Interactive mode:"(set_color normal)" (no arguments)"
        echo "  Enter     Connect to selected host"
        echo "  Del       Delete selected entry"
        echo "  Ctrl+E    Edit selected entry"
        return 0
    end

    if test "$argv[1]" = --copy-id
        if test (count $argv) -lt 2
            echo "Usage: ssh --copy-id [user@]host"
            return 1
        end
        ssh-copy-id $argv[2..]
        return $status
    end

    if test (count $argv) -gt 0
        # Direct connection with optional config save
        if string match -q -- '*@*' $argv[1]
            set -l user (string split -- '@' $argv[1])[1]
            set -l host (string split -- '@' $argv[1])[2]

            # Check if hostname is already in config (as Host alias or HostName value)
            if not awk -v h="$host" '
                /^Host [^*]/ && $2 == h { found = 1; exit }
                /^[[:space:]]*HostName[[:space:]]/ && $2 == h { found = 1; exit }
                END { exit !found }
            ' ~/.ssh/config 2>/dev/null
                read -l -P "Save to SSH config? [y/N] " confirm
                if test "$confirm" = y
                    read -l -P "Nickname (default: $host): " nickname
                    test -z "$nickname"; and set nickname "$host"

                    # Prevent duplicate nicknames
                    if awk -v n="$nickname" '
                        /^Host [^*]/ && $2 == n { found = 1; exit }
                        END { exit !found }
                    ' ~/.ssh/config 2>/dev/null
                        echo (set_color yellow)"Nickname '$nickname' already exists"(set_color normal)
                    else
                        printf "\nHost %s\n    HostName %s\n    User %s\n" "$nickname" "$host" "$user" >> ~/.ssh/config
                        echo (set_color green)"Saved as '$nickname'"(set_color normal)
                    end
                end
            end
        end

        echo (set_color cyan)"ssh $argv"(set_color normal)
        command ssh $argv
        return
    end

    # Interactive mode - no arguments
    while true
        set -l result (awk '
            function repeat(ch, n,    s, i) { s=""; for(i=0;i<n;i++) s=s ch; return s }
            /^Host [^*]/ {
                if (host != "") {
                    if (hostname == "") hostname = host
                    if (user == "") user = "-"
                    data[++count] = host "\t" hostname "\t" user
                    if (length(host) > mh) mh = length(host)
                    if (length(hostname) > mn) mn = length(hostname)
                    if (length(user) > mu) mu = length(user)
                }
                host=$2; hostname=""; user=""
            }
            /^[[:space:]]*HostName[[:space:]]/ { hostname=$2 }
            /^[[:space:]]*User[[:space:]]/ { user=$2 }
            END {
                if (host != "") {
                    if (hostname == "") hostname = host
                    if (user == "") user = "-"
                    data[++count] = host "\t" hostname "\t" user
                    if (length(host) > mh) mh = length(host)
                    if (length(hostname) > mn) mn = length(hostname)
                    if (length(user) > mu) mu = length(user)
                }
                if (count == 0) exit 1
                if (mh < 4) mh = 4
                if (mn < 8) mn = 8
                if (mu < 4) mu = 4
                mh += 2; mu += 2
                fmt = "%-" mh "s %-" mu "s %s\n"
                printf fmt, "HOST", "USER", "HOSTNAME"
                printf fmt, repeat("─", mh-1), repeat("─", mu-1), repeat("─", mn)
                for (i = 1; i <= count; i++) {
                    for (j = i + 1; j <= count; j++) {
                        split(data[i], a, "\t"); split(data[j], b, "\t")
                        if (tolower(a[1]) > tolower(b[1])) {
                            tmp = data[i]; data[i] = data[j]; data[j] = tmp
                        }
                    }
                }
                for (i = 1; i <= count; i++) {
                    split(data[i], f, "\t")
                    printf fmt, f[1], f[3], f[2]
                }
            }
        ' ~/.ssh/config 2>/dev/null | fzf --header-lines=2 --height 100% --reverse \
            --expect=del,ctrl-e \
            --header="Enter: connect │ Del: delete │ Ctrl-E: edit")

        set -l key $result[1]
        set -l selection $result[2]

        if test -z "$selection"
            break
        end

        set -l sel_host (echo "$selection" | awk '{print $1}')
        set -l sel_user (echo "$selection" | awk '{print $2}')
        set -l sel_hostname (echo "$selection" | awk '{print $3}')

        if test "$key" = del
            read -l -P "Delete '$sel_host' ($sel_user@$sel_hostname)? [y/N] " confirm
            if string match -qi y "$confirm"
                set -l range (_ssh_find_entry "$sel_host" "$sel_hostname" "$sel_user")
                if test -n "$range"
                    set -l s (string split , "$range")[1]
                    set -l e (string split , "$range")[2]
                    cp ~/.ssh/config ~/.ssh/config.bak
                    awk -v s="$s" -v e="$e" 'NR < s || NR > e' \
                        ~/.ssh/config.bak > ~/.ssh/config
                    echo (set_color green)"Deleted $sel_host"(set_color normal)
                else
                    echo (set_color red)"Entry not found in config"(set_color normal)
                end
            end
            continue

        else if test "$key" = ctrl-e
            echo (set_color cyan)"Editing: $sel_host"(set_color normal)
            read -l -P "HostName [$sel_hostname]: " new_hostname
            read -l -P "User [$sel_user]: " new_user
            test -z "$new_hostname"; and set new_hostname "$sel_hostname"
            test -z "$new_user"; and set new_user "$sel_user"

            set -l range (_ssh_find_entry "$sel_host" "$sel_hostname" "$sel_user")
            if test -n "$range"
                set -l s (string split , "$range")[1]
                set -l e (string split , "$range")[2]
                cp ~/.ssh/config ~/.ssh/config.bak
                awk -v s="$s" -v e="$e" -v hn="$new_hostname" -v usr="$new_user" '
                    NR >= s && NR <= e && /^[[:space:]]*HostName[[:space:]]/ { $0 = "    HostName " hn }
                    NR >= s && NR <= e && /^[[:space:]]*User[[:space:]]/ { $0 = "    User " usr }
                    { print }
                ' ~/.ssh/config.bak > ~/.ssh/config
                echo (set_color green)"Updated $sel_host"(set_color normal)
            else
                echo (set_color red)"Entry not found in config"(set_color normal)
            end
            continue

        else
            # Enter - connect
            echo (set_color cyan)"ssh $sel_host"(set_color normal)
            command ssh "$sel_host"
            break
        end
    end
end

function _ssh_find_entry --argument-names target host_addr user_name --description "Find line range of SSH config entry"
    awk -v target="$target" -v hn="$host_addr" -v usr="$user_name" '
        /^Host [^*]/ {
            if (start != "") {
                if (hname == "") hname = h
                if (u == "") u = "-"
                if (h == target && hname == hn && u == usr && !found) {
                    print start "," NR-1
                    found = 1
                }
            }
            start = NR; h = $2; hname = ""; u = ""
        }
        /^[[:space:]]*HostName[[:space:]]/ { hname = $2 }
        /^[[:space:]]*User[[:space:]]/ { u = $2 }
        END {
            if (start != "") {
                if (hname == "") hname = h
                if (u == "") u = "-"
                if (h == target && hname == hn && u == usr && !found) {
                    print start "," NR
                }
            }
        }
    ' ~/.ssh/config 2>/dev/null
end
