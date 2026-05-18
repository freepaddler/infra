os_version    = "13.5.0"
image_version = "13"
box_name      = "debian-min"
arch          = "arm64"
guest_os_type = "arm-debian13-64"

preseed_file = "preseed-13-min.cfg"

provision_scripts = [
  "clean-image.sh"
]
