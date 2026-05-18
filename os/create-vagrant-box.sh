#!/bin/sh

set -e

if [ $# -ne 2 ]; then
    echo "Usage: $0 <box_name> <vm_path>"
    echo "  <box_name>  : name of the vagrant box to create"
    echo "  <vm_path>   : path to the .vmwarevm bundle (can be found in VMware GUI or in .vagrant dir)"
    exit 1
fi
vm_name="$1"
vm_path="$2"
pwd=$(pwd)
scriptDir=$(dirname "$(readlink -f -- "$0")")
dest_dir="$scriptDir/build"
mkdir -p "$dest_dir"

clone_path="$dest_dir/${vm_name}_clone"
vmrun="/Applications/VMware Fusion.app/Contents/Library/vmrun"

src_vmx=$(find "$vm_path" -maxdepth 1 -name "*.vmx" | head -n 1)
if [ -z "$src_vmx" ]; then
    echo "Error: no .vmx file found in '$vm_path'"
    exit 1
fi

dst_vmx="$clone_path/${vm_name}.vmx"



echo ">>> Cloning VM"
"$vmrun" clone "$src_vmx" "$dst_vmx" full

cd "$clone_path" || {
    echo "Error: '$clone_path' is not a valid directory"
    exit 1
}

diskmanager="/Applications/VMware Fusion.app/Contents/Library/vmware-vdiskmanager"

echo ">>> Removing all snapshots from cloned VM"
for snapshot in $("$vmrun" listSnapshots "$clone_path" | tail -n +2); do
    echo "  deleting snapshot: $snapshot"
    "$vmrun" deleteSnapshot "$clone_path" "$snapshot"
done

echo ">>> Creating vagrant vmware_desktop box:"
echo "  '$vm_name'"

if [ -f "$dest_dir/$vm_name.box" ]; then
    echo "box '$vm_name.box' already exists in '$dest_dir'"
    while true; do
        read -p "  overwrite? [yes/No] " yn
        case $yn in
            [Yy]*)
                break
                ;;
            '' | [Nn]*)
                cd "$pwd"
                exit 1
                ;;
            *)
                echo "    expected answer: 'yes' or 'no'"
                ;;
        esac
    done
fi

echo ">>> Compressing vm disks"
for disk in ./*.vmdk; do
    head -3 "$disk" | grep -qF "# Disk DescriptorFile" || continue
    "$diskmanager" -d "$disk" 2> /dev/null
    "$diskmanager" -k "$disk" 2> /dev/null
done

echo ">>> Removing vm options"
for vmx in ./*.vmx; do
    sed -i '' -r '/^sharedfolder[0-9]+/d' "$vmx"
done

echo '{"provider":"vmware_desktop"}' > metadata.json

echo ">>> Creating archive"
tar cvzf "$dest_dir/$vm_name.box" \
    metadata.json \
    ./*.vmdk \
    ./*.nvram \
    ./*.vmx \
    ./*.vmxf \
    ./*.vmsd

rm -f metadata.json

echo ">>> Cleaning up cloned VM directory"
rm -rf "$clone_path"

cd "$pwd"

echo ">>> Done creating vagrant vmware_desktop box"
echo "  vagrant box add '$dest_dir/$vm_name.box' --force --name '$vm_name' "
