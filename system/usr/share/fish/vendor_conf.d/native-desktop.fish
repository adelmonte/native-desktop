# The fish shell of native-desktop, for every user. Your own settings go in
# ~/.config/fish/ and win: config.fish runs after this file, a function there
# replaces one here, and an empty ~/.config/fish/conf.d/native-desktop.fish
# turns all of this off.

set -q EDITOR; or set -gx EDITOR natvim
set -q BAT_THEME; or set -gx BAT_THEME Nord
if not set -q EZA_CONFIG_DIR; and not test -e ~/.config/eza/theme.yml
    set -gx EZA_CONFIG_DIR /usr/share/native-desktop/eza
end

# Extension-only LS_COLORS for fd and other tools.
# File-kind codes (di, fi, ex, ln, etc.) are intentionally omitted so that
# eza falls back to its theme.yml for those.
set -gx LS_COLORS (string join ':' \
    '*.tar=01;31' '*.tgz=01;31' '*.xz=01;31' '*.zst=01;31' \
    '*.zip=01;31' '*.gz=01;31' '*.bz2=01;31' '*.7z=01;31' '*.rar=01;31' \
    '*.jpg=34' '*.jpeg=34' '*.png=34' '*.gif=34' '*.bmp=34' '*.svg=34' '*.webp=34' \
    '*.mp4=01;34' '*.mkv=01;34' '*.avi=01;34' '*.mov=01;34' '*.webm=01;34' \
    '*.mp3=36' '*.flac=36' '*.ogg=36' '*.wav=36' '*.aac=36' \
    '*.pdf=96' '*.doc=96' '*.docx=96' '*.odt=96' \
    '*.rs=92' '*.py=92' '*.js=92' '*.ts=92' '*.go=92' \
    '*.c=92' '*.cpp=92' '*.h=92' '*.sh=92' '*.fish=92' \
    '*.toml=37' '*.yaml=37' '*.yml=37' '*.json=37' \
    '*.conf=37' '*.ini=37' '*.cfg=37' \
    '*.md=93' '*.txt=93' '*.log=35')

set -gx FZF_DEFAULT_OPTS "\
  --color=fg:#D8E1F2,fg+:#1D2B34,bg+:#81A1C1,hl:#EACB8B,hl+:#1D2B34 \
  --color=border:#81A1C1,header:#9FC9E0,gutter:#2E3440 \
  --color=spinner:#9BCA96,info:#A9AFBC,separator:#81A1C1 \
  --color=pointer:#C796C7,marker:#9BCA96,prompt:#81A1C1 \
  --border \
  --prompt='❯ ' \
  --marker='✓' \
  --pointer='▶' \
  --scrollbar='█' \
"

# Everything below is for interactive shells only. Without this, `fish -c` and
# fish scripts pick up the grep/find/cat wrappers and the auto-ls/save-pwd hooks.
status is-interactive; or return

# After your own functions and /etc/fish/functions, before fish's
set -l at (contains -i -- $__fish_sysconf_dir/functions $fish_function_path; or echo 1)
set -g fish_function_path $fish_function_path[1..$at] /usr/share/native-desktop/fish/functions $fish_function_path[(math $at + 1)..]

test -d ~/.cache; or mkdir -p ~/.cache

# from .bashrc to clear greeting
if set -q FROM_BASH
    set -g __greeting_cleared 1
    set -e FROM_BASH
end

#═══════════════════════════════════════════════════════════════════════════
# THEME COLORS
#═══════════════════════════════════════════════════════════════════════════
set -g fish_color_autosuggestion A9AFBC
set -g fish_color_cancel --reverse
set -g fish_color_command C796C7
set -g fish_color_comment 485B6A
set -g fish_color_cwd 9BCA96
set -g fish_color_cwd_root ED6B72
set -g fish_color_end E89B6B
set -g fish_color_error ED6B72
set -g fish_color_escape 82B0D6
set -g fish_color_history_current --bold
set -g fish_color_host D8E1F2
set -g fish_color_host_remote 82B0D6
set -g fish_color_keyword C796C7
set -g fish_color_match 82B0D6
set -g fish_color_normal D8E1F2
set -g fish_color_operator F4B589
set -g fish_color_option EACB8B
set -g fish_color_param 9FC9E0
set -g fish_color_quote EACB8B
set -g fish_color_redirection 9BCA96
set -g fish_color_search_match --background=485B6A
set -g fish_color_selection D8E1F2 --bold --background=BF616A
set -g fish_color_status ED6B72
set -g fish_color_user 9BCA96
set -g fish_color_valid_path --underline

# Tab completion colors (pager)
set -g fish_pager_color_background --background=black
set -g fish_pager_color_completion normal
set -g fish_pager_color_description blue
set -g fish_pager_color_prefix --bold white
set -g fish_pager_color_progress D8E1F2 --background=AB7967
set -g fish_pager_color_selected_background --background=BF616A
set -g fish_pager_color_selected_completion 1D2B34
set -g fish_pager_color_selected_description F9FBFD
set -g fish_pager_color_selected_prefix 1D2B34
set -g fish_pager_color_secondary_prefix F9FBFD

set -g fish_key_bindings fish_default_key_bindings

#═══════════════════════════════════════════════════════════════════════════
# BOTTOM BAR
#═══════════════════════════════════════════════════════════════════════════
# Hide and clear bar when any command is entered
function __combined_preexec --on-event fish_preexec
    # Clear greeting
    if not set -q __greeting_cleared
        printf '\033[2J\033[H'
        fish_prompt
        echo -n $argv[1] | fish_indent --ansi
        set -g __greeting_cleared 1
    end
    # Hide bottom bar
    set -g __bottom_bar_hidden 1
    echo -en "\033[s\033[""$LINES"";0H\033[K\033[u"
end

# Handle terminal resize - clear and restart fish if single window
function __on_terminal_resize --on-signal WINCH
    set -l lines (command stty size </dev/tty 2>/dev/null | string split ' ')[1]
    test -n "$lines"; or set lines $LINES
    echo -en "\033[s\033[""$lines"";0H\033[K\033[u" 2>/dev/null

    # Clear and restart fish if not in multiplexer and bar is visible
    # Drop COLUMNS/LINES so the new fish reads the real tty size instead of a stale inherited one
    if not set -q TMUX; and not set -q STY; and not set -q __bottom_bar_hidden
        clear
        exec env -u COLUMNS -u LINES fish
    end
end

source /usr/share/native-desktop/fish/functions/bottom_bar.fish

if not set -q __bottom_bar_initialized
    set -g __bottom_bar_initialized 1
    function __show_bottom_bar_once --on-event fish_prompt
        display_bottom_bar
        functions -e __show_bottom_bar_once
    end
end

#═══════════════════════════════════════════════════════════════════════════
# DIRECTORY AND PWD MANAGEMENT
#═══════════════════════════════════════════════════════════════════════════
# A new user has no ~/.cache yet, and the bottom bar and the lines below write there
test -d ~/.cache; or command mkdir -p ~/.cache

# Restore last directory when shell starts (skip if launched from file manager)
if test "$PWD" = "$HOME"; and not set -q FROM_FILEMANAGER
    and test -f ~/.cache/last_dir
    and read -l last_dir < ~/.cache/last_dir 2>/dev/null
    and test -d "$last_dir"
    cd $last_dir
end
set -e FROM_FILEMANAGER
set -g __last_prompt_pwd $PWD

# Save PWD for the next session and auto ls, once per directory change at the prompt.
# Hooked to the prompt rather than PWD so cd/pushd inside functions doesn't trigger it.
function __on_prompt_dir_change --on-event fish_prompt --description "Save and list directory after cd"
    test "$PWD" = "$__last_prompt_pwd"; and return
    set -g __last_prompt_pwd $PWD
    echo "$PWD" > ~/.cache/last_dir
    lsa
end

#═══════════════════════════════════════════════════════════════════════════
# BOBTHEFISH THEME
#═══════════════════════════════════════════════════════════════════════════
set -g theme_powerline_fonts yes
set -g theme_nerd_fonts yes
set -g theme_display_git_dirty_verbose yes
set -g theme_display_git_ahead_verbose yes
set -g theme_display_git_stashed_verbose yes
set -g theme_display_jobs_verbose yes
set -g theme_show_exit_status yes
set -g theme_date_format "+%m/%d/%y · %H:%M:%S"
set -g theme_display_go no
set -g theme_display_ruby no
set -g theme_display_node no

#═══════════════════════════════════════════════════════════════════════════
# COMMANDS
#═══════════════════════════════════════════════════════════════════════════
# zoxide's init script is cached (regenerated when zoxide is updated) to skip a
# subprocess on every shell start.
if set -l zoxide_bin (command -s zoxide)
    set -l cache ~/.cache/fish/zoxide_init.fish
    if not test -s $cache; or test $zoxide_bin -nt $cache
        mkdir -p (path dirname $cache)
        zoxide init fish --cmd cd > $cache
    end
    source $cache
end

# Tab completion for paths: directories first
function __custom_path_completion
    set -l token (commandline -ct)
    set -l dirs (__fish_complete_directories "$token" "Directory")
    set -l all_files (__fish_complete_path "$token" "File")
    
    # Filter out directories from files list
    set -l files
    for item in $all_files
        if not string match -q "*/" "$item"
            set -a files $item
        end
    end
    
    # Sort directories alphabetically
    set -l sorted_dirs (printf "%s\n" $dirs | sort)
    
    # Sort files alphabetically  
    set -l sorted_files (printf "%s\n" $files | sort)
    
    # Output directories first, then files
    printf "%s\n" $sorted_dirs $sorted_files
end

# Apply to common commands
for cmd in ls cd cp mv rm cat less more
    complete -c $cmd -e
    complete -c $cmd --keep-order -a '(__custom_path_completion)'
end

#═══════════════════════════════════════════════════════════════════════════
# RGRC COLORIZATION
#═══════════════════════════════════════════════════════════════════════════
# The alias list is cached (regenerated when rgrc is updated) since running
# rgrc and eval'ing each alias was ~40% of startup time. mtr is a TUI and is
# skipped so traceroute/tracepath -> mtr isn't piped through a colorizer.
if set -l rgrc_bin (command -s rgrc)
    set -l cache ~/.cache/fish/rgrc_commands
    if not test -f $cache; or test $rgrc_bin -nt $cache
        mkdir -p (path dirname $cache)
        rgrc --aliases | string replace -rf '^alias ([^=]+)=.*' '$1' | string match -v mtr > $cache
    end
    for cmd in (string split \n < $cache)
        functions -q $cmd; and continue
        function $cmd --wraps $cmd --inherit-variable cmd
            rgrc $cmd $argv
        end
    end
end
