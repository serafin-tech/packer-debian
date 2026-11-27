packer {
  required_plugins {
    virtualbox = {
      version = "~> 1"
      source  = "github.com/hashicorp/virtualbox"
    }
    vagrant = {
      version = "~> 1"
      source  = "github.com/hashicorp/vagrant"
    }
  }
}

source "virtualbox-iso" "debian" {
  iso_url          = "debian.iso.dir/debian-13.8.0-amd64-netinst.iso"
  iso_checksum     = "sha256:3770c7a54890f7574a68a8b402e553806a81d6bccfb379554caad3a9a857931e"
  ssh_username     = "vagrant"
  ssh_password     = "vagrant"
  ssh_timeout      = "20m"
  shutdown_command = "sudo shutdown -P now"
  vm_name          = "debian-vagrant"
  cpus             = 2
  memory           = 2048
  disk_size        = 10000
  format           = "ova"
  guest_os_type    = "Debian_64"
  vboxmanage = [
    ["modifyvm", "{{.Name}}", "--nic1", "nat"],
    ["modifyvm", "{{.Name}}", "--nictype1", "82540EM"]
  ]
  http_directory   = "http"
  cd_files         = ["http/cloud-init/meta-data", "http/cloud-init/user-data"]
  cd_label         = "cidata"
  boot_wait        = "5s"
  boot_command = [
    "<esc><wait>",
    "install ",
    "auto=true priority=critical ",
    "net.ifnames=0 biosdevname=0 ",
    "url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg ",
    "netcfg/get_hostname=debian-vagrant netcfg/get_domain=testing.local",
    "<enter><wait>"
  ]
}

build {
  sources = ["source.virtualbox-iso.debian"]

  provisioner "shell" {
    inline = [
      "sudo cloud-init status --wait",
      "cloud-init query --all >/dev/null",
      "sudo apt-get clean",
      "sudo rm -rf /var/lib/apt/lists/*"
    ]
  }

  post-processors {
    post-processor "vagrant" {
      keep_input_artifact = false
      output              = "debian.box"
      provider_override   = "virtualbox" # Specifies VirtualBox for the box
    }
  }
}
