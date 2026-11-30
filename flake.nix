{
  description = "PlantApp - éditeur PlantUML en JavaFX";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/26.05";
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

    devShells.${system}.default = pkgs.mkShell {
      packages = [
        pkgs.jdk25
        (pkgs.gradleFromWrapper {
          wrapperPropertiesPath = ./gradle/wrapper/gradle-wrapper.properties;
          defaultJava = pkgs.jdk25;
        })
      ];

      LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (with pkgs; [
        libGL gtk3 glib pango cairo gdk-pixbuf atk fontconfig freetype
        libx11 libxext libxi libxrender libxtst libxxf86vm
      ]);
    };
  };
}