function compress --description "Compress files/directories to various archive formats"
    if test (count $argv) -eq 0; or contains -- --help $argv; or contains -- -h $argv
        echo (set_color green)"Usage:"(set_color normal)" compress <source> [output]"
        echo
        echo (set_color cyan)"Examples:"(set_color normal)
        echo "  compress myfile.txt                # myfile.txt.tar.gz"
        echo "  compress myfile.txt backup.tar.xz  # backup.tar.xz"
        echo "  compress mydir/ archive.tar.zst    # zstd"
        echo
        echo (set_color yellow)"Formats:"(set_color normal)
        echo "  .tar      - No compression"
        echo "  .tar.lz4  - Fastest"
        echo "  .tar.zst  - Fast, good ratio"
        echo "  .tar.gz   - Balanced (default)"
        echo "  .zip      - Cross-platform"
        echo "  .tar.bz2  - Better compression"
        echo "  .tar.xz   - Excellent compression"
        echo "  .7z       - High compression"
        echo "  .rar      - Proprietary"
        echo
        echo "xz and zstd always use all cores; gz/bz2 do too when pigz/pbzip2 are installed."
        test (count $argv) -gt 0
        return
    end

    set -l source $argv[1]
    set -l output $argv[2]

    if not test -e "$source"
        echo (set_color red)"Error:"(set_color normal)" '$source' does not exist"
        return 1
    end

    # Default output
    if test -z "$output"
        set output (path basename -- "$source").tar.gz
    end

    # Extract format from extension
    set -l format (string match -rg '\.(?:tar\.)?(lz4|zst|gz|bz2|xz|tar|zip|7z|rar)$' -- "$output")

    if test -z "$format"
        echo (set_color red)"Error:"(set_color normal)" Cannot determine format from '$output'"
        return 1
    end

    # Check tools
    set -l tool $format
    switch $format
        case zst
            set tool zstd
        case gz tar
            set tool tar
        case bz2
            set tool bzip2
    end
    if not command -q $tool
        echo (set_color red)"Error:"(set_color normal)" $tool not installed"
        return 1
    end

    # Create output directory
    set -l output_dir (path dirname -- "$output")
    if not test -d "$output_dir"
        mkdir -p "$output_dir"
    end

    # Check overwrite
    if test -e "$output"
        echo -n (set_color yellow)"Overwrite"(set_color normal)" '$output'? [y/N] "
        read -n 1 response
        echo
        if not string match -qi "y" $response
            echo (set_color blue)"Aborted"(set_color normal)
            return 1
        end
    end

    set -l src_dir (path dirname -- "$source")
    set -l src_name (path basename -- "$source")
    set -l abs_output (path resolve -- "$output")

    # Compressor program for tar -I (parallel where possible)
    set -l compressor
    switch $format
        case gz
            set compressor gzip
            command -q pigz; and set compressor pigz
        case bz2
            set compressor bzip2
            command -q pbzip2; and set compressor pbzip2
        case xz
            set compressor 'xz -T0'
        case zst
            set compressor 'zstd -T0 -q'
        case lz4
            set compressor lz4
    end

    echo (set_color blue)"Compressing..."(set_color normal)

    set -l rc 0
    switch $format
        case gz bz2 xz zst lz4
            tar -I "$compressor" -cf "$output" -C "$src_dir" "$src_name"
            set rc $status
        case tar
            tar -cf "$output" -C "$src_dir" "$src_name"
            set rc $status
        case zip 7z rar
            pushd "$src_dir"
            switch $format
                case zip
                    zip -qr "$abs_output" "$src_name"
                case 7z
                    7z a -bd "$abs_output" "$src_name" >/dev/null
                case rar
                    rar a -inul "$abs_output" "$src_name"
            end
            set rc $status
            popd
    end

    if test $rc -eq 0
        echo (set_color green)"Created:"(set_color normal)" $output"
        set -l src_size (command du -sh "$source" 2>/dev/null | command cut -f1)
        set -l out_size (command du -sh "$output" 2>/dev/null | command cut -f1)
        if test -n "$src_size" -a -n "$out_size"
            echo (set_color blue)"Size:"(set_color normal)" $src_size → $out_size"
        end
    else
        echo (set_color red)"Failed"(set_color normal)
        return 1
    end
end
