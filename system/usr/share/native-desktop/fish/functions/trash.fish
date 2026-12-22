function trash --description "Move files to trash, list, restore, or empty"
    argparse 'r/restore' 'l/list' 'e/empty' 'h/help' -- $argv
    or return

    set -l trash_dir "$HOME/.local/share/Trash/files"
    set -l info_dir "$HOME/.local/share/Trash/info"
    # Globs instead of ls: ls is an eza wrapper with icons/headers
    set -l trash_files $trash_dir/* $trash_dir/.*

    if set -q _flag_help
        echo (set_color green)"Usage:"(set_color normal)" trash [options] [files...]"
        echo
        echo (set_color cyan)"Options:"(set_color normal)
        echo "  -l, --list      List trash contents"
        echo "  -r, --restore   Restore files from trash (interactive)"
        echo "  -e, --empty     Empty the trash"
        echo "  -h, --help      Show this help"
        echo
        echo (set_color cyan)"Examples:"(set_color normal)
        echo "  trash file.txt        Move file to trash"
        echo "  trash -l              List trash contents"
        echo "  trash -r              Restore files interactively"
        echo "  trash                 Show trash and offer to empty"
        return 0
    end

    # List trash contents
    if set -q _flag_list
        if test (count $trash_files) -eq 0
            echo "Trash is empty."
            return 0
        end
        echo (set_color cyan)"Trash contents:"(set_color normal)
        for file in $trash_files
            set -l name (basename "$file")
            set -l info_file "$info_dir/$name.trashinfo"
            set -l orig_path ""
            set -l del_date ""
            if test -f "$info_file"
                set orig_path (string replace -rf '^Path=' '' < "$info_file" | string unescape --style=url)
                set del_date (string replace -rf '^DeletionDate=([^T]*).*' '$1' < "$info_file")
            end
            set -l size ""
            if test -f "$file"
                set size (command du -h "$file" 2>/dev/null | command cut -f1)
            else if test -d "$file"
                set size "dir"
            end
            printf "  %s  %s  %s\n" (set_color blue)"$size"(set_color normal) (set_color yellow)"$del_date"(set_color normal) "$name"
            if test -n "$orig_path"
                printf "       └─ %s\n" (set_color --dim)"$orig_path"(set_color normal)
            end
        end
        return 0
    end

    # Empty trash
    if set -q _flag_empty
        if test (count $trash_files) -eq 0
            echo "Trash is already empty."
            return 0
        end
        set -l count (count $trash_files)
        echo -n (set_color yellow)"Empty trash ($count items)?"(set_color normal)" [y/N] "
        read -n 1 confirm
        echo
        if string match -qi "y" $confirm
            gio trash --empty
            echo (set_color green)"Trash emptied."(set_color normal)
        else
            echo "Cancelled."
        end
        return 0
    end

    # Restore from trash
    if set -q _flag_restore
        if test (count $trash_files) -eq 0
            echo "Trash is empty."
            return 0
        end

        # Build list with original paths for fzf
        set -l items
        for file in $trash_files
            set -l name (basename "$file")
            set -l info_file "$info_dir/$name.trashinfo"
            set -l orig_path ""
            if test -f "$info_file"
                set orig_path (string replace -rf '^Path=' '' < "$info_file" | string unescape --style=url)
            end
            set -a items "$name\t$orig_path"
        end

        set -l selected (printf "%s\n" $items | fzf --height 40% --reverse \
            --header="Select file to restore (Tab for multi-select)" \
            --multi --delimiter='\t' --with-nth=1,2 \
            --preview="ls -lh '$trash_dir/'{1}" \
            --bind 'ctrl-a:select-all')

        if test -z "$selected"
            return 0
        end

        for line in $selected
            set -l name (echo "$line" | command cut -f1)
            set -l orig_path (echo "$line" | command cut -f2)
            set -l trash_file "$trash_dir/$name"
            set -l info_file "$info_dir/$name.trashinfo"

            if test -z "$orig_path"
                set orig_path "$PWD/$name"
            end

            # Check if destination exists
            if test -e "$orig_path"
                echo -n (set_color yellow)"Overwrite"(set_color normal)" $orig_path? [y/N] "
                read -n 1 confirm
                echo
                if not string match -qi "y" $confirm
                    continue
                end
            end

            # Ensure parent directory exists
            set -l parent_dir (dirname "$orig_path")
            if not test -d "$parent_dir"
                mkdir -p "$parent_dir"
            end

            mv "$trash_file" "$orig_path"
            if test $status -eq 0
                rm -f "$info_file"
                echo (set_color green)"Restored:"(set_color normal)" $orig_path"
            else
                echo (set_color red)"Failed:"(set_color normal)" $name"
            end
        end
        return 0
    end

    # Move files to trash
    if test (count $argv) -gt 0
        gio trash $argv
        return $status
    end

    # Default: show trash contents and offer to empty
    if test (count $trash_files) -eq 0
        echo "Trash is empty."
        return 0
    end

    echo (set_color cyan)"Trash contents:"(set_color normal)
    command ls -lhA $trash_dir
    echo
    read -l -P "Empty trash? [y/N] " confirm

    switch $confirm
        case Y y
            gio trash --empty
            echo (set_color green)"Trash emptied."(set_color normal)
        case '*'
            echo "Trash not emptied."
    end
end
