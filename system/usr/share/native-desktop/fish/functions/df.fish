function df --wraps df --description "Disk usage with duf, when it's installed"
    if command -q duf
        duf $argv
    else
        command df -h $argv
    end
end
