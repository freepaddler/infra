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
  default = "debian"
}

variable "os_name" {
  type    = string
  default = "debian"
}

variable "os_version" {
  type    = string
  default = "13.5.0"
}

variable "image_version" {
  type    = string
  default = "13"
}

variable "arch" {
  type    = string
  default = "arm64"
}

variable "guest_os_type" {
  type    = string
  default = "arm-debian13-64"
}

variable "preseed_file" {
  type    = string
  default = "13-preseed.cfg"
}

variable "provision_scripts" {
  type    = list(string)
  default = ["clean-image.sh"]
}

locals {
  provider          = "vmware"
  os_dir            = "${path.root}/${var.os_name}"
  artifact_name     = "${var.box_name}_${var.image_version}_${local.provider}_${var.arch}"
  build_id          = formatdate("YYYYMMDDhhmmss", timestamp())
  provision_scripts = [for script in var.provision_scripts : "${local.os_dir}/${script}"]
}

source "vmware-iso" "debian" {
  vm_name          = local.artifact_name
  output_directory = "output-${local.artifact_name}-${local.build_id}"
  guest_os_type    = var.guest_os_type
  firmware         = "efi"

  iso_url      = "https://cdimage.debian.org/debian-cd/current/${var.arch}/iso-cd/debian-${var.os_version}-${var.arch}-netinst.iso"
  iso_checksum = "file:https://cdimage.debian.org/debian-cd/current/${var.arch}/iso-cd/SHA512SUMS"

  http_directory = "${local.os_dir}/http"

  boot_wait = "10s"
  boot_command = [
    "<wait>e<wait>",
    "<down><down><down>",
    "<right><right><right><right><right><right><right><right><right><right>",
    "<right><right><right><right><right><right><right><right><right><right>",
    "<right><right><right><right><right><right><right><right><right><right>",
    "<right><right><right><wait>",
    " auto-install/enable=true",
    " debconf/priority=critical",
    " preseed/url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/${var.preseed_file} <wait>",
    "<f10><wait>"
  ]

  cpus      = 2
  memory    = 2048
  disk_size = 16384

  cdrom_adapter_type   = "sata"
  disk_adapter_type    = "nvme"
  network_adapter_type = "e1000e"

  ssh_username = "vagrant"
  ssh_password = "vagrant"
  ssh_timeout  = "30m"

  shutdown_command = "echo 'vagrant' | sudo -S shutdown -P now"
}

build {
  sources = ["source.vmware-iso.debian"]

  provisioner "file" {
    source      = "${path.root}/vagrant-key.pub"
    destination = "/tmp/vagrant-insecure.pub"
  }

  provisioner "shell" {
    scripts = concat(
      ["${path.root}/vagrant-key-install.sh"],
      local.provision_scripts
    )
    execute_command = "echo 'vagrant' | sudo -S sh -eux '{{ .Path }}'"
  }

  post-processor "vagrant" {
    provider_override = "vmware"
    output            = "build/${local.artifact_name}.box"
  }
}
