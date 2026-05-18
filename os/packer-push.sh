#!/usr/bin/env bash

set -euo pipefail

org=freepaddler
release=--release

usage() {
    cat <<EOF
Usage: $0 [--org ORG] [--no-release] <box-file>

Expected box file name:
  <box>_<image_version>_<provider>_<arch>.box

Example:
  $0 build/debian_13_vmware_arm64.box
  $0 build/debian-min_13_vmware_arm64.box
  $0 build/alpine_3.23_vmware_aarch64.box
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --org)
            [ "$#" -ge 2 ] || {
                usage >&2
                exit 2
            }
            org=$2
            shift 2
            ;;
        --no-release)
            release=--no-release
            shift
            ;;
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

IFS=_ read -r box_name image_version provider arch extra <<< "$name"

if [ -n "${extra:-}" ] || [ -z "${box_name:-}" ] || [ -z "${image_version:-}" ] || [ -z "${provider:-}" ] || [ -z "${arch:-}" ]; then
    echo "invalid box file name: $base" >&2
    usage >&2
    exit 2
fi

cloud_box="${org}/${box_name}"

case "$provider" in
    vmware)
        cloud_provider=vmware_desktop
        ;;
    *)
        echo "unsupported provider: $provider" >&2
        exit 2
        ;;
esac

case "$arch" in
    aarch64)
        cloud_arch=arm64
        ;;
    x86_64)
        cloud_arch=amd64
        ;;
    *)
        cloud_arch=$arch
        ;;
esac

token=$(hcp auth print-access-token) || {
    echo "failed to get HCP token; run: hcp auth login" >&2
    exit 1
}

[ -n "$token" ] || {
    echo "empty HCP token; run: hcp auth login" >&2
    exit 1
}

echo "Publishing:"
echo "  box:          $cloud_box"
echo "  version:      $image_version"
echo "  provider:     $cloud_provider"
echo "  architecture: $cloud_arch"
echo "  file:         $box_file"

VAGRANT_CLOUD_TOKEN=$token \
    vagrant cloud publish "$cloud_box" "$image_version" "$cloud_provider" "$box_file" \
    --architecture "$cloud_arch" \
    --force \
    "$release"
