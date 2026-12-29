{
  description = "Personal Nix packages and overlay";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      imports = [ inputs.flake-parts.flakeModules.partitions ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = { inputs, ... }: {
          imports = [
            inputs.git-hooks.flakeModule
            inputs.treefmt-nix.flakeModule
          ];
          perSystem = import ./development.nix;
        };
      };

      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        let
          tools = import ./packages.nix pkgs;
          apps = import ./apps.nix {
            inherit pkgs;
            packages = tools;
          };
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfreePredicate =
              pkg:
              builtins.elem (inputs.nixpkgs.lib.getName pkg) [
                "databricks-cli"
                "terraform"
              ];
          };

          packages = tools // {
            default = tools.waza;
            inherit (pkgs) gh-actions-lock;
          };

          apps = builtins.mapAttrs (_: pkg: {
            type = "app";
            program = "${pkg}/bin/${pkg.meta.mainProgram}";
            meta.description = pkg.meta.description;
          }) (tools // apps // { default = tools.waza; });
        };

      flake.overlays.default = final: _prev: import ./packages.nix final;
    };
}
