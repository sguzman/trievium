{
  description = "Standalone Nix package and development shell for trievium";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }: let
    systems = ["x86_64-linux" "aarch64-linux"];
    forSystems = nixpkgs.lib.genAttrs systems;
    pkgsFor = system: import nixpkgs { inherit system; };
  in {
    packages = forSystems (system: let
      pkgs = pkgsFor system;
      package = pkgs.callPackage ./package.nix {};
    in { default = package; trievium = package; });

    apps = forSystems (system: {
      default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/trievium";
      };
    });

    checks = forSystems (system: {
      package = self.packages.${system}.default;
    });

    devShells = forSystems (system: let
      pkgs = pkgsFor system;
    in {
      default = pkgs.mkShell {
        inputsFrom = [self.packages.${system}.default];
        packages = with pkgs; [cargo rustc rustfmt clippy rust-analyzer pkg-config];
      };
    });

    formatter = forSystems (system: (pkgsFor system).alejandra);
  };
}
