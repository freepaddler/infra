packer {
  required_plugins {
    vmware = {
      version = ">= 2.1.1"
      source  = "github.com/hashicorp/vmware"
    }
    vagrant = {
      version = ">= 1.1.1"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

variable "box_name" {
  type    = string
  default = "alpine"
}

variable "os_name" {
  type    = string
  default = "alpine"
}

variable "os_version" {
  type    = string
  default = "3.23.4"
}

variable "image_version" {
  type    = string
  default = "3.23"
}

variable "arch" {
  type    = string
  default = "aarch64"
}

variable "guest_os_type" {
  type    = string
  default = "arm-other6xlinux-64"
}

variable "iso_flavor" {
  type    = string
  default = "virt"
}

locals {
  provider      = "vmware"
  artifact_name = "${var.box_name}_${var.image_version}_${local.provider}_${var.arch}"
  build_id      = formatdate("YYYYMMDDhhmmss", timestamp())
  os_dir        = "${path.root}/${var.os_name}"
}

source "vmware-iso" "alpine" {
  vm_name          = local.artifact_name
  output_directory = "output-${local.artifact_name}-${local.build_id}"
  guest_os_type    = var.guest_os_type
  firmware         = "efi"

  iso_url      = "https://dl-cdn.alpinelinux.org/alpine/v${regex("^([0-9]+\\.[0-9]+)", var.os_version)[0]}/releases/${var.arch}/alpine-${var.iso_flavor}-${var.os_version}-${var.arch}.iso"
  iso_checksum = "none"

  http_directory = "${local.os_dir}/http"

  boot_wait = "10s"
  boot_command = [
    "root<enter><wait>",
    "ifconfig eth0 up && udhcpc -i eth0<enter><wait10>",
    "wget http://{{ .HTTPIP }}:{{ .HTTPPort }}/answers<enter><wait>",
    "ERASE_DISKS=/dev/nvme0n1 setup-alpine -f ./answers<enter><wait5>",
    "toor<enter><wait>",
    "toor<enter><wait45>",
    "mount /dev/nvme0n1p3 /mnt<enter>",
    "apk --root /mnt --update-cache --no-cache add sudo<enter><wait10>",
    "echo 'vagrant ALL=(ALL:ALL) NOPASSWD: ALL' > /mnt/etc/sudoers.d/vagrant<enter>",
    "chmod 0440 /mnt/etc/sudoers.d/vagrant<enter>",
    "passwd vagrant<enter>",
    "vagrant<enter>",
    "vagrant<enter>",
    "cp -f /etc/shadow /mnt/etc/shadow<enter>",
    "umount /mnt<enter><wait>",
    "reboot<enter>"
  ]

  cpus      = 2
  memory    = 1024
  disk_size = 8192

  cdrom_adapter_type   = "sata"
  disk_adapter_type    = "nvme"
  network_adapter_type = "e1000e"

  ssh_username = "vagrant"
  ssh_password = "vagrant"
  ssh_timeout  = "10m"

  shutdown_command = "sudo poweroff"
}

build {
  sources = ["source.vmware-iso.alpine"]

  provisioner "file" {
    source      = "${path.root}/vagrant-key.pub"
    destination = "/tmp/vagrant-insecure.pub"
  }

  provisioner "shell" {
    scripts = [
      "${path.root}/vagrant-key-install.sh",
      "${local.os_dir}/base.sh",
      "${local.os_dir}/console.sh",
      "${local.os_dir}/keyboard-apple.sh",
      "${local.os_dir}/man.sh",
      "${path.root}/user-chu.sh",
      "${local.os_dir}/clean-image.sh"
    ]
    execute_command = "sudo sh -eux '{{ .Path }}'"
  }

  post-processor "vagrant" {
    provider_override = "vmware"
    output            = "build/${local.artifact_name}.box"
  }
}
