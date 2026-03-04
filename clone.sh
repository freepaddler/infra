#!/bin/sh

set -eu

usage() {
    echo "Usage: sh clone.sh <repo-url> <branch> [destination]" >&2
    exit 1
}

[ "$#" -ge 2 ] && [ "$#" -le 3 ] || usage

repo_url=$1
branch=$2
target_dir=${3:-$branch}

if [ -d "$target_dir/.git" ]; then
    git -C "$target_dir" pull --ff-only
    exit 0
fi

if [ -e "$target_dir" ]; then
    echo "Target path already exists: $target_dir" >&2
    exit 1
fi

git clone --depth=1 --branch "$branch" --single-branch "$repo_url" "$target_dir"
