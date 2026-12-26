#!/usr/bin/env bash
# GitHub Pages runs Jekyll after deployment. Give it one input page per
# month; Jekyll supplies the published posts and their actual permalinks.
set -euo pipefail

post_paths() {
  printf '%s\n' docs/_posts/*.md
  # The deploy action keeps older posts on gh-pages, not in the checkout.
  if [[ ${1:-} == --include-published ]]; then
    branch=$(git ls-remote --heads origin refs/heads/gh-pages)
    [[ -n $branch ]] || return 0
    git fetch --depth=1 --filter=blob:none origin gh-pages
    git ls-tree -r --name-only FETCH_HEAD -- _posts
  fi
}

mkdir -p docs/lang-index
post_paths "$@" | sed -nE 's|^(docs/)?_posts/([0-9]{4}-[0-9]{2})-.*|\2|p' |
  sort -u | while read -r month; do
    printf '%s\n' '---' 'layout: null' "month: \"$month\"" '---' '{% include language-index.json %}' > "docs/lang-index/$month.json"
  done
