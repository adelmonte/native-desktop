function list_explicit --description "Packages installed on purpose, with descriptions"
    sqlite3 -readonly -separator \t /var/lib/native/native.db \
        "select name, description from packages where explicit order by name" \
    | awk -F\t '{printf "\033[1;36m%s\033[0m: %s\n", $1, $2}'
end
