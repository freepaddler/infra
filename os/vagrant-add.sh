#!/usr/bin/env bash

set -euo pipefail

usage() {
    cat <<EOF
Usage: $0 <box-file>

Expected box file name:
  <box>_<version>_<provider>_<arch>.box

Example:
  $0 build/debian_13_vmware_arm64.box
  $0 build/debian-min_13_vmware_arm64.box
  $0 build/alpine_3.23_vmware_aarch64.box
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        -h | --help)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -*)
            echo "unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
        *)
            break
            ;;
    esac
done

[ "$#" -eq 1 ] || {
    usage >&2
    exit 2
}

box_file=$1

[ -f "$box_file" ] || {
    echo "box file not found: $box_file" >&2
    exit 1
}

base=$(basename "$box_file")
name=${base%.box}

IFS=_ read -r box_name os_version provider arch extra <<< "$name"

if [ -n "${extra:-}" ] || [ -z "${box_name:-}" ] || [ -z "${os_version:-}" ] || [ -z "${provider:-}" ] || [ -z "${arch:-}" ]; then
    echo "invalid box file name: $base" >&2
    usage >&2
    exit 2
fi

local_box="${box_name}_${os_version}"

echo "Adding:"
echo "  box:          $local_box"
echo "  provider:     $provider"
echo "  architecture: $arch"
echo "  file:         $box_file"

vagrant box add "$box_file" \
    --name "$local_box" \
    --force
