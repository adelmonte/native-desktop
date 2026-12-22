function snip --description "Cut files to fish clipboard (for moving)"
    argparse 'h/help' -- $argv
    or return

    if set -q _flag_help; or test (count $argv) -eq 0
        echo (set_color green)"Usage:"(set_color normal)" snip <file> [file2 ...]"
        echo
        echo "Cut files to the fish clipboard for moving with 'paste'."
        echo "See also: copy, paste, clipboard"
        return 0
    end

    set -U FISH_CLIPBOARD_FILES
    set -U FISH_CLIPBOARD_OPERATION "cut"

    for file in $argv
        if test -e "$file"
            set -l abs_path (realpath "$file")
            set -a FISH_CLIPBOARD_FILES "$abs_path"
        else
            echo (set_color red)"Not found:"(set_color normal)" $file"
        end
    end

    if test (count $FISH_CLIPBOARD_FILES) -eq 0
        echo "No valid files to snip"
        return 1
    end

    set -l count (count $FISH_CLIPBOARD_FILES)
    if test $count -eq 1
        echo (set_color yellow)"Cut:"(set_color normal)" $FISH_CLIPBOARD_FILES[1]"
    else
        echo (set_color yellow)"Cut $count files:"(set_color normal)
        for f in $FISH_CLIPBOARD_FILES
            echo "  "(basename "$f")
        end
    end
end
