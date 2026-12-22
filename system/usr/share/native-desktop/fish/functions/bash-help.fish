function bash-help
   set_color cyan
   echo "=== BASH SCRIPTING QUICK REFERENCE ==="
   set_color normal
   echo

   set_color red
   echo "VARIABLES:"
   set_color normal
   echo "  name=\"John Doe\"                      # Declare variable"
   echo "  age=30                                 # Number variable"
   echo "  echo \"My name is \$name and I am \$age\"  # Use variables"
   echo "  echo \"\${name}\"                      # Alternative syntax"
   echo
   set_color yellow
   echo "Use when: Storing data, configuration values, user input"
   set_color normal
   echo

   set_color red
   echo "CONDITIONAL STATEMENTS:"
   set_color normal
   echo "  if [ \$num -lt 10 ]; then              # Basic if statement"
   echo "    echo \"Less than 10\""
   echo "  fi"
   echo "  if [ \$grade -ge 90 ]; then            # if-elif-else"
   echo "    echo \"Grade A\""
   echo "  elif [ \$grade -ge 80 ]; then"
   echo "    echo \"Grade B\""
   echo "  else"
   echo "    echo \"Grade C\""
   echo "  fi"
   echo
   set_color yellow
   echo "Use when: Making decisions based on conditions, branching logic"
   set_color normal
   echo

   set_color green
   echo "CONDITIONAL OPERATORS:"
   set_color normal
   echo "  [ 5 -eq 5 ]                            # Equal"
   echo "  [ 5 -ne 3 ]                            # Not equal"
   echo "  [ 5 -gt 3 ]                            # Greater than"
   echo "  [ 3 -lt 5 ]                            # Less than"
   echo "  [ -z \"\$str\" ]                        # String is empty"
   echo "  [ -n \"\$str\" ]                        # String is not empty"
   echo "  [ -f \"file.txt\" ]                     # File exists"
   echo "  [ -d \"/tmp\" ]                         # Directory exists"
   echo "  [ -r \"file.txt\" ]                     # File is readable"
   echo "  [ -x \"script.sh\" ]                    # File is executable"
   echo
   set_color yellow
   echo "Use when: Testing conditions, file checks, string validation"
   set_color normal
   echo

   set_color green
   echo "LOOPS:"
   set_color normal
   echo "  for fruit in apple banana orange; do   # for loop"
   echo "    echo \"Fruit: \$fruit\""
   echo "  done"
   echo "  while [ \$i -lt 5 ]; do                # while loop"
   echo "    echo \"Iteration: \$i\""
   echo "    i=\$((i+1))"
   echo "  done"
   echo "  until [ \$i -ge 5 ]; do                # until loop"
   echo "    echo \"Iteration: \$i\""
   echo "    i=\$((i+1))"
   echo "  done"
   echo
   set_color yellow
   echo "Use when: Repeating tasks, processing lists, counting operations"
   set_color normal
   echo

   set_color blue
   echo "LOOP CONTROL:"
   set_color normal
   echo "  for i in 1 2 3 4 5; do                # break example"
   echo "    if [ \$i -eq 3 ]; then"
   echo "      break                             # Exit loop immediately"
   echo "    fi"
   echo "    echo \"Iteration: \$i\""
   echo "  done"
   echo "  for i in 1 2 3 4 5; do                # continue example"
   echo "    if [ \$i -eq 3 ]; then"
   echo "      continue                          # Skip to next iteration"
   echo "    fi"
   echo "    echo \"Iteration: \$i\""
   echo "  done"
   echo
   set_color yellow
   echo "Use when: Early loop termination, skipping iterations"
   set_color normal
   echo

   set_color blue
   echo "CASE STATEMENTS:"
   set_color normal
   echo "  case \$day in                           # Switch-like statement"
   echo "    \"Monday\")"
   echo "      echo \"Start of week\""
   echo "      ;;"
   echo "    \"Tuesday\" | \"Wednesday\")"
   echo "      echo \"Midweek\""
   echo "      ;;"
   echo "    *)"
   echo "      echo \"Other day\""
   echo "      ;;"
   echo "  esac"
   echo
   set_color yellow
   echo "Use when: Multiple condition matching, menu systems"
   set_color normal
   echo

   set_color magenta
   echo "FUNCTIONS:"
   set_color normal
   echo "  greet() {                              # Function declaration"
   echo "    echo \"Hello, \$1!\""
   echo "  }"
   echo "  greet \"John\"                         # Function call with argument"
   echo "  add() {                                # Function with return"
   echo "    return \$((5 + 10))"
   echo "  }"
   echo "  add"
   echo "  echo \"Sum: \$?\"                      # Get return value"
   echo
   set_color yellow
   echo "Use when: Code reuse, organizing scripts, parameterized operations"
   set_color normal
   echo

   set_color magenta
   echo "ARRAYS:"
   set_color normal
   echo "  fruits=(\"apple\" \"banana\" \"orange\")   # Declare array"
   echo "  echo \"\${fruits[0]}\"                  # Access first element"
   echo "  echo \"\${fruits[@]}\"                  # Access all elements"
   echo "  for fruit in \"\${fruits[@]}\"; do      # Loop through array"
   echo "    echo \"\$fruit\""
   echo "  done"
   echo "  declare -A person                      # Associative array"
   echo "  person[name]=\"John\""
   echo "  echo \"\${person[name]}\""
   echo
   set_color yellow
   echo "Use when: Storing lists, key-value pairs, data collections"
   set_color normal
   echo

   set_color cyan
   echo "PARAMETER EXPANSION:"
   set_color normal
   echo "  \${parameter:-default}                  # Use default if empty"
   echo "  \${parameter:=default}                  # Set default if empty"
   echo "  \${#parameter}                         # String length"
   echo "  \${parameter:2:4}                      # Substring (offset:length)"
   echo "  \${parameter//old/new}                 # Replace all occurrences"
   echo "  \${parameter/old/new}                  # Replace first occurrence"
   echo "  \${parameter%.txt}                     # Remove suffix"
   echo "  \${parameter#prefix}                   # Remove prefix"
   echo
   set_color yellow
   echo "Use when: String manipulation, default values, filename processing"
   set_color normal
   echo

   set_color cyan
   echo "ARITHMETIC:"
   set_color normal
   echo "  sum=\$((5 + 10))                       # Arithmetic expansion"
   echo "  let result=25/5                        # Let command"
   echo "  echo \$((num * 2))                     # Inline calculation"
   echo "  ((counter++))                          # Increment"
   echo "  ((counter--))                          # Decrement"
   echo
   set_color yellow
   echo "Use when: Mathematical operations, counters, calculations"
   set_color normal
   echo

   set_color red
   echo "INPUT/OUTPUT:"
   set_color normal
   echo "  read name                              # Read user input"
   echo "  read -p \"Enter name: \" name           # Prompt and read"
   echo "  read -s password                       # Silent input (passwords)"
   echo "  echo \"Hello\" > file.txt               # Redirect to file"
   echo "  echo \"World\" >> file.txt              # Append to file"
   echo "  command 2> errors.txt                  # Redirect stderr"
   echo "  command &> output.txt                  # Redirect both stdout/stderr"
   echo
   set_color yellow
   echo "Use when: User interaction, file operations, error handling"
   set_color normal
   echo

   set_color red
   echo "COMMAND LINE ARGUMENTS:"
   set_color normal
   echo "  echo \"Script: \$0\"                    # Script name"
   echo "  echo \"First arg: \$1\"                 # First argument"
   echo "  echo \"All args: \$@\"                  # All arguments"
   echo "  echo \"Arg count: \$#\"                 # Number of arguments"
   echo "  while getopts \"h:v\" opt; do           # Parse options"
   echo "    case \$opt in"
   echo "      h) hostname=\$OPTARG ;;"
   echo "      v) verbose=true ;;"
   echo "    esac"
   echo "  done"
   echo
   set_color yellow
   echo "Use when: Script parameters, option parsing, flexible scripts"
   set_color normal
   echo

   set_color green
   echo "HERE DOCUMENTS:"
   set_color normal
   echo "  cat << EOF                             # Multi-line input"
   echo "  Line 1"
   echo "  Line 2"
   echo "  Line 3"
   echo "  EOF"
   echo "  mysql -u user -p << SQL                # Database queries"
   echo "  SELECT * FROM users;"
   echo "  SQL"
   echo
   set_color yellow
   echo "Use when: Multi-line text, configuration files, SQL queries"
   set_color normal
   echo

   set_color green
   echo "DEBUGGING & SIGNALS:"
   set_color normal
   echo "  #!/bin/bash -x                         # Enable debug mode"
   echo "  set -e                                 # Exit on error"
   echo "  set -u                                 # Exit on undefined variable"
   echo "  trap 'echo \"Interrupted\"' INT         # Catch Ctrl+C"
   echo "  trap 'cleanup; exit' EXIT              # Cleanup on exit"
   echo
   set_color yellow
   echo "Use when: Script debugging, error handling, cleanup operations"
   set_color normal
   echo

   # RETURN CODES SECTION
   set_color --bold yellow
   echo "╔════════════════════════════════════════════════════════════════════════════╗"
   echo "║                           BASH RETURN/EXIT CODES                          ║"
   echo "╚════════════════════════════════════════════════════════════════════════════╝"
   set_color normal
   echo
   
   # Standard codes
   set_color --bold cyan
   echo "🎯 STANDARD EXIT CODES:"
   set_color normal
   printf "  %-3s %-35s %s\n" "0" "Success" "Command completed successfully"
   printf "  %-3s %-35s %s\n" "1" "General Error" "Catchall for general errors"
   printf "  %-3s %-35s %s\n" "2" "Misuse of Shell Builtins" "Missing keyword/command"
   printf "  %-3s %-35s %s\n" "126" "Command Cannot Execute" "Permission/not executable"
   printf "  %-3s %-35s %s\n" "127" "Command Not Found" "Illegal command"
   printf "  %-3s %-35s %s\n" "128" "Invalid Exit Argument" "Exit takes 0-255 only"
   echo
   
   # Signal-based codes - split into two columns for better readability
   set_color --bold magenta
   echo "⚡ SIGNAL-BASED EXIT CODES (128 + Signal Number):"
   set_color normal
   echo
   set_color --bold green
   printf "%-40s %s\n" "🔴 COMMON SIGNALS:" "🟡 SYSTEM SIGNALS:"
   set_color normal
   printf "%-40s %s\n" "──────────────────────────────────────" "──────────────────────────────────────"
   printf "%-40s %s\n" "129: SIGHUP - Hangup" "144: SIGSTKFLT - Stack fault"
   printf "%-40s %s\n" "130: SIGINT - Interrupt (Ctrl+C)" "145: SIGCHLD - Child status changed"
   printf "%-40s %s\n" "131: SIGQUIT - Quit" "146: SIGCONT - Continue"
   printf "%-40s %s\n" "132: SIGILL - Illegal instruction" "147: SIGSTOP - Stop"
   printf "%-40s %s\n" "133: SIGTRAP - Trace trap" "148: SIGTSTP - Terminal stop (Ctrl+Z)"
   printf "%-40s %s\n" "134: SIGABRT - Abort" "149: SIGTTIN - Background read from tty"
   printf "%-40s %s\n" "135: SIGBUS - Bus error" "150: SIGTTOU - Background write to tty"
   printf "%-40s %s\n" "136: SIGFPE - Floating point exception" "151: SIGURG - Urgent socket condition"
   printf "%-40s %s\n" "137: SIGKILL - Kill (unblockable)" "152: SIGXCPU - CPU time limit exceeded"
   printf "%-40s %s\n" "138: SIGUSR1 - User defined signal 1" "153: SIGXFSZ - File size limit exceeded"
   printf "%-40s %s\n" "139: SIGSEGV - Segmentation fault" "154: SIGVTALRM - Virtual alarm clock"
   printf "%-40s %s\n" "140: SIGUSR2 - User defined signal 2" "155: SIGPROF - Profiling alarm clock"
   printf "%-40s %s\n" "141: SIGPIPE - Broken pipe" "156: SIGWINCH - Window size change"
   printf "%-40s %s\n" "142: SIGALRM - Alarm clock" "157: SIGIO - I/O now possible"
   printf "%-40s %s\n" "143: SIGTERM - Termination" "158: SIGPWR - Power failure"
   printf "%-40s %s\n" "" "159: SIGSYS - Bad system call"
   echo
   
   # Usage examples
   set_color --bold blue
   echo "💡 EXIT CODE USAGE:"
   set_color normal
   printf "  %-35s %s\n" "echo \$?" "Show last command's exit code"
   printf "  %-35s %s\n" "exit 0" "Exit script successfully"
   printf "  %-35s %s\n" "exit 1" "Exit with general error"
   printf "  %-35s %s\n" "command && echo \"Success\"" "Run on success (exit 0)"
   printf "  %-35s %s\n" "command || echo \"Failed\"" "Run on failure (non-zero)"
   printf "  %-35s %s\n" "if [ \$? -eq 0 ]; then" "Check exit code in condition"
   echo
   
   set_color --bold red
   echo "📋 NOTES:"
   set_color normal
   echo "  • Exit codes range: 0-255"
   echo "  • 0 = success, non-zero = error/failure"
   echo "  • Codes 3-125 available for custom script use"
   echo "  • Signal codes = 128 + signal number"
   echo "  • Scripts inherit the exit code of the last command"
   echo
   
   set_color yellow
   echo "Use when: Error handling, script flow control, debugging failed commands"
   set_color normal
   echo
end