#!/bin/bash

set -ex

packer init .

packer validate debian.pkr.hcl

PACKER_LOG=1 PACKER_LOG_PATH=packer.log packer build debian.pkr.hcl

CHKSUM=$(sha256sum debian.box | cut -f 1 -d ' ')
VERSION=$(date +13.%Y%m%d-%H%M)
BOXURL=$(printf "file://%s/debian.box" $(pwd))

jq --arg checksum "$CHKSUM" '.versions[0].providers[0].checksum = $checksum' debian.box.template.json > debian.box.json

jq --arg version "$VERSION" '.versions[0].version = $version' debian.box.json > debian.box.1.json
mv debian.box.1.json debian.box.json

jq --arg url "$BOXURL" '.versions[0].providers[0].url = $url' debian.box.json > debian.box.1.json
mv debian.box.1.json debian.box.json

cat debian.box.json | jq

vagrant box add debian.box.json

rm -v debian.box debian.box.json

