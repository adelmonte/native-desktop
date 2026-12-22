function extract --description "Extract various archive formats"
    argparse 'l/list' 'C=' 'h/help' -- $argv
    or return

    if set -q _flag_help; or test (count $argv) -eq 0
        echo (set_color green)"Usage:"(set_color normal)" extract [options] <archive> [archive2 ...]"
        echo
        echo (set_color cyan)"Options:"(set_color normal)
        echo "  -l, --list        List archive contents without extracting"
        echo "  -C <dir>          Extract to specified directory"
        echo "  -h, --help        Show this help"
        echo
        echo (set_color yellow)"Formats:"(set_color normal)
        echo "  .tar.gz/.tgz, .tar.bz2/.tbz2, .tar.xz/.txz"
        echo "  .tar.zst/.tzst, .tar.lz4, .zip, .7z, .rar, .tar"
        echo "  .gz, .bz2, .xz, .zst (single compressed files)"
        echo
        echo (set_color cyan)"Auto-detection:"(set_color normal)
        echo "  If file extension is missing or wrong, format is detected automatically."
        set -q _flag_help
    end

    # Set extraction directory
    set -l extract_dir "."
    if set -q _flag_C
        set extract_dir $_flag_C
        if not test -d "$extract_dir"
            mkdir -p "$extract_dir"
            or begin
                echo (set_color red)"Error:"(set_color normal)" Cannot create directory '$extract_dir'"
                return 1
            end
        end
    end

    for file in $argv
        if not test -f "$file"
            echo (set_color red)"Error:"(set_color normal)" '$file' not found"
            continue
        end

        # Detect format using file command if extension doesn't match
        set -l format ""
        set -l detected ""

        # Try extension first
        switch $file
            case "*.tar.gz" "*.tgz"
                set format "tar.gz"
            case "*.tar.bz2" "*.tbz2"
                set format "tar.bz2"
            case "*.tar.xz" "*.txz"
                set format "tar.xz"
            case "*.tar.zst" "*.tzst"
                set format "tar.zst"
            case "*.tar.lz4"
                set format "tar.lz4"
            case "*.zip"
                set format "zip"
            case "*.7z"
                set format "7z"
            case "*.rar"
                set format "rar"
            case "*.tar"
                set format "tar"
            case "*.gz"
                set format "gz"
            case "*.bz2"
                set format "bz2"
            case "*.xz"
                set format "xz"
            case "*.zst"
                set format "zst"
        end

        # Auto-detect if no format matched
        if test -z "$format"
            set detected (file -b "$file" 2>/dev/null)
            set -l comp ""
            if string match -qi "*gzip*" "$detected"
                set comp "gz"
            else if string match -qi "*bzip2*" "$detected"
                set comp "bz2"
            else if string match -qi "*XZ*" "$detected"
                set comp "xz"
            else if string match -qi "*Zstandard*" "$detected"
                set comp "zst"
            end

            if test -n "$comp"
                # Compressed: a tarball if tar can list it, otherwise a single file
                if tar -tf "$file" >/dev/null 2>&1
                    set format "tar.$comp"
                else
                    set format "$comp"
                end
            else if string match -qi "*Zip*" "$detected"
                set format "zip"
            else if string match -qi "*7-zip*" "$detected"
                set format "7z"
            else if string match -qi "*RAR*" "$detected"
                set format "rar"
            else if string match -qi "*tar*" "$detected"; or string match -qi "*POSIX tar*" "$detected"
                set format "tar"
            else if string match -qi "*LZ4*" "$detected"
                set format "tar.lz4"
            end
        end

        if test -z "$format"
            echo (set_color red)"Error:"(set_color normal)" Cannot determine format for '$file'"
            if test -n "$detected"
                echo "  Detected: $detected"
            end
            continue
        end

        # List mode
        if set -q _flag_list
            echo (set_color cyan)"Contents of $file:"(set_color normal)
            switch $format
                case "tar.gz"
                    tar -tzf "$file"
                case "gz" "bz2" "xz" "zst"
                    echo (path change-extension '' (path basename "$file"))
                case "tar.bz2"
                    tar -tjf "$file"
                case "tar.xz"
                    tar -tJf "$file"
                case "tar.zst"
                    tar --zstd -tf "$file"
                case "tar.lz4"
                    lz4 -dc "$file" | tar -t
                case "zip"
                    unzip -l "$file"
                case "7z"
                    7z l "$file"
                case "rar"
                    unrar l "$file"
                case "tar"
                    tar -tf "$file"
            end
            continue
        end

        # Single compressed files decompress to the name without the extension
        set -l out "$extract_dir/"(path change-extension '' (path basename "$file"))
        test "$out" = "$extract_dir/"(path basename "$file"); and set out "$out.out"

        # Extract
        echo (set_color blue)"Extracting:"(set_color normal)" $file → $extract_dir"
        switch $format
            case "tar.gz"
                tar -xzf "$file" -C "$extract_dir"
            case "gz"
                gzip -dc "$file" > "$out"
            case "bz2"
                bzip2 -dc "$file" > "$out"
            case "xz"
                xz -dc "$file" > "$out"
            case "zst"
                zstd -dcq "$file" > "$out"
            case "tar.bz2"
                tar -xjf "$file" -C "$extract_dir"
            case "tar.xz"
                tar -xJf "$file" -C "$extract_dir"
            case "tar.zst"
                tar --zstd -xf "$file" -C "$extract_dir"
            case "tar.lz4"
                lz4 -dc "$file" | tar -xf - -C "$extract_dir"
            case "zip"
                unzip -q "$file" -d "$extract_dir"
            case "7z"
                7z x -bd -o"$extract_dir" "$file" >/dev/null
            case "rar"
                unrar x -inul "$file" "$extract_dir/"
            case "tar"
                tar -xf "$file" -C "$extract_dir"
            case '*'
                echo (set_color red)"Error:"(set_color normal)" Unsupported format '$format'"
                continue
        end

        if test $status -eq 0
            echo (set_color green)"Extracted:"(set_color normal)" $file"
        else
            echo (set_color red)"Failed:"(set_color normal)" $file"
        end
    end
end
