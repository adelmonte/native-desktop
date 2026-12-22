function fzf_tab_complete
    set -l cmd (commandline -p)
    set -l token (commandline -t)
    set -l complist (complete -C"$cmd")
    if test -z "$complist"
        commandline -f complete
        return
    end

    # Single match: insert it directly without spawning awk and fzf
    if test (count $complist) -eq 1
        __fzf_tab_insert "$complist[1]"
        commandline -f repaint
        return
    end

    set -l cache_file "/tmp/fish_desc_cache_$USER"
    test -n "$TMPDIR"; and set cache_file "$TMPDIR/fish_desc_cache_$USER"

    # Determine if we're completing a command name (first token position)
    set -l in_command_position
    if string match -qr '^\s*\S*$' -- "$cmd"
        set in_command_position 1
    end

    # Simple formatting for non-command completions (arguments, files, flags)
    # Skips the expensive cache read entirely
    if not set -q in_command_position[1]
        set -l result (string join \n -- $complist |
            awk -F'\t' '{
                cmd = $1; desc = $2
                useless = (desc == "command" || desc == "command link" || desc == "file" || desc == "directory")
                if (desc != "" && !useless) {
                    desc = toupper(substr(desc, 1, 1)) substr(desc, 2)
                    items[NR] = cmd; descs[NR] = desc
                } else {
                    items[NR] = cmd; descs[NR] = ""
                }
                if (length(cmd) > max_len) max_len = length(cmd)
            }
            END {
                if (max_len > 40) max_len = 40
                for (i = 1; i <= NR; i++) {
                    display = items[i]
                    if (length(display) > 40) display = substr(display, 1, 37) "..."
                    if (descs[i] != "")
                        printf "%s\t%-*s  %s\n", items[i], max_len, display, descs[i]
                    else
                        printf "%s\t%s\n", items[i], items[i]
                }
            }' |
            fzf --height 40% --reverse --query="$token" --delimiter='\t' --with-nth=2,3 --no-sort --exact --scheme=path --select-1 --exit-0)

        __fzf_tab_insert "$result"
        commandline -f repaint
        return
    end

    # Build cache only if missing (once per boot)
    if not test -f "$cache_file"
        set -l temp_dir (mktemp -d)
        or return

        # Man pages (filter out "unknown subject")
        fish -c "apropos -s 1 '' 2>/dev/null | awk '{
            cmd = \$1
            sub(/ \([^)]+\)/, \"\", cmd)
            \$1 = \"\"
            desc = \$0
            sub(/^ \([^)]+\) - /, \"\", desc)
            sub(/^ */, \"\", desc)
            # Skip if description is empty or unknown subject
            if (desc != \"\" && desc != \"(unknown subject)\")
                printf \"%s\tman\t%s\n\", cmd, desc
        }' > $temp_dir/man.txt" &

        # Packages (fallback for commands without man pages)
        sqlite3 -readonly -separator \t /var/lib/native/native.db \
            "select substr(f.path, 9), 'pkg', p.description from files f join packages p on p.name = f.package
             where f.path like 'usr/bin/_%' and f.path not like 'usr/bin/%/%' and p.description != '' group by 1" \
            > $temp_dir/pkg.txt 2>/dev/null &

        # Fish builtins, default functions, and custom functions
        printf "%s\n" \
            "cd\tbuiltin\tChange the current working directory" \
            "echo\tbuiltin\tPrint arguments" \
            "set\tbuiltin\tSet or get shell variables" \
            "read\tbuiltin\tRead input into variables" \
            "string\tbuiltin\tManipulate strings" \
            "test\tbuiltin\tTest conditions" \
            "source\tbuiltin\tRead and execute commands from a file" \
            "alias\tbuiltin\tCreate a function wrapping a command" \
            "exit\tbuiltin\tExit the shell" \
            "type\tbuiltin\tShow command type" \
            "which\tbuiltin\tShow command location" \
            "abbr\tbuiltin\tManage abbreviations" \
            "bind\tbuiltin\tBind key sequences to commands" \
            "builtin\tbuiltin\tRun a builtin command" \
            "command\tbuiltin\tRun a command" \
            "commandline\tbuiltin\tGet or set the command line" \
            "complete\tbuiltin\tEdit command completions" \
            "contains\tbuiltin\tTest if a word is in a list" \
            "count\tbuiltin\tCount the number of arguments" \
            "eval\tbuiltin\tEvaluate a string as a command" \
            "exec\tbuiltin\tReplace the shell with a command" \
            "fg\tbuiltin\tBring job to foreground" \
            "bg\tbuiltin\tSend job to background" \
            "jobs\tbuiltin\tList background jobs" \
            "math\tbuiltin\tPerform mathematical calculations" \
            "printf\tbuiltin\tFormat and print text" \
            "pwd\tbuiltin\tPrint working directory" \
            "random\tbuiltin\tGenerate random numbers" \
            "status\tbuiltin\tQuery fish status" \
            "emit\tbuiltin\tEmit a generic event" \
            "disown\tbuiltin\tRemove a process from the list of jobs" \
            "functions\tbuiltin\tManage fish functions" \
            "return\tbuiltin\tStop the current function" \
            "switch\tbuiltin\tConditionally execute a block of commands" \
            "while\tbuiltin\tPerform a set of commands multiple times" \
            "for\tbuiltin\tPerform a set of commands for each item in a list" \
            "if\tbuiltin\tConditionally execute a command" \
            "begin\tbuiltin\tStart a new block of code" \
            "end\tbuiltin\tEnd a block of code" \
            "not\tbuiltin\tNegate the exit status of a job" \
            "and\tbuiltin\tExecute command if previous succeeded" \
            "or\tbuiltin\tExecute command if previous failed" \
            "break\tbuiltin\tStop the current loop" \
            "continue\tbuiltin\tSkip the rest of the current loop" \
            "wait\tbuiltin\tWait for background processes" \
            "time\tbuiltin\tMeasure how long a command takes" \
            "argparse\tbuiltin\tParse command options" \
            "set_color\tbuiltin\tSet terminal text color" \
            "path\tbuiltin\tManipulate and check paths" \
            "fish_add_path\tbuiltin\tAdd paths to the PATH" \
            "cdh\tbuiltin\tMenu based cd command" \
            "pushd\tbuiltin\tPush directory to stack" \
            "popd\tbuiltin\tPop directory from stack and cd to it" \
            "prevd\tbuiltin\tMove back in the directory history" \
            "nextd\tbuiltin\tMove forward in the directory history" \
            "dirh\tbuiltin\tPrint the current directory history" \
            "dirs\tbuiltin\tPrint directory stack" \
            "history\tbuiltin\tDisplay or manipulate command history" \
            "help\tbuiltin\tShow help for the fish shell" \
            "umask\tbuiltin\tSet default file permission mask" \
            "funced\tbuiltin\tEdit function definition" \
            "funcsave\tbuiltin\tSave function definitions to file" \
            "vared\tbuiltin\tEdit variable value" \
            "export\tbuiltin\tSet env variable (alias for set -gx)" \
            "psub\tbuiltin\tRead stdin into a temp file and output filename" \
            "suspend\tbuiltin\tSuspend the current shell" \
            "fish_config\tbuiltin\tLaunch fish web based configuration" \
            "fish_update_completions\tbuiltin\tUpdate man-page based completions" \
            "contains_seq\tbuiltin\tReturn true if array contains a sequence" \
            "ll\tbuiltin\tList directory contents in long format" \
            "la\tbuiltin\tList directory contents including hidden files" \
            "ssh\tbuiltin\tInteractive SSH with config management" \
            "copy\tbuiltin\tCopy files to fish clipboard" \
            "snip\tbuiltin\tCut files to fish clipboard (for moving)" \
            "paste\tbuiltin\tPaste files from fish clipboard" \
            "clipboard\tbuiltin\tShow fish clipboard contents" \
            "copycat\tbuiltin\tDisplay file contents and copy to clipboard" \
            "copy-select\tbuiltin\tSelect and copy output from last command" \
            "getout\tbuiltin\tCopy terminal output to clipboard" \
            "trash\tbuiltin\tMove files to trash, list, restore, or empty" \
            "compress\tbuiltin\tCompress files/directories to various archive formats" \
            "extract\tbuiltin\tExtract various archive formats" \
            "tldr\tbuiltin\tQuery cht.sh for command cheat sheets" \
            "apro\tbuiltin\tSearch man pages with fzf preview" \
            "private\tbuiltin\tStart fish in private mode (no history)" \
            "no-comment\tbuiltin\tRemove comments from piped input" \
            "cattree\tbuiltin\tRecursively display contents of text files" \
            "git-help\tbuiltin\tDisplay git command reference" \
            "network-help\tbuiltin\tDisplay networking tools reference" \
            > $temp_dir/builtin.txt &

        wait

        # Pre-resolve priority at build time: man > builtin > pkg
        # Output is simple "cmd\tdesc" — no source field needed at runtime
        awk -F'\t' '
            /^#/ { next }
            {
                cmd=$1; src=$2; desc=$3
                prio = (src=="man" ? 3 : (src=="builtin" ? 2 : 1))
                if (!(cmd in best) || prio > best[cmd]) {
                    best[cmd] = prio; out[cmd] = desc
                }
            }
            END { for (c in out) print c "\t" out[c] }
        ' "$temp_dir"/*.txt > "$cache_file"
        rm -rf "$temp_dir"
    end

    # Command-position completion: enrich with cached descriptions
    set -l result (string join \n -- $complist |
              awk -F'\t' -v cache="$cache_file" '
              BEGIN {
                  while ((getline line < cache) > 0) {
                      n = index(line, "\t")
                      if (n > 0) {
                          cmd_desc[substr(line, 1, n-1)] = substr(line, n+1)
                      }
                  }
                  close(cache)
              }
              {
                  cmd = $1
                  fish_desc = $2
                  useless = (fish_desc == "command" || fish_desc == "command link" || fish_desc == "file" || fish_desc == "directory")
                  is_flag = (substr(cmd, 1, 1) == "-")
                  if (is_flag) {
                      desc = (!useless && fish_desc != "") ? fish_desc : ""
                  } else {
                      if (cmd in cmd_desc && cmd_desc[cmd] != "") {
                          desc = cmd_desc[cmd]
                      } else if (fish_desc != "" && !useless) {
                          desc = fish_desc
                      } else {
                          desc = ""
                      }
                  }
                  items[NR] = cmd
                  descs[NR] = desc
                  if (length(cmd) > max_len) max_len = length(cmd)
              }
              END {
                  if (max_len > 40) max_len = 40
                  for (i = 1; i <= NR; i++) {
                      cmd = items[i]
                      desc = descs[i]
                      display = cmd
                      if (length(display) > 40) display = substr(display, 1, 37) "..."
                      if (desc != "") {
                          desc = toupper(substr(desc, 1, 1)) substr(desc, 2)
                          printf "%s\t%-*s  %s\n", cmd, max_len, display, desc
                      } else {
                          printf "%s\t%s\n", cmd, cmd
                      }
                  }
              }' |
              fzf --height 40% --reverse --query="$token" --delimiter='\t' --with-nth=2,3 --no-sort --exact --scheme=path --select-1 --exit-0)

    __fzf_tab_insert "$result"
    commandline -f repaint
end

# Replace the current token with the picked completion, escaped for fish.
# A leading ~ or $ is kept unescaped so it still expands.
function __fzf_tab_insert
    test -n "$argv[1]"; or return
    set -l completion (string split -f1 \t -- "$argv[1]")
    set -l prefix (string match -r '^(?:~|\$)' -- $completion)
    set -l rest (string sub -s (math (string length -- "$prefix") + 1) -- $completion)
    commandline -rt -- "$prefix"(string escape --no-quoted -- $rest)
end
