function list_by_repo --description "Installed packages grouped by repo"
    sqlite3 -readonly -separator ' ' /var/lib/native/native.db \
        "select case when repo = '' then 'local' else repo end, name from packages order by 1, 2" \
    | awk '{printf "\033[1;36m%s\033[0m %s\n", $1, $2}'
end
