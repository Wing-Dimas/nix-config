#!/usr/bin/env bash
set -euo pipefail

# shortcut: only user@host syntax; use an SSH alias for custom ports or IPv6.
target=${1:-}
if [[ ! $target =~ ^([a-zA-Z0-9_][a-zA-Z0-9_.-]*@)?[a-zA-Z0-9][a-zA-Z0-9_.-]*$ ]]; then
  echo 'Usage: just deploy [user@]host' >&2
  exit 2
fi

ssh "$target" true
workdir=$(mktemp -d)
trap 'rm -rf -- "$workdir"' EXIT
system_path=$(nix --extra-experimental-features 'nix-command flakes' build \
  --no-update-lock-file --out-link "$workdir/system" --print-out-paths \
  '.#nixosConfigurations.nix-server.config.system.build.toplevel')
if [[ ! $system_path =~ ^/nix/store/[a-z0-9]{32}-[a-zA-Z0-9+._=-]+$ ]]; then
  echo 'Invalid NixOS system store path' >&2
  exit 1
fi

# Trust this local build for this transfer only; keep the daemon settings unchanged.
nix --extra-experimental-features nix-command copy --substitute-on-destination \
  --no-check-sigs --to "ssh-ng://$target" "$system_path"

ssh -t "$target" "sudo nix-env --profile /nix/var/nix/profiles/system --set '$system_path' && sudo '$system_path/bin/switch-to-configuration' switch"
