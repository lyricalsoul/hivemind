set -euo pipefail
cd ~/hivemind

# if hostname is still nixos or nix, stop and ask the user to change it
if [[ "$(hostname)" == "nixos" || "$(hostname)" == "nix" ]]; then
  echo "I don't know who you are. Change your hostname?"
  exit 1
fi

sudo nixos-rebuild switch --flake ".#$(hostname)" "$@"
