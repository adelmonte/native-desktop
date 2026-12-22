function less --description "View files with bat pager"
    bat --paging=always --style=numbers,changes,header $argv
end
