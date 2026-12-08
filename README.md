# dots

Personal NixOS configuration for `moonstone` (`x86_64-linux`).

```sh
nix fmt
nix flake check
nixos-rebuild dry-build --flake ".#moonstone""
sudo nixos-rebuild switch --flake ".#moonstone"
```

`hosts/moonstone/hardware-configuration.nix` is generated; manual hardware tweaks go in `hosts/moonstone/hardware.nix`.
