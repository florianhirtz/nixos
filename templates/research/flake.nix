{
  description = "Research project dev shell: Python (uv), R, Snakemake";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true; # needed if you add CUDA packages
      };

      python = pkgs.python312;

      # R with the packages this project needs (add more from `rPackages`)
      R = pkgs.rWrapper.override {
        packages = with pkgs.rPackages; [
          tidyverse
          data_table
          languageserver # for neovim's R LSP
        ];
      };
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          python
          pkgs.uv # Python packages are managed by uv (pyproject.toml + uv.lock)
          R
          pkgs.snakemake
        ];

        env = {
          # Let uv use the Nix Python instead of downloading its own
          UV_PYTHON = "${python}/bin/python";
          UV_PYTHON_DOWNLOADS = "never";
        };

        shellHook = ''
          # Create/activate the project virtualenv managed by uv
          if [ -f pyproject.toml ]; then
            uv sync --quiet
            source .venv/bin/activate
          fi
        '';
      };
    };
}
