#! /bin/bash

set -eo pipefail

cd $(dirname ${BASH_SOURCE[0]})
CWD=$(pwd)

if sudo -v; then
    sudo dnf -qy install \
        clang-tools-extra
fi
