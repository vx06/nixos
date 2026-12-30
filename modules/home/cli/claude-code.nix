{
  lib,
  pkgs,
  inputs,
  ...
}:
{
  programs = {
    mcp = {
      enable = true;
      servers.nushell = {
        enabled = true;
        command = lib.getExe pkgs.nushell;
        args = [ "--mcp" ];
      };
    };

    claude-code = {
      enable = true;
      enableMcpIntegration = true;

      mutableSettings = true; # for switching effort level

      # Plugin hooks/skills shell out to node.
      package = pkgs.claude-code.overrideAttrs (old: {
        postInstall = (old.postInstall or "") + ''
          wrapProgram $out/bin/claude --prefix PATH : ${
            lib.makeBinPath (
              with pkgs;
              [
                nodejs
                bubblewrap
                socat
              ]
            )
          }
        '';
      });

      lspServers.nushell = {
        args = [ "--lsp" ];
        command = lib.getExe pkgs.nushell;
        extensionToLanguage.".nu" = "nushell";
      };

      settings = {
        model = "claude-opus-5-6";
        theme = "dark-ansi";
        outputStyle = "Concise";

        sandbox = {
          enabled = true;
          failIfUnabailable = true;
          allowUnsandboxedCommands = false;
          autoAllowBashIfSandboxed = true;
          credentials.preset = "standard";
        };

        enabledPlugins = {
          "claude-code-setup@official" = true;
          "code-simplifier@official" = true;
          "claude-security@official" = true;
          "andrej-karpathy-skills@karpathy-skills" = true;
          "ponytail@ponytail" = true;
          "avoid-ai-writing@avoid-ai-writing" = true;
          "fact-check@avoid-ai-writing" = true;
          "caveman@caveman" = true;
          "superpowers@superpowers" = true;
          "ecc@ecc" = true;
        };

        permissions = {
          disableBypassPermissionsMode = "disable";
          blockWritesOutsideWorkingDirectories = true;
          ask = [
            "mcp__plugin_hm_nushell__evaluate"
          ];
          deny = [
            "Read(~/.ssh/**)"
            "Read(~/.gnupg/**)"
            "Read(~/.config/sops/**)"
            "Read(//run/secrets/**)"
            # Planted .git hooks/config would run unsandboxed on the next git call; Claude can't commit.
            # Blocks the file tools and, via sandbox denyWrite, Bash; other repos' .git is outside the writable cwd.
            "Edit(.git/**)"
          ];
        };

        env = {
          CLAUDE_CODE_SUBPROCESS_ENV_SCRUB = "1";
          CLAUDE_CODE_ENABLE_AWAY_SUMMARY = lib.boolToString true;
          CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = lib.boolToString true;
          DISABLE_FEEDBACK_COMMAND = lib.boolToString true;
          DISABLE_NON_ESSENTIAL_MODEL_CALLS = lib.boolToString true;
          CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = lib.boolToString true;
        };

        attribution = {
          commit = "";
          pr = "";
          sessionUrl = false;
        };
      };

      rules = { };
      agents = { };
      plugins = { inherit (inputs) cc-safety-net; };
      marketplaces = {
        # "claude-plugins-official" is reserved for the built-in remote one.
        official = inputs.claude-plugins-official;
        karpathy-skills = inputs.andrej-karpathy-skills;
        inherit (inputs)
          avoid-ai-writing
          caveman
          ponytail
          superpowers
          ecc
          ;
      };
    };
    # noctalia claude code widget
    jq.enable = true;
  };
}
