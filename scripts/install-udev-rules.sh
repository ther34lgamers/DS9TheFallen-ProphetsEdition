#!/usr/bin/env bash
# Install tools/udev/70-nab-gamepads.rules (needs root) so SDL can use HIDAPI (rumble etc.) on pads like the 8BitDo.
#   sudo scripts/install-udev-rules.sh      then unplug/replug or reconnect the pad
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[[ $EUID -eq 0 ]] || { echo "run as root: sudo $0" >&2; exit 1; }
install -m 644 "$repo/tools/udev/70-nab-gamepads.rules" /etc/udev/rules.d/70-nab-gamepads.rules
udevadm control --reload-rules
udevadm trigger --subsystem-match=hidraw --action=change
echo "installed /etc/udev/rules.d/70-nab-gamepads.rules; reconnect the pad, then check:  build/native/rumbletest"
