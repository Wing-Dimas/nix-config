rebuild:
	sudo nixos-rebuild switch --flake .#nix-server

[positional-arguments]
deploy target:
	bash scripts/deploy.sh "$1"

check:
	nix flake check

update:
	nix flake update
