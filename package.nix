{ lib, jdk25, buildGradleApplication, gradleFromWrapper
, libGL, gtk3, glib, libX11, libXtst, libXxf86vm }:

let
  version = lib.fileContents ./VERSION;
  gradle = gradleFromWrapper {
    wrapperPropertiesPath = ./gradle/wrapper/gradle-wrapper.properties;
    defaultJava = jdk25;
  };
in
(buildGradleApplication {
  inherit gradle version;
  jdk = jdk25;
  pname = "plantapp";
  src = lib.cleanSource ./.;

  env.PLANTAPP_VERSION = version;

  repositories = [
    "https://plugins.gradle.org/m2/"
    "https://repo1.maven.org/maven2/"
    "https://jitpack.io"
  ];

  meta = {
    description = "Éditeur de diagrammes PlantUML";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}).overrideAttrs (old: {
  postFixup = (old.postFixup or "") + ''
    wrapProgram $out/bin/plantapp \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [ libGL gtk3 glib libX11 libXtst libXxf86vm ]}
  '';
})