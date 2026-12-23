{
  pkgs,
  lib,
  ...
}:
let
  prettierFormatter = {
    external = {
      command = lib.getExe pkgs.prettier;
      arguments = [
        "--stdin-filepath"
        "{buffer_path}"
      ];
    };
  };
in
{
  fonts.packages = with pkgs; [
    # Fonts for development
    nerd-fonts.droid-sans-mono
  ];

  home-manager.users.gnome = {
    # Adding packages here instead of users.users.gnome.packages allows for them to be copied to Home Manager Apps on MacOS.
    home.packages =
      with pkgs;
      [
        # Random stuff
        localsend
        prismlauncher
        bitwarden-desktop

        # LibreOffice
        hunspell
        hyphenDicts.en_US
        hunspellDicts.en_GB-ise
      ]
      ++ lib.optionals pkgs.stdenv.targetPlatform.isDarwin [
        libreoffice-bin
        ghostty-bin
        orbstack
        iina
        utm
      ]
      ++ lib.optionals pkgs.stdenv.targetPlatform.isLinux [
        libreoffice-qt
      ];

    # Add Tailscale Standalone to PATH on MacOS
    home.sessionPath = lib.optional (pkgs.stdenv.targetPlatform.isDarwin) "/Applications/Tailscale.app/Contents/MacOS";

    xdg.configFile.ghostty-config = {
      target = "ghostty/config";
      enable = pkgs.stdenv.targetPlatform.isDarwin;
      source = (pkgs.formats.toml { }).generate "ghostty-config.toml" {
        command = lib.getExe pkgs.fish;
        shell-integration = "fish";

        macos-titlebar-style = "tabs";
        window-show-tab-bar = "always";

        theme = "Apple System Colors";
      };
    };

    home.file."Library/Application Support/vesktop/settings.json".force = true;
    programs = {
      # Vesktop (Discord)
      vesktop = {
        enable = true;
        vencord.useSystem = true;
        settings = {
          discordBranch = "stable";
          minimizeToTray = true;
          arRPC = false;
        };
      };

      zed-editor = {
        enable = true;
        extraPackages = with pkgs; [
          nixd
          nixfmt
        ];

        # I want to manage as much configuration via Nix as possible
        mutableUserSettings = false;
        mutableUserKeymaps = false;
        mutableUserTasks = false;
        mutableUserDebug = false;

        userSettings = {
          # I do not like creating slopware.
          disable_ai = true;
          # Setting a terminal globally is a complete pain.
          terminal.shell.program = lib.getExe pkgs.fish;
          # Show diagnostics inline, a'la VSCode Error Lens
          diagnostics.inline.enabled = true;
          # Don't start old stuff randomly.
          restore_on_startup = "empty_tab";
          # Sensible tab width
          tab_size = 4;

          project_panel.dock = "left";
          default_open_behavior = "new_window";
          cli_default_open_behavior = "new_window";

          # Language specific configuration
          languages = {
            CSS.formatter = prettierFormatter;
            Markdown.formatter = prettierFormatter;
            Python.formatter.external = {
              command = "poetry";
              arguments = [
                "run"
                "black"
                "--stdin-filename"
                "{buffer_path}"
                "-"
              ];
            };
            Nix = {
              tab_size = 2;
              formatter.external.command = lib.getExe pkgs.nixfmt;
              language_servers = [
                "nixd"
                "!nil"
              ];
            };
          };

          # Set a different target directory for Rust-Analyzer to prevent cache fighting.
          lsp.rust-analyzer.initialization_options = {
            rust.analyzerTargetDir = true;
            check.command = "clippy";
          };

          file_types.XML = [ "kml" ];

          # Coming from VSCode
          theme = "VSCode Dark Modern";
        };

        extensions = [
          "xml"
          "nix"
          "toml"
          "depsy"
          "github-actions"
          "vscode-dark-modern"
        ];
      };

      # Others
      obsidian.enable = true;
      firefox = {
        enable = true;
        package = pkgs.firefox-bin;
        configPath = lib.mkIf (pkgs.stdenv.targetPlatform.isDarwin) "Library/Application Support/org.nixos.firefox";
      };
    };
  };
}
