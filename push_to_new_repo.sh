#!/bin/bash
# Push this project to a NEW GitHub repo (no vendor/ in history = small push).
#
# 1. Create the new repo: https://github.com/new
#    Name it e.g. question-bank-api (leave README/.gitignore unchecked).
# 2. Run: ./push_to_new_repo.sh https://github.com/sandeepm96/YOUR-REPO-NAME.git

set -e
cd "$(dirname "$0")"

NEW_REPO_URL="${1:?Usage: $0 <new-repo-url>}"

echo "Adding all files (vendor/ is ignored)..."
git add -A
echo "Committing..."
git commit -m "Initial commit: Rails API with User, Question, Answer"
echo "Adding remote 'origin' -> $NEW_REPO_URL"
git remote add origin "$NEW_REPO_URL"
echo "Pushing to origin main..."
git push -u origin main
echo "Done. Your code is at: ${NEW_REPO_URL%.git}"
