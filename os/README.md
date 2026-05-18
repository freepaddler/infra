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

## Vagrantfile example

```ruby
VAGRANT_COMMAND = ARGV[0]

Vagrant.configure("2") do |config|
	if VAGRANT_COMMAND == "ssh"
		config.ssh.username = "chu"
	end

	# alpine
	config.ssh.shell = "/bin/sh"
	config.ssh.sudo_command = "doas %c"

	# vmware
	config.vm.provider "vmware_desktop" do |v|
        v.ssh_info_public = true
        v.allowlist_verified = true
    end

    # https://github.com/devopsgroup-io/vagrant-hostmanager
    config.hostmanager.enabled = true
    config.hostmanager.manage_host = true
    config.hostmanager.manage_guest = true
    config.hostmanager.ignore_private_ip = true
    config.hostmanager.include_offline = true

    config.vm.define "host" do |host|
        host.vm.box = "alpine:3.18.4"
        host.vm.hostname = "host1"
        #host.vm.network :public_network, ip: "172.28.70.31"
        host.vm.synced_folder "srv/", "/srv"
        host.vm.provider "vmware_desktop" do |v|
          v.memory = 2048
          v.cpus = 2
        end
    end

    (1..2).each do |i|
        config.vm.define "otherhost-#{i}" do |oh|
            oh.vm.box = "alpine:3.18.4"
            oh.vm.hostname = "otherhost#{i}"
            #oh.vm.network :public_network, ip: "172.28.70.33"
            #ohvm.network :private_network, ip: "192.168.70.33"
            oh.vm.provision "shell", inline: "echo hello from node #{i-1}"
        end
    end

end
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
