function paste --description "Paste files from fish clipboard"
    argparse 'r/rename' 'h/help' -- $argv
    or return

    if set -q _flag_help
        echo "Usage: paste [-r|--rename] [target_dir]"
        echo ""
        echo "Options:"
        echo "  -r, --rename    Rename on conflict (add _1, _2, etc.)"
        echo ""
        echo "Paste files from clipboard set by 'copy' or 'snip' commands."
        return 0
    end

    if not set -q FISH_CLIPBOARD_FILES; or test (count $FISH_CLIPBOARD_FILES) -eq 0
        echo "Clipboard is empty"
        return 1
    end

    # Determine target directory
    set -l target_path "$PWD"
    if test (count $argv) -gt 0
        if string match -q '~*' -- $argv[1]
            set target_path (string replace '~' $HOME $argv[1])
        else if string match -q '/*' -- $argv[1]
            set target_path $argv[1]
        else
            set target_path "$PWD/$argv[1]"
        end
    end

    # Remove trailing slash
    set target_path (string replace -r '/$' '' $target_path)

    if not test -d "$target_path"
        echo (set_color red)"Error:"(set_color normal)" '$target_path' is not a directory"
        return 1
    end

    set -l success_count 0
    set -l op_verb "Copied"
    test "$FISH_CLIPBOARD_OPERATION" = "cut"; and set op_verb "Moved"

    for src_file in $FISH_CLIPBOARD_FILES
        if not test -e "$src_file"
            echo (set_color red)"Missing:"(set_color normal)" $src_file"
            continue
        end

        set -l filename (basename "$src_file")
        set -l dest "$target_path/$filename"

        # Handle rename on conflict
        if test -e "$dest"
            if set -q _flag_rename
                set -l base (string replace -r '\.[^.]+$' '' $filename)
                set -l ext (string match -r '\.[^.]+$' $filename)
                set -l counter 1
                while test -e "$target_path/$base"_"$counter$ext"
                    set counter (math $counter + 1)
                end
                set filename "$base"_"$counter$ext"
                set dest "$target_path/$filename"
            else
                echo -n (set_color yellow)"Overwrite"(set_color normal)" $filename? [y/N] "
                read -n 1 response
                echo
                if not string match -qi "y" $response
                    continue
                end
            end
        end

        # -T treats dest as the target itself, so an existing directory is
        # overwritten (merged) instead of getting src nested inside it
        if test "$FISH_CLIPBOARD_OPERATION" = "copy"
            cp -rT "$src_file" "$dest"
        else if test -d "$src_file"; and test -d "$dest"
            # mv can't replace a non-empty directory, so merge then remove the source
            cp -rT "$src_file" "$dest"; and command rm -rf "$src_file"
        else
            mv -T "$src_file" "$dest"
        end

        if test $status -eq 0
            set success_count (math $success_count + 1)
            echo (set_color green)"$op_verb:"(set_color normal)" $filename → $target_path"
        else
            echo (set_color red)"Failed:"(set_color normal)" $filename"
        end
    end

    # Clear clipboard after move operation
    if test "$FISH_CLIPBOARD_OPERATION" = "cut"
        set -eU FISH_CLIPBOARD_FILES
        set -eU FISH_CLIPBOARD_OPERATION
    end

    test $success_count -gt 0
end
