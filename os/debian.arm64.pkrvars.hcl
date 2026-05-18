os_version    = "13.5.0"
image_version = "13"
box_name      = "debian"
arch          = "arm64"
guest_os_type = "arm-debian13-64"

preseed_file = "preseed-13-standard.cfg"

provision_scripts = [
  "base.sh",
  "console.sh",
  "keyboard-apple.sh",
  "../user-chu.sh",
  "clean-image.sh"
]
