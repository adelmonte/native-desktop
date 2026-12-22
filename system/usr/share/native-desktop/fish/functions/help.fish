function help
    clear
    echo
    set_color --bold yellow
    echo "╔════════════════════════════════════════════════════════════════════════════╗"
    echo "║                      FISH SHELL & VIM SHORTCUTS REFERENCE                 ║"
    echo "╚════════════════════════════════════════════════════════════════════════════╝"
    set_color normal
    echo
    
    # Two-column layout
    set_color --bold green
    printf "%-42s %s\n" "🐚 FISH SHELL (Emacs mode - default)" "📝 VIM SHORTCUTS"
    set_color normal
    printf "%-42s %s\n" "──────────────────────────────────────────" "──────────────────────────────────────"
    echo
    
    # Movement section
    set_color --bold cyan
    printf "%-42s %s\n" "CURSOR MOVEMENT:" "MOVEMENT (Normal Mode):"
    set_color normal
    printf "%-42s %s\n" "Ctrl+A / Home: Beginning of line" "h/j/k/l: Left/Down/Up/Right"
    printf "%-42s %s\n" "Ctrl+E / End: End of line" "w/b: Forward/Backward word"  
    printf "%-42s %s\n" "Ctrl+F / →: Forward one character" "0/\$: Beginning/End of line"
    printf "%-42s %s\n" "Ctrl+B / ←: Backward one character" "gg/G: Top/Bottom of file"
    printf "%-42s %s\n" "Alt+F: Forward one word" "Ctrl+f/b: Page down/up"
    printf "%-42s %s\n" "Alt+B: Backward one word" "{/}: Paragraph back/forward"
    echo
    
    # Deletion/Editing section  
    set_color --bold cyan
    printf "%-42s %s\n" "DELETION & EDITING:" "EDITING (Normal Mode):"
    set_color normal
    printf "%-42s %s\n" "Ctrl+H / Backspace: Delete backward" "x: Delete character"
    printf "%-42s %s\n" "Delete: Delete forward" "dd: Delete line"
    printf "%-42s %s\n" "Ctrl+K: Kill to end of line" "dw: Delete word forward"
    printf "%-42s %s\n" "Ctrl+U: Kill to beginning of line" "diw: Delete inner word"
    printf "%-42s %s\n" "Ctrl+W: Kill path component backward" "D: Delete to end of line"
    printf "%-42s %s\n" "Alt+D: Kill word forward" "u: Undo / Ctrl+r: Redo"
    printf "%-42s %s\n" "Ctrl+T: Transpose characters" "cc: Change line"
    printf "%-42s %s\n" "Alt+T: Transpose words" "cw: Change word"
    printf "%-42s %s\n" "Alt+U: Uppercase word" ""
    printf "%-42s %s\n" "Alt+C: Capitalize word" ""
    echo
    
    # History & Navigation
    set_color --bold cyan
    printf "%-42s %s\n" "HISTORY & COMPLETION:" "COPY/PASTE (Normal Mode):"
    set_color normal
    printf "%-42s %s\n" "Ctrl+P / ↑: Previous command" "yy: Copy line"
    printf "%-42s %s\n" "Ctrl+N / ↓: Next command" "yw: Copy word"
    printf "%-42s %s\n" "Ctrl+R: History pager" "p/P: Paste after/before"
    printf "%-42s %s\n" "Alt+↑/↓: History token search" "yiw: Copy inner word"
    printf "%-42s %s\n" "Tab: Complete current token" ""
    printf "%-42s %s\n" "Shift+Tab: Complete + search" ""
    printf "%-42s %s\n" "Alt+→: Next directory" ""
    printf "%-42s %s\n" "Alt+←: Previous directory" ""
    echo
    
    # Special functions
    set_color --bold cyan
    printf "%-42s %s\n" "SPECIAL FUNCTIONS:" "MODES & SEARCH:"
    set_color normal
    printf "%-42s %s\n" "Ctrl+L: Clear screen" "ESC: Normal mode"
    printf "%-42s %s\n" "Ctrl+C: Cancel command line" "i: Insert mode"
    printf "%-42s %s\n" "Ctrl+D: Delete or exit" "v: Visual mode"
    printf "%-42s %s\n" "Ctrl+G: Cancel operation" "/pattern: Search forward"
    printf "%-42s %s\n" "Ctrl+Z/Ctrl+/: Undo" "n/N: Next/Previous match"
    printf "%-42s %s\n" "Alt+S: Add sudo/doas" "*/#: Search word under cursor"
    printf "%-42s %s\n" "Alt+L: List current token" ""
    printf "%-42s %s\n" "Alt+W: What is current token" ""
    printf "%-42s %s\n" "F1: Man page" ""
    printf "%-42s %s\n" "Alt+H: Copy item from screen" ""
    echo
    
    # Mode switching footer
    set_color --bold magenta
    echo "───────────────────────────────────────────────────────────────────────────────"
    printf "%-42s %s\n" "🔄 Switch to Vi mode: fish_vi_key_bindings" "💾 Vim save/quit: ZZ (save+quit)"
    printf "%-42s %s\n" "🔄 Switch to Emacs: fish_default_key_bindings" "💾 Vim quit: ZQ (quit no save)" 
    printf "%-42s %s\n" "📖 See all bindings: bind" ":: Command mode"
    printf "%-42s %s\n" "🔍 Test keys: fish_key_reader" ""
    set_color normal
    echo
end