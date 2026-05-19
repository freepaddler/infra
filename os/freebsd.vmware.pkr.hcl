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
  default = "freebsd"
}

variable "os_name" {
  type    = string
  default = "freebsd"
}

variable "os_version" {
  type    = string
  default = "15.0"
}

variable "image_version" {
  type    = string
  default = "15"
}

variable "arch" {
  type    = string
  default = "aarch64"
}

variable "guest_os_type" {
  type    = string
  default = "arm-freebsd14-64"
}

locals {
  provider      = "vmware"
  os_dir            = "${path.root}/${var.os_name}"
  artifact_name = "${var.box_name}_${var.image_version}_${local.provider}_${var.arch}"
  build_id      = formatdate("YYYYMMDDhhmmss", timestamp())
}

source "vmware-iso" "freebsd" {
  vm_name          = local.artifact_name
  output_directory = "output-${local.artifact_name}-${local.build_id}"
  guest_os_type    = var.guest_os_type
  firmware         = "efi"

  iso_url      = "https://download.freebsd.org/releases/arm64/aarch64/ISO-IMAGES/${var.os_version}/FreeBSD-${var.os_version}-RELEASE-arm64-aarch64-bootonly.iso"
  iso_checksum = "file:https://download.freebsd.org/releases/arm64/aarch64/ISO-IMAGES/${var.os_version}/CHECKSUM.SHA256-FreeBSD-${var.os_version}-RELEASE-arm64-aarch64"

  http_directory = "${path.root}/${var.os_name}/http"

  boot_wait = "8s"
  boot_command = [
    "s<wait5><enter>",
    "mdmfs -s 100m md1 /tmp<enter><wait>",
    "dhclient -l /tmp/dhclient.lease em0<enter><wait5>",
    "fetch -o /tmp/installerconfig http://{{ .HTTPIP }}:{{ .HTTPPort }}/installerconfig<enter><wait5>",
    "bsdinstall script /tmp/installerconfig<enter><wait5><enter>"
  ]

  cpus      = 2
  memory    = 1048
  disk_size = 8192

  cdrom_adapter_type   = "sata"
  disk_adapter_type    = "nvme"
  network_adapter_type = "e1000e"

  ssh_username = "vagrant"
  ssh_password = "vagrant"
  ssh_timeout  = "30m"

  shutdown_command = "sudo shutdown -p now"
}

build {
  sources = ["source.vmware-iso.freebsd"]

  provisioner "file" {
    source      = "${path.root}/vagrant-key.pub"
    destination = "/tmp/vagrant-insecure.pub"
  }

  provisioner "shell" {
    scripts = [
      "${path.root}/vagrant-key-install.sh",
      "${local.os_dir}/base.sh",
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
