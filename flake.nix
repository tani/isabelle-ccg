{
  description = "Isabelle/HOL for the Categorial session";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";

  outputs = { nixpkgs, ... }:
    let
      # Platforms supported by the Isabelle package in this revision of Nixpkgs.
      forSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];
    in {
      packages = forSystems (system: rec {
        isabelle = nixpkgs.legacyPackages.${system}.isabelle;
        default = isabelle;
      });

      devShells = forSystems (system:
        let pkgs = nixpkgs.legacyPackages.${system};
        in {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [ isabelle scala-cli pandoc python3 nodejs ];
            COURSIER_REPOSITORIES = "https://repo.maven.apache.org/maven2|https://maven-central.storage-download.googleapis.com/maven2";
          };
        });
    };
}
