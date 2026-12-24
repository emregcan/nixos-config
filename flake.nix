{
  description = "Personal NixOS configurations";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
  };

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations = {
        aegis = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/aegis/configuration.nix
          ];
        };

        lotus = nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./hosts/lotus/configuration.nix
          ];
        };
      };
    };
}
