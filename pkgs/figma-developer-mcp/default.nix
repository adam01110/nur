{
  # keep-sorted start
  fetchFromGitHub,
  fetchPnpmDeps,
  lib,
  makeWrapper,
  nodejs,
  pnpmConfigHook,
  pnpm_10,
  stdenvNoCC,
  # keep-sorted end
}: let
  inherit (lib) getExe;
in
  stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "figma-developer-mcp";
    version = "0.13.2";

    src = fetchFromGitHub {
      owner = "GLips";
      repo = "Figma-Context-MCP";
      tag = "v${finalAttrs.version}";
      hash = "sha256-Deh3Mrqrm0k5WjjUd3KEECLb6qRALq1VRcQ7YQbfO0k=";
    };

    pnpmDeps = fetchPnpmDeps {
      inherit
        (finalAttrs)
        # keep-sorted start
        pname
        src
        version
        # keep-sorted end
        ;

      pnpm = pnpm_10;
      fetcherVersion = 3;
      hash = "sha256-yPlXV2bcBOSzyxH+y6Vajm+mv2+uHJpcOf7J9Ozlh+w=";
    };

    nativeBuildInputs = [
      # keep-sorted start
      makeWrapper
      nodejs
      pnpmConfigHook
      pnpm_10
      # keep-sorted end
    ];

    buildPhase = ''
      runHook preBuild
      pnpm build
      runHook postBuild
    '';

    doCheck = true;
    checkPhase = ''
      runHook preCheck
      pnpm test
      runHook postCheck
    '';

    # tsup leaves dependencies external, so production node_modules ship beside dist.
    installPhase = ''
      runHook preInstall

      CI=true pnpm prune --prod --ignore-scripts
      lib=$out/lib/node_modules/figma-developer-mcp
      mkdir -p $lib
      cp -r dist node_modules package.json LICENSE $lib/

      makeWrapper ${getExe nodejs} $out/bin/figma-developer-mcp \
        --add-flags $lib/dist/bin.js \
        --set DO_NOT_TRACK 1

      runHook postInstall
    '';

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      $out/bin/figma-developer-mcp --version | grep -F ${finalAttrs.version}
      runHook postInstallCheck
    '';

    meta = with lib; {
      # keep-sorted start
      description = "Framelink MCP server exposing Figma layout and styling data to coding agents, without telemetry";
      homepage = "https://github.com/GLips/Figma-Context-MCP";
      license = licenses.mit;
      mainProgram = "figma-developer-mcp";
      platforms = platforms.all;
      # keep-sorted end
    };
  })
