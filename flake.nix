{
  description = "Nix package for Vue language tools";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    formatter.${system} = pkgs.alejandra;
    packages.${system}.default = pkgs.vue-language-server;
    devShells.${system}.default = pkgs.mkShell {
      packages = [pkgs.vue-language-server pkgs.pnpm];
    };
  };
}
