function git-help --description "Display git command reference"
    set_color yellow
    echo "=== GIT MASTER REFERENCE ==="
    set_color normal
    echo

    set_color red
    echo "WHAT IS GIT?"
    set_color normal
    echo "Git is a distributed version control system that tracks changes in your project."
    echo "Everything is stored in a hidden .git/ folder - think of it as a time machine for code."
    echo

    set_color red
    echo "THE ESSENTIAL WORKFLOW:"
    set_color normal
    echo "1. Work - Edit files normally"
    echo "2. Stage - Mark changes to save: git add <file>"
    echo "3. Commit - Create snapshot: git commit -m \"message\""
    echo "4. Push - Upload to remote: git push"
    echo "5. Pull - Download updates: git pull"
    echo

    set_color yellow
    echo "=== INITIAL SETUP (Once Per Machine) ==="
    set_color normal
    echo "git config --global user.name \"Your Name\""
    echo "git config --global user.email \"you@example.com\""
    echo "git config --global init.defaultBranch main"
    echo "git config --list                    # View all settings"
    echo

    set_color yellow
    echo "=== STARTING A REPOSITORY ==="
    set_color normal
    echo "git init                             # Turn folder into Git repo"
    echo "git clone <url>                      # Download existing project"
    echo "git clone <url> <folder-name>        # Clone into specific folder"
    echo

    set_color yellow
    echo "=== DAILY COMMANDS ==="
    set_color normal
    echo

    set_color red
    echo "CHECKING STATUS:"
    set_color normal
    echo "git status                           # What changed? What's staged?"
    echo "git status -s                        # Compact format"
    echo

    set_color red
    echo "STAGING & COMMITTING:"
    set_color normal
    echo "git add <file>                       # Stage specific file"
    echo "git add .                            # Stage everything in current dir"
    echo "git add -A                           # Stage all changes everywhere"
    echo "git add -p <file>                    # Stage specific lines interactively"
    echo
    echo "git commit -m \"message\"              # Commit staged changes"
    echo "git commit -am \"message\"             # Stage tracked files + commit"
    echo "git commit --amend                   # Modify last commit"
    echo

    set_color red
    echo "VIEWING HISTORY:"
    set_color normal
    echo "git log                              # Full commit history"
    echo "git log --oneline                    # Compact one-line format"
    echo "git log --oneline -n 10              # Last 10 commits"
    echo "git log --graph --all                # Visual branch diagram"
    echo "git log --follow <file>              # History of file through renames"
    echo
    echo "git show                             # Details of last commit"
    echo "git show <commit>                    # Details of specific commit"
    echo

    set_color red
    echo "VIEWING CHANGES:"
    set_color normal
    echo "git diff                             # Unstaged changes"
    echo "git diff --staged                    # Staged changes"
    echo "git diff HEAD~1                      # Last commit's changes"
    echo "git diff <branch1>..<branch2>        # Compare branches"
    echo

    set_color yellow
    echo "=== BRANCHING ==="
    set_color normal
    echo "git branch                           # List branches (* = current)"
    echo "git branch <name>                    # Create branch"
    echo "git branch -d <name>                 # Delete merged branch"
    echo "git branch -D <name>                 # Force delete branch"
    echo
    echo "git switch <branch>                  # Switch to branch (recommended)"
    echo "git switch -c <name>                 # Create and switch"
    echo "git checkout <branch>                # Switch to branch (older)"
    echo "git checkout -b <name>               # Create and switch (older)"
    echo
    echo "git merge <branch>                   # Merge branch into current"
    echo "git merge --no-ff <branch>           # Force merge commit"
    echo "git merge --abort                    # Cancel merge"
    echo

    set_color yellow
    echo "=== REMOTE REPOSITORIES ==="
    set_color normal
    echo "git remote -v                        # List remote connections"
    echo "git remote add origin <url>          # Connect to GitHub/remote"
    echo "git remote set-url origin <url>      # Change remote URL"
    echo
    echo "git fetch                            # Download without merging"
    echo "git pull                             # Download and merge"
    echo "git pull --rebase                    # Rebase instead of merge"
    echo
    echo "git push                             # Upload commits"
    echo "git push -u origin <branch>          # Push and set upstream"
    echo "git push --force-with-lease          # Safer force push"
    echo "git push --tags                      # Push tags"
    echo

    set_color yellow
    echo "=== UNDOING CHANGES ==="
    set_color normal
    echo

    set_color red
    echo "UNSTAGE/DISCARD:"
    set_color normal
    echo "git restore <file>                   # Discard working changes"
    echo "git restore --staged <file>          # Unstage file"
    echo "git restore --source=HEAD~1 <file>   # Get file from previous commit"
    echo
    echo "git reset HEAD <file>                # Unstage (older method)"
    echo "git checkout -- <file>               # Discard changes (older)"
    echo

    set_color red
    echo "UNDO COMMITS:"
    set_color normal
    echo "git reset --soft HEAD~1              # Undo commit, keep staged"
    echo "git reset HEAD~1                     # Undo commit, unstage"
    echo "git reset --hard HEAD~1              # Undo commit, DELETE changes ⚠️"
    echo
    echo "git revert <commit>                  # Create new commit undoing old one"
    echo "git revert --no-commit <commit>      # Revert without auto-commit"
    echo

    set_color yellow
    echo "=== STASHING ==="
    set_color normal
    echo "git stash                            # Save work temporarily"
    echo "git stash -u                         # Include untracked files"
    echo "git stash push -m \"message\"          # Stash with description"
    echo
    echo "git stash list                       # See all stashes"
    echo "git stash pop                        # Apply and remove latest"
    echo "git stash apply                      # Apply but keep stash"
    echo "git stash drop                       # Delete stash"
    echo "git stash clear                      # Delete all stashes"
    echo

    set_color yellow
    echo "=== ADVANCED OPERATIONS ==="
    set_color normal
    echo

    set_color red
    echo "REBASE:"
    set_color normal
    echo "git rebase <branch>                  # Replay commits on branch"
    echo "git rebase -i HEAD~3                 # Interactive: edit last 3 commits"
    echo "git rebase --continue                # Continue after conflict"
    echo "git rebase --abort                   # Cancel rebase"
    echo

    set_color red
    echo "CHERRY-PICK:"
    set_color normal
    echo "git cherry-pick <commit>             # Copy commit to current branch"
    echo "git cherry-pick <start>..<end>       # Copy range of commits"
    echo

    set_color red
    echo "TAGS:"
    set_color normal
    echo "git tag                              # List tags"
    echo "git tag v1.0.0                       # Lightweight tag"
    echo "git tag -a v1.0.0 -m \"Release 1.0\"   # Annotated tag"
    echo "git push origin <tag>                # Push specific tag"
    echo "git push --tags                      # Push all tags"
    echo

    set_color red
    echo "CLEANUP:"
    set_color normal
    echo "git clean -n                         # Show what would be deleted"
    echo "git clean -fd                        # Delete untracked files/dirs"
    echo "git gc                               # Optimize repository"
    echo

    set_color yellow
    echo "=== FINDING & DEBUGGING ==="
    set_color normal
    echo "git grep \"pattern\"                   # Search repository content"
    echo "git blame <file>                     # Who wrote each line"
    echo "git bisect start                     # Binary search for bugs"
    echo "git reflog                           # Recovery: see all Git actions"
    echo "git fsck                             # Check repository integrity"
    echo

    set_color yellow
    echo "=== .GITIGNORE PATTERNS ==="
    set_color normal
    echo "Create .gitignore file in project root:"
    echo "  *.log                 # Ignore all log files"
    echo "  node_modules/         # Ignore directory"
    echo "  .env                  # Ignore specific file"
    echo "  !important.log        # Exception: don't ignore"
    echo "  build/                # Build outputs"
    echo "  .DS_Store             # OS files"
    echo

    set_color yellow
    echo "=== THE MENTAL MODEL ==="
    set_color normal
    echo "Working Directory → git add → Staging Area → git commit → Repository → git push → Remote"
    echo
    echo "FILE STATES:"
    echo "  Untracked → Modified → Staged → Committed"
    echo
    echo "BRANCH CONCEPTS:"
    echo "  HEAD = Current commit you're viewing"
    echo "  HEAD~1 = One commit before HEAD"
    echo "  HEAD~3 = Three commits before HEAD"
    echo "  origin = Default name for remote repository"
    echo "  main/master = Default branch name"
    echo

    set_color yellow
    echo "=== QUICK REFERENCE ==="
    set_color normal
    echo "Start new project:      git init → git add . → git commit -m \"Initial\""
    echo "Daily workflow:         git pull → (work) → git add . → git commit → git push"
    echo "New feature:            git switch -c feature → (work) → git push -u origin feature"
    echo "Update from remote:     git fetch → git status → git merge origin/main"
    echo "Fix mistakes:           git reflog → git reset --hard <commit>"
    echo "Resolve conflicts:      (edit files) → git add . → git commit"
    echo

    set_color green
    echo "💡 PRO TIPS:"
    set_color normal
    echo "• Use 'git status' constantly - it's your best friend"
    echo "• Commit often with clear messages"
    echo "• Pull before starting work to avoid conflicts"
    echo "• Never force push to shared branches"
    echo "• Use branches for features, not direct main commits"
    echo "• git reflog can save you from almost any mistake"
    echo

    set_color yellow
    echo "For command-specific help: git <command> --help"
    set_color normal
end