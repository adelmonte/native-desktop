function private --description "Start fish in private mode (no history)"
    if contains -- --help $argv; or contains -- -h $argv
        echo (set_color green)"Usage:"(set_color normal)" private"
        echo
        echo "Launch a new fish session in private mode."
        echo "Commands run in private mode are not saved to history."
        return 0
    end

    fish --private
end
