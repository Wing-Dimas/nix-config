rebuild:
	sudo nixos-rebuild switch --flake .#nix-server

check:
	nix flake check

update:
	nix flake update
