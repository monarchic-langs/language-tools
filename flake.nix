{
  description = "Nix package for Vue language tools";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    formatter = {
      ${system} = pkgs.alejandra;
    };
    packages = {
      ${system}.default = pkgs.vue-language-server;
    };
    checks = {
      ${system} = {
        default = pkgs.vue-language-server;

        flake-format =
          pkgs.runCommand "vue-language-tools-flake-format-check"
          {nativeBuildInputs = [pkgs.alejandra];}
          ''
            alejandra --check ${./flake.nix}
            touch $out
          '';

        package-metadata =
          pkgs.runCommand "vue-language-tools-package-metadata-check"
          {}
          ''
            test "${pkgs.lib.getName pkgs.vue-language-server}" = "vue-language-server"
            touch $out
          '';

        cli-smoke =
          pkgs.runCommand "vue-language-tools-cli-smoke-check"
          {nativeBuildInputs = [pkgs.vue-language-server];}
          ''
            vue-language-server --version
            test -x "$(command -v vue-language-server)"
            touch $out
          '';
      };
    };
    devShells = {
      ${system}.default = pkgs.mkShell {
        packages = [pkgs.vue-language-server pkgs.pnpm];
      };
    };
  };
}
