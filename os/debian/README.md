# Debian Images

Vagrant box builds for Debian.

```sh
cd ..
packer init debian.vmware.pkr.hcl
packer build -var-file=debian-min.arm64.pkrvars.hcl debian.vmware.pkr.hcl
```

```sh
cd ..
packer init debian.vmware.pkr.hcl
packer build -var-file=debian.arm64.pkrvars.hcl debian.vmware.pkr.hcl
```

Test a local box:

```sh
vagrant box add ../build/debian_13.5.0_standard_vmware_arm64.box --name freepaddler/debian --box-version 13.5.0 --force
vagrant up
vagrant ssh -c 'uname -a && sudo -n true'
vagrant destroy -f
```

Publish after testing:

```sh
vagrant cloud publish freepaddler/debian 13.5.0 vmware_desktop ../build/debian_13.5.0_standard_vmware_arm64.box --architecture arm64 --release
```
