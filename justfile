default:
  @just --list --unsorted

# Sync the remote changes into the deployment clone at /etc/nixos, not this repository
sync:
  @sudo git -C /etc/nixos pull
  @echo "Synced /etc/nixos with origin"

# Build but not activate
build:
  @nh os boot
  @echo "Reboot to apply new configuration!"

# Sync and build
deploy: sync build

# Clean all Old generations and gc
clean:
  @sudo nix-collect-garbage --delete-old
  @nix-collect-garbage --delete-old
