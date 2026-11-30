{
  description = "PlantApp - éditeur PlantUML en JavaFX";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    build-gradle-application = {
      url = "github:raphiz/buildGradleApplication";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, build-gradle-application }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [
          build-gradle-application.overlays.default
          self.overlays.default
        ];
      };
    in {
      overlays.default = final: prev: {
        plantapp = final.callPackage ./package.nix { };
      };

      packages.${system} = {
        plantapp = pkgs.plantapp;
        default = pkgs.plantapp;
      };

      apps.${system}.default = {
        type = "app";
        program = "${pkgs.plantapp}/bin/plantapp";
      };

      # Même Gradle/JDK que le build, pour générer verification-metadata.xml
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.jdk25
          (pkgs.gradleFromWrapper {
            wrapperPropertiesPath = ./gradle/wrapper/gradle-wrapper.properties;
            defaultJava = pkgs.jdk25;
          })
        ];
      };
    };
}