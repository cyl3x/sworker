{
  description = "Workspace utility and manager for sway";

  inputs.nixpkgs.url = "nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-linux" "x86_64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      overlays.default = final: prev: { sworker = final.callPackage ./package.nix { }; };

      packages = forAllSystems (pkgs: {
        sworker = pkgs.callPackage ./package.nix { };
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.sworker;
        static = pkgs.pkgsStatic.callPackage ./package.nix { };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ self.packages.${pkgs.stdenv.hostPlatform.system}.sworker ];
          packages = with pkgs; [ clippy rustfmt rust-analyzer ];
          RUST_BACKTRACE = "full";
        };
      });
    };
}
