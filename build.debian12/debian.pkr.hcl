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
  iso_url          = "debian.iso/debian-12.13.0-amd64-netinst.iso"
  iso_checksum     = "sha256:2b880ffabe36dbe04a662a3125e5ecae4db69d0acce257dd74615bbf165ad76e"
  ssh_username     = "root" # Preseed user
  ssh_password     = "password"
  ssh_timeout      = "20m"
  shutdown_command = "sudo shutdown -P now"
  vm_name          = "debian-vagrant"
  cpus             = 2
  memory           = 2048
  disk_size        = 10000
  format           = "ova"
  guest_os_type    = "Debian_64"
  http_directory   = "http" # For preseed.cfg
  boot_wait        = "5s"
  boot_command = [
    "<esc><wait>",
    "install ",
    "auto=true priority=critical ",
    "url=http://{{ .HTTPIP }}:{{ .HTTPPort }}/preseed.cfg ",
    "netcfg/get_hostname=debian-vagrant netcfg/get_domain=testing.local",
    "<enter><wait>"
  ]
}

build {
  sources = ["source.virtualbox-iso.debian"]

  provisioner "shell" {
    inline = [
      "apt-get update",
      "apt-get install -y sudo openssh-server",
      "useradd -m -U vagrant || true",
      "echo vagrant:vagrant | chpasswd",
      "usermod -aG sudo vagrant",
      "echo \"%sudo   ALL=(ALL:ALL) NOPASSWD: ALL\" | sudo tee /etc/sudoers.d/sudo_nopasswd",
      "mkdir -p /home/vagrant/.ssh",
      "echo \"ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMtp+8GCer1Dmi/cp8tbnhYZNfIoi2kxDLp153DltFX7\" > /home/vagrant/.ssh/authorized_keys",
      "chmod 0700 /home/vagrant/.ssh",
      "chmod 0600 /home/vagrant/.ssh/authorized_keys",
      "chown -R vagrant:vagrant /home/vagrant/.ssh"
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
