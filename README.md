# packer-debian

configuration files to build [Vagrant](https://developer.hashicorp.com/vagrant) images for [VirtualBox](https://www.virtualbox.org/) using [Packer](https://developer.hashicorp.com/packer).

## repo content

```txt
├── build.debian12
│   ├── buildme.sh
│   ├── debian.box.template.json
│   ├── debian.iso
│   ├── debian.pkr.hcl
│   ├── http
│   │   └── preseed.cfg
│   └── packer.log
├── build.debian13
│   ├── buildme.sh
│   ├── debian.box.template.json
│   ├── debian.iso
│   ├── debian.pkr.hcl
│   ├── http
│   │   └── preseed.cfg
│   └── packer.log
├── README.md
├── test.debian12
│   ├── provision_script.sh
│   └── Vagrantfile
└── test.debian13
    ├── provision_script.sh
    └── Vagrantfile
```

- directories `build.xyz` are meant for Packer configuration
- directories `test.xyz` are meant for Vagrant configuration
- directories `debian.iso` are meant to contain debian iso images which can be downloaded from https://cdimage.debian.org/cdimage/archive/

bear in mind that `preseed.cfg` files may require to be updated for newer version of Debian.

## how to build new image

1. ensure you have proper debian ISO image being available in `debian.iso` directories, having ISO image updated SHA256 checksum needs to be updated in packer definition file,
2. ensure you have Packer and Vagrant installed
3. run `buildme.sh` script to build image
4. test image runnig Vagrant in `test.xyz` directories

