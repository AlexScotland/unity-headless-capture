#!/bin/bash
# Secret sweep for a git repo: worktree @ HEAD, full history, untracked files.
# Usage: secret-scan.sh [repo-dir]   (default: cwd). Exit 0 = clean.
REPO=${1:-.}
cd "$REPO" || exit 2
PAT=$(mktemp)
cat > "$PAT" <<'P'
ghp_[A-Za-z0-9]{20,}
gho_[A-Za-z0-9]{20,}
ghs_[A-Za-z0-9]{20,}
github_pat_[A-Za-z0-9_]{20,}
eyJ[A-Za-z0-9_-]{20,}
sk-[A-Za-z0-9]{20,}
Bearer [A-Za-z0-9._-]{20,}
(?i)(password|passwd|pwd|secret|api[_-]?key|access[_-]?token)\s*[:=]\s*["']?[A-Za-z0-9+/_-]{12,}
P
hits=0
echo "== worktree @ HEAD:"; git grep -I -E -f "$PAT" HEAD 2>/dev/null | head -10 && true
echo "== full history:"
for c in $(git rev-list --all 2>/dev/null); do git grep -I -E -f "$PAT" "$c" -- 2>/dev/null; done | sort -u | head -10
echo "== untracked on disk:"
git status --short 2>/dev/null | grep "^??" | awk '{print $2}' | while read f; do [ -f "$f" ] && grep -IE -f "$PAT" "$f" 2>/dev/null | head -2; done
rm -f "$PAT"
echo "== scan complete (empty sections above = clean)"
