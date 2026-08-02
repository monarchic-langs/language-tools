{
  description = "Nix package for Vue language tools";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};
    pname = "vue-language-tools-source";
    version = "0.0.0";
    pnpmDeps = pkgs.fetchPnpmDeps {
      inherit pname version;
      src = ./.;
      fetcherVersion = 4;
      hash = "sha256-CsxZemXNRHrtVmoMLOFNgcOVj2xq7GqXY68AHnMw4pw=";
    };
    sourceCheck = name: command:
      pkgs.stdenv.mkDerivation {
        inherit pname version pnpmDeps;
        name = "vue-language-tools-${name}";
        src = ./.;
        nativeBuildInputs = [
          pkgs.nodejs_24
          pkgs.pnpm
          pkgs.pnpmConfigHook
        ];
        env.CI = "true";
        buildPhase = ''
          runHook preBuild
          ${command}
          runHook postBuild
        '';
        installPhase = ''
          touch "$out"
        '';
      };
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

        source-tests = sourceCheck "source-tests" ''
          pnpm build
          pnpm vitest run --exclude extensions/vscode/tests/grammar.spec.ts
        '';
        source-lint = sourceCheck "source-lint" "pnpm lint";
      };
    };
    devShells = {
      ${system}.default = pkgs.mkShell {
        packages = [pkgs.vue-language-server pkgs.pnpm];
      };
    };
  };
}
