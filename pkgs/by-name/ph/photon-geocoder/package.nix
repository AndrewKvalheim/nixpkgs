{
  lib,
  stdenv,
  fetchFromGitHub,
  gradle_9,
  makeWrapper,
  jre,
  javaOpts ? "-Xms16g -Xmx16g",
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "photon-geocoder";
  version = "1.3.0";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "komoot";
    repo = "photon";
    tag = finalAttrs.version;
    hash = "sha256-YdslNzQ5e81rZeHNDG5U5mE2xBXlch4bh2COtBMREc0=";
  };

  # gitHashProvider relies on git history being available in src
  postPatch = ''
    substituteInPlace "build.gradle" \
      --replace-fail "'Git-Commit': gitHashProvider" ""
  '';

  nativeBuildInputs = [
    gradle_9
    makeWrapper
  ];

  mitmCache = gradle_9.fetchDeps {
    inherit (finalAttrs) pname;
    data = ./deps.json;
  };

  __darwinAllowLocalNetworking = true;

  gradleFlags = [
    "-Dfile.encoding=utf-8"
  ];

  gradleBuildTask = "build";

  doCheck = true;

  installPhase =
    let
      jarName = "photon-${finalAttrs.src.tag}.jar";
    in
    ''
      mkdir -p $out/{bin,share/photon}
      cp target/${jarName} $out/share/photon

      makeWrapper ${lib.getExe jre} $out/bin/photon \
        --set-default JAVA_OPTS ${lib.escapeShellArg javaOpts} \
        --add-flags "\$JAVA_OPTS -jar $out/share/photon/${jarName}"
    '';

  meta = {
    homepage = "https://github.com/komoot/photon";
    changelog = "https://github.com/komoot/photon/releases/tag/${finalAttrs.src.tag}";
    description = "Open source geocoder for openstreetmap data";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ gigahawk ];
    mainProgram = "photon";
    sourceProvenance = with lib.sourceTypes; [
      fromSource
      binaryBytecode
    ];
  };
})
