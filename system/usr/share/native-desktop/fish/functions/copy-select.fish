function copy-select --description "Select and copy items from terminal output"
    argparse 'h/help' -- $argv
    or return

    if set -q _flag_help
        echo (set_color green)"Usage:"(set_color normal)" copy-select [command ...]"
        echo "       command | copy-select"
        echo
        echo "Extract URLs, IPs, paths, UUIDs, hashes, and other useful strings"
        echo "from output, highlight them inline, and copy a selected one."
        echo
        echo (set_color cyan)"Modes:"(set_color normal)
        echo "  copy-select              Capture the current terminal or Kitty screen"
        echo "  copy-select ip a s       Run command, capture output"
        echo "  ip a s | copy-select     Read from pipe"
        return 0
    end

    set -l tmpfile (mktemp)
    set -l matches_file (mktemp)

    if not isatty stdin
        command cat > $tmpfile
    else if test (count $argv) -gt 0
        eval (string join ' ' -- $argv) > $tmpfile 2>&1
    else if set -q TERMINAL_WINDOW_ID
        terminal @ get-text --extent=screen 2>/dev/null > $tmpfile
    else if set -q KITTY_WINDOW_ID
        kitty @ get-text --extent=screen 2>/dev/null > $tmpfile
    else
        echo "Usage: copy-select [command ...]"
        echo "       command | copy-select"
        rm -f $tmpfile $matches_file
        return 1
    end

    if not test -s $tmpfile
        echo "No content to scan."
        rm -f $tmpfile $matches_file
        return 1
    end

    # Use Python to find patterns, highlight them inline, and save matches
    python3 -c '
import sys, re

raw_file = sys.argv[1]
matches_file = sys.argv[2]

with open(raw_file) as f:
    content = f.read()

patterns = [
    (r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b", "UUID"),
    (r"https?://[^\s<>\"'\'']+", "URL"),
    (r"\b(?:[0-9]{1,3}\.){3}[0-9]{1,3}(?:/[0-9]{1,2})?\b", "IPv4"),
    (r"\b[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}:[0-9a-fA-F]{2}\b", "MAC"),
    (r"(?:^|[\s])(/[a-zA-Z0-9_.@:~/-]{3,})", "Path"),
    (r"\b[a-zA-Z][a-zA-Z0-9_.-]+\.(?:service|socket|timer|mount|target)\b", "Unit"),
    (r"\b[0-9a-f]{7,40}\b", "Hash"),
    (r"\b(?:lo|eth|wlan|ens|enp|wlp|tun|tap|virbr|ztc|br)[a-zA-Z0-9]+\b", "Iface"),
    (r"\b[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*\.[a-zA-Z]{2,}\b", "Domain"),
]

used = set()
all_matches = []

for regex, name in patterns:
    for m in re.finditer(regex, content):
        text = m.group().strip()
        s, e = m.span()
        if len(text) < 3:
            continue
        if any(p in used for p in range(s, e)):
            continue
        all_matches.append((text, name, s, e))
        used.update(range(s, e))

# Deduplicate by value, keep first 9
seen = set()
unique = []
for text, name, s, e in all_matches:
    if text not in seen:
        seen.add(text)
        unique.append((text, name, s, e))
        if len(unique) >= 9:
            break

if not unique:
    print("No extractable items found.")
    sys.exit(1)

# Highlight matches inline in the output
display = content
for i, (text, name, s, e) in enumerate(unique):
    num = str(i + 1)
    highlighted = f"\033[32m[{num}]\033[33m{text}\033[0m"
    display = display.replace(text, highlighted, 1)

print(display, end="")

with open(matches_file, "w") as f:
    for i, (text, name, s, e) in enumerate(unique):
        f.write(f"{i+1}:{text}\n")
' $tmpfile $matches_file

    if test $status -ne 0; or not test -s $matches_file
        rm -f $tmpfile $matches_file
        return 1
    end

    echo
    read -P "Pick [1-9, q to quit]: " choice < /dev/tty

    if test -z "$choice"; or test "$choice" = q
        rm -f $tmpfile $matches_file
        return 0
    end

    if not string match -qr '^[1-9]$' "$choice"
        echo "Invalid choice."
        rm -f $tmpfile $matches_file
        return 1
    end

    set -l selected (command grep "^$choice:" $matches_file | string replace -r '^[0-9]:' '')

    if test -n "$selected"
        printf "\033]52;c;%s\033\\" (printf '%s' "$selected" | base64 -w0)
        echo (set_color green)"Copied:"(set_color normal)" $selected"
    else
        echo "No match for: $choice"
    end

    rm -f $tmpfile $matches_file
end
