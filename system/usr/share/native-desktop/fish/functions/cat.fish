function cat --description "Smart cat with format detection for md/pdf/docx/odt"
    # Skip enhancement for piped use, no file argument, or when flags are passed
    if not isatty stdout; or not isatty stdin; or test (count $argv) -eq 0; or string match -q -- '-*' $argv[1]
        command cat $argv
        return
    end

    # Check file exists
    if not test -e "$argv[1]"
        echo "cat: $argv[1]: No such file or directory" >&2
        return 1
    end

    set -l term_width $COLUMNS
    set -l ext (string match -r '\.[^.]*$' -- "$argv[1]" | string lower)
    switch $ext
        case .pdf
            command -q mutool; or begin
                echo "cat: PDFs need mutool; try: document-viewer $argv[1]" >&2
                return 1
            end
            mutool draw -F txt "$argv[1]" | fold -w $term_width
        case .docx
            python3 -c 'import sys, re, html, zipfile
xml = zipfile.ZipFile(sys.argv[1]).read("word/document.xml").decode()
print(html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"</w:p>", "\n", xml))))' "$argv[1]" | fold -s -w $term_width
        case .odt
            command -q odt2txt; or begin
                echo "cat: .odt files need odt2txt" >&2
                return 1
            end
            odt2txt --width=$term_width "$argv[1]"
        case '*'
            bat --paging=never $argv
    end
end
