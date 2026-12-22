function diff --wraps diff --description "Diff with delta side-by-side, when it's installed"
    if command -q delta
        delta --side-by-side $argv
    else
        command diff --color=auto $argv
    end
end
