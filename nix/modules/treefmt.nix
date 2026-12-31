{inputs, ...}: {
  imports = [inputs.treefmt-nix.flakeModule];

  perSystem = _: {
    treefmt.projectRootFile = "flake.nix";
    treefmt.settings.global.excludes = [".tack/*"];

    treefmt.programs = {
      # keep-sorted start
      alejandra.enable = true;
      deadnix.enable = true;
      nixf-diagnose.enable = true;
      statix.enable = true;
      # keep-sorted end

      ruff-check = {
        enable = true;
        extendSelect = ["I"];
      };
      ruff-format.enable = true;

      # keep-sorted start block=yes
      rumdl-format.enable = true;
      shellcheck = {
        enable = true;
        severity = "style";
      };
      shfmt.enable = true;
      tombi.enable = true;
      # keep-sorted end

      # keep-sorted start block=yes
      yamlfmt = {
        enable = true;
        settings.formatter.include_document_start = true;
      };
      yamllint.enable = true;
      # keep-sorted end

      keep-sorted.enable = true;
    };
  };
}
