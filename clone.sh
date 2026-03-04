#!/bin/sh

set -eu

usage() {
    echo "Usage: sh clone.sh <repo-url> <directory> [branch]" >&2
    exit 1
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage

repo_url=$1
target_dir=$2
branch=${3:-main}
repo_dir=$(basename "$repo_url")

case "$repo_dir" in
  *.git) repo_dir=${repo_dir%.git} ;;
esac

if [ -d "$target_dir/.git" ]; then
    git -C "$target_dir" pull --ff-only origin "$branch"
    exit 0
fi

if [ -e "$target_dir" ]; then
    echo "Target path already exists: $target_dir" >&2
    exit 1
fi

mkdir -p "$target_dir"
git -C "$target_dir" init
git -C "$target_dir" remote add origin "$repo_url"
git -C "$target_dir" config core.sparseCheckout true
mkdir -p "$target_dir/.git/info"
printf '/%s/\n' "$target_dir" > "$target_dir/.git/info/sparse-checkout"
git -C "$target_dir" pull --depth=1 origin "$branch"
git -C "$target_dir" branch --set-upstream-to="origin/$branch" "$branch" >/dev/null 2>&1 || true
git -C "$target_dir" config advice.detachedHead false

