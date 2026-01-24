#!/usr/bin/env bash
# Script to remove Windows Boot Manager and set NixOS as default

echo "Removing Windows Boot Manager..."
sudo nix-shell -p efibootmgr --run "efibootmgr --delete-bootnum --bootnum 0000"

echo "Setting NixOS as default boot..."
sudo nix-shell -p efibootmgr --run "efibootmgr --bootorder 0001,9999"

echo "Current boot entries:"
sudo nix-shell -p efibootmgr --run "efibootmgr -v"

echo "Done! Windows Boot Manager removed and NixOS set as default."