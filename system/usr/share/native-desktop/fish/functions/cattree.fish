function cattree --description "Recursively display contents of text files"
    argparse 'h/help' 'd/depth=' 's/size=' 'a/all' -- $argv
    or return

    if set -q _flag_help
        echo (set_color green)"Usage:"(set_color normal)" cattree [options] [directory]"
        echo
        echo (set_color cyan)"Options:"(set_color normal)
        echo "  -d, --depth <n>     Max directory depth (default: unlimited)"
        echo "  -s, --size <kb>     Skip files larger than <kb> KB (default: 100)"
        echo "  -a, --all           Include gitignored and hidden files"
        echo "  -h, --help          Show this help"
        echo
        echo (set_color cyan)"Examples:"(set_color normal)
        echo "  cattree                   # Current directory, respects .gitignore"
        echo "  cattree -d 2 src/         # Max 2 levels deep in src/"
        echo "  cattree -s 50             # Files under 50KB"
        echo "  cattree -a                # Include gitignored files"
        return 0
    end

    set -l dir "."
    if test (count $argv) -gt 0
        set dir $argv[1]
    end

    if not test -d "$dir"
        echo (set_color red)"Error:"(set_color normal)" '$dir' is not a directory"
        return 1
    end

    # Defaults
    set -l max_size 102400  # 100KB in bytes
    if set -q _flag_size
        set max_size (math "$_flag_size * 1024")
    end

    # Build fd command
    set -l fd_args -t f
    if set -q _flag_depth
        set -a fd_args -d $_flag_depth
    end
    if set -q _flag_all
        set -a fd_args --no-ignore --hidden
    end

    # Check for bat
    set -l has_bat (command -v bat)

    set -l file_count 0
    set -l skipped_count 0

    fd $fd_args . "$dir" | while read -l file
        # Skip binary files
        if file -b --mime-encoding "$file" 2>/dev/null | string match -q "binary"
            continue
        end

        # Check file size
        set -l size (command stat -c%s "$file" 2>/dev/null)
        if test -n "$size" -a "$size" -gt "$max_size"
            set skipped_count (math $skipped_count + 1)
            continue
        end

        set file_count (math $file_count + 1)

        # Print header
        set_color --bold blue
        echo "━━━ $file ━━━"
        set_color normal

        # Display content with line numbers
        if test -n "$has_bat"
            bat --style=numbers --color=always --paging=never "$file" 2>/dev/null; or command cat -n "$file"
        else
            command cat -n "$file"
        end

        echo
    end

    # Summary
    set_color --dim
    echo "─── $file_count file(s) displayed"
    if test $skipped_count -gt 0
        echo "    $skipped_count file(s) skipped (too large)"
    end
    set_color normal
end
