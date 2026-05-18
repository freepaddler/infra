# OS Recipes

Lab recipes and image build definitions for base operating systems.

Build images:

```sh
packer init debian.vmware.pkr.hcl
packer build -var-file=debian-min.arm64.pkrvars.hcl debian.vmware.pkr.hcl
packer build -var-file=debian.arm64.pkrvars.hcl debian.vmware.pkr.hcl
packer build alpine-virt.vmware.arm64.pkr.hcl
```

Add a local build to Vagrant:

```sh
./vagrant-add.sh build/debian_13_vmware_arm64.box
```

Publish a tested build:

```sh
./packer-push.sh build/debian_13_vmware_arm64.box
```

## Manual

Use `vagrant-gui` to manage a VM from the VMware Fusion interface:

```sh
alias vagrant-gui='GUI=1 vagrant '
```

Manual update flow:

```sh
vagrant up debian
vagrant ssh debian
# make changes
vagrant provision debian
vagrant destroy -f debian
```

Manual packaging flow:

```sh
vagrant up debian
vagrant ssh debian
# make changes
vagrant ssh debian -c "sudo sh -s" < debian/clean-image.sh
vm_path=$(find .vagrant/machines/debian/vmware_desktop -maxdepth 2 -name "*.vmx" -print -quit)
./create-vagrant-box.sh "debian_13_vmware_arm64" "$(dirname "$vm_path")"
./vagrant-add.sh build/debian_13_vmware_arm64.box
```

Box maintenance:

```sh
vagrant box list
vagrant box update
vagrant box remove <box>
```

Base image checklist:

- minimal OS installation
- hostname and timezone
- DHCP networking
- `vagrant` user with passwordless sudo
- Vagrant insecure SSH key
- VM tools where needed
- image cleanup before packaging

Download only this directory:

```sh
curl -fsSL https://raw.githubusercontent.com/freepaddler/infra/main/clone.sh | sh -s -- os
```
