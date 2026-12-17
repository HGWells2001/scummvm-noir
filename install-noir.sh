#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

if [[ $# != 1 ]]; then
    echo "Usage: bash install-noir.sh PATH_TO_SCUMMVM" >&2
    exit 2
fi

package=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
checkout=$(cd -- "$1" && pwd)
base=7c2a0aaef6c540dcdde624d207cfde4f47cce15a

if [[ $(git -C "$checkout" rev-parse HEAD) != "$base" || ! -f "$checkout/configure" || ! -d "$checkout/engines" ]]; then
    echo "Use a ScummVM checkout at $base." >&2
    exit 1
fi

if [[ -e "$checkout/engines/noir" ]]; then
    echo "The checkout already contains engines/noir." >&2
    exit 1
fi

git -C "$checkout" apply --check "$package/integration/scummvm-common.patch"
cp -R -- "$package/engines/noir" "$checkout/engines/noir"
git -C "$checkout" apply "$package/integration/scummvm-common.patch"
echo "Installed engines/noir. Enable it with --enable-engine=noir."
