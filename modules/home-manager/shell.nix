{ config, lib, pkgs, ... }:
{
  programs.nushell = {
    enable = true;
    package = null;
    settings.show_banner = false;
    extraConfig = lib.mkOrder 2000 ''
      source ${
        pkgs.runCommand "atuin-nushell-config.nu"
          { nativeBuildInputs = [ pkgs.writableTmpDirAsHomeHook ]; }
          ''
            ${lib.getExe config.programs.atuin.package} init nu ${lib.escapeShellArgs config.programs.atuin.flags} > "$out"
          ''
      }
    '';
  };

  programs.direnv = {
    enable = true;
    enableNushellIntegration = true;
    nix-direnv.enable = true;
  };

  programs.zoxide = {
    enable = true;
    enableNushellIntegration = true;
  };

  programs.atuin = {
    enable = true;
    enableNushellIntegration = false;
    forceOverwriteSettings = true;

    themes."gruber-darker" = {
      theme.name = "Gruber Darker";
      colors = {
        AlertInfo = "#42dc00";
        AlertWarn = "#ffdb00";
        AlertError = "#ff3851";
        Annotation = "#95a99f";
        Base = "#e4e4e4";
        Guidance = "#92a7cb";
        Important = "#ffdb00";
        Title = "#f5f5f5";
      };
    };

    settings = {
      # NixOS-managed package; disable update pings and cloud sync unless logged in
      update_check = false;
      auto_sync = false;
      dialect = "us";
      timezone = "local";

      # Keep default keybinds & Enter-to-run behavior
      enter_accept = true;

      # Fuzzy search; global on Ctrl-R, directory-scoped on Up arrow
      search_mode = "fuzzy";
      filter_mode = "global";
      filter_mode_shell_up_key_binding = "directory";
      workspaces = true;
      command_chaining = true;

      # Compact inline UI suited to Ghostty's 16pt / +30% cell height
      style = "compact";
      inline_height = 20;
      show_help = false;
      show_preview = true;
      max_preview_height = 4;

      # Keep history clean & safe
      secrets_filter = true;
      strip_trailing_whitespace = true;
      history_filter = [
        "^ls$"
        "^eza$"
        "^cd$"
        "^pwd$"
        "^clear$"
        "^exit$"
      ];

      theme.name = "gruber-darker";

      ui = {
        syntax_highlight = true;
      };

      search = {
        filters = [
          "global"
          "host"
          "session"
          "workspace"
          "directory"
        ];
        shells = "auto";
      };

      stats = {
        common_subcommands = [
          "aws"
          "cargo"
          "docker"
          "dune"
          "gh"
          "git"
          "jj"
          "just"
          "nix"
          "nixos-rebuild"
          "opam"
          "systemctl"
          "uv"
        ];
        common_prefix = [ "sudo" ];
        ignored_commands = [
          "cd"
          "clear"
          "exit"
          "eza"
          "ls"
          "z"
        ];
      };
    };
  };

  programs.starship = {
    enable = true;
    enableNushellIntegration = true;
    settings = {
      add_newline = false;
      command_timeout = 1000;
      format = "$directory$git_branch$nix_shell$character";
      right_format = "$battery$time";
      line_break.disabled = true;
      character = {
        success_symbol = "[➜](bold green)";
        error_symbol = "[➜](bold red)";
      };
      directory = {
        truncation_length = 3;
        truncate_to_repo = false;
      };
      battery = {
        disabled = false;
        format = "[$symbol$percentage]($style) ";
        display = [
          {
            threshold = 100;
            style = "dimmed white";
          }
        ];
      };
      git_branch.symbol = " ";
      nix_shell.symbol = " ";
      time = {
        disabled = false;
        format = "[$time]($style)";
        time_format = "%m/%d %R";
        style = "dimmed white";
      };
    };
  };

  programs.tmux = {
    enable = true;
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;
    terminal = "tmux-256color";
  };
}
