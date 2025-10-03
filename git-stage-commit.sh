#!/bin/bash

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 <repo_dir1> [<repo_dir2> ... <repo_dirN>]"
    exit 1
fi

for dir in "$@"; do
    echo "Processing directory: $dir"
    if [ ! -d "$dir/.git" ]; then
        echo "  Skipped: $dir is not a git repository."
        continue
    fi

    cd "$dir" || { echo "  Failed to cd into $dir"; continue; }

    # Show current branch
    current_branch=$(git rev-parse --abbrev-ref HEAD)
    echo "  Current branch: $current_branch"

    # Prompt for branch name
    read -rp "  Enter branch to use for $dir (leave empty to use current): " branch

    if [ -n "$branch" ] && [ "$branch" != "$current_branch" ]; then
        git fetch
        # Check if branch exists locally or remotely
        if git show-ref --verify --quiet "refs/heads/$branch"; then
            git checkout "$branch"
        else
            if git ls-remote --exit-code --heads origin "$branch" > /dev/null 2>&1; then
                git checkout -b "$branch" origin/"$branch"
            else
                git checkout -b "$branch"
            fi
        fi
        current_branch="$branch"
    fi

    git status

    read -rp "  Enter commit message for $dir ($current_branch, leave empty to skip): " commit_msg

    if [ -z "$commit_msg" ]; then
        echo "  Skipped: No commit message provided."
        cd - > /dev/null
        continue
    fi

    git add .
    git commit -m "$commit_msg"
    git push -u origin "$current_branch"

    cd - > /dev/null
done
