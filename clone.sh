#!/bin/sh

set -eu

archive_url=https://codeload.github.com/freepaddler/infra/tar.gz/refs/heads/main
archive_root=infra-main

usage() {
    echo "Usage: sh clone.sh [--force] <repo-subdir> [target-dir]" >&2
    exit 1
}

force=0
if [ "${1:-}" = "--force" ]; then
    force=1
    shift
fi

[ "$#" -ge 1 ] && [ "$#" -le 2 ] || usage

repo_subdir=$1
target_dir=${2:-$(basename "$repo_subdir")}

case "$repo_subdir" in
    /* | ../* | */../* | *"/.." | "." | "")
        echo "Invalid repo subdir: $repo_subdir" >&2
        exit 1
        ;;
esac

if [ -e "$target_dir" ] && [ "$force" -ne 1 ]; then
    echo "Target path already exists: $target_dir" >&2
    echo "Use --force to replace it." >&2
    exit 1
fi

tmp_root=$(mktemp -d)
archive_file=$tmp_root/repo.tar.gz
extract_root=$tmp_root/extract
source_dir=$extract_root/$archive_root/$repo_subdir

cleanup() {
    rm -rf "$tmp_root"
}

trap cleanup EXIT INT TERM

mkdir -p "$extract_root"
curl -fsSL "$archive_url" -o "$archive_file"
tar -xzf "$archive_file" -C "$extract_root"

if [ ! -d "$source_dir" ]; then
    echo "Repository subdir not found: $repo_subdir" >&2
    exit 1
fi

if [ -e "$target_dir" ]; then
    rm -rf "$target_dir"
fi

mv "$source_dir" "$target_dir"
