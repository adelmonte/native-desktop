function clipboard --description "Show fish clipboard contents"
    if contains -- --help $argv; or contains -- -h $argv
        echo (set_color green)"Usage:"(set_color normal)" clipboard"
        echo
        echo "Show the current fish file clipboard contents."
        echo "Files are added with 'copy' or 'snip', and applied with 'paste'."
        echo "See also: copy, snip, paste"
        return 0
    end

    if not set -q FISH_CLIPBOARD_FILES; or test (count $FISH_CLIPBOARD_FILES) -eq 0
        echo "Clipboard is empty"
        return 0
    end

    set -l op "copy"
    set -q FISH_CLIPBOARD_OPERATION; and set op $FISH_CLIPBOARD_OPERATION

    set -l count (count $FISH_CLIPBOARD_FILES)
    set -l op_color green
    test "$op" = "cut"; and set op_color yellow

    echo (set_color $op_color)"Clipboard ($op):"(set_color normal)" $count file(s)"
    echo

    for f in $FISH_CLIPBOARD_FILES
        if test -e "$f"
            set -l size ""
            if test -f "$f"
                set size (command du -h "$f" 2>/dev/null | command cut -f1)
            else if test -d "$f"
                set size "dir"
            end
            printf "  %s  %s\n" (set_color blue)"$size"(set_color normal) "$f"
        else
            printf "  %s  %s\n" (set_color red)"missing"(set_color normal) "$f"
        end
    end
end
