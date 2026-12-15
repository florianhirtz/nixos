# Research project template

Created with `nix flake init -t ~/nixos#research`.

1. `git init && git add -A` (flakes only see files tracked by git)
2. `direnv allow` once. From now on, `cd` into this folder loads Python, uv, R and Snakemake.
3. Python packages: `uv init` (first time), then `uv add pandas numpy ...`.
   They go into `.venv/` and are pinned in `uv.lock`.
4. R packages: add them to the `rPackages` list in `flake.nix`.
5. `snakemake --cores 8` as usual.

GPU in Docker: `docker run --rm --device nvidia.com/gpu=all nvidia/cuda:12.6.0-base-ubuntu24.04 nvidia-smi`
