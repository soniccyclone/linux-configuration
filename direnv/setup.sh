#! /bin/bash

set -euo pipefail

cd $(dirname ${BASH_SOURCE[0]})

echo "Installing nodejs."
if sudo -v; then
	sudo dnf -qy install \
		direnv
fi

