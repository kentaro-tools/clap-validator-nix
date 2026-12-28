{
  description = "Nix flake for clap-validator";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      # Release filenames include the build number and commit as well as the tag.
      sources = {
        aarch64-darwin = {
          asset = "clap-validator-0.4.1-127-g152b982-macos-15-aarch64.zip";
          sha256 = "719a0248ea431718bb7c92c8a0b9a78afa0bb23d692cf452e80973fe8b89282d";
        };
        x86_64-linux = {
          asset = "clap-validator-0.4.1-127-g152b982-ubuntu-22.04.zip";
          sha256 = "49edadcfb407ea0dd946ce418300e853fbd2660fa4b0d00e4f19ff8eef24ad90";
        };
      };
    in
    {
      packages = lib.genAttrs (builtins.attrNames sources) (
        system:
        let
          clap-validator = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { inherit sources; };
        in
        {
          inherit clap-validator;
          default = clap-validator;
        }
      );

      checks = lib.mapAttrs (_: packages: { inherit (packages) clap-validator; }) self.packages;
    };
}
