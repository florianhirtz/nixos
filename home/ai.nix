{ pkgs, ... }:
{
  programs.claude-code = {
    enable = true; # installs pkgs.claude-code
    settings = {
      theme = "light";
      includeCoAuthoredBy = true;
      permissions = {
        allow = [
          "Bash(git status)"
          "Bash(git diff:*)"
          "Bash(nix flake check)"
        ];
        deny = [
          "Read(./.env)"
          "Read(./secrets/**)"
        ];
      };
    };
    # global instructions, written to ~/.claude/CLAUDE.md
    memory.text = ''
      - I use NixOS; prefer `nix develop` / flake dev shells over global installs.
      - Keep commits small, with clear messages.
      - Prioritize code clarity and self explanatory variable names.
      - Development is for research, prioritize reproducibility.
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
