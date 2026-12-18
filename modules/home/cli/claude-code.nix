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
          wrapProgram $out/bin/claude --prefix PATH : ${lib.makeBinPath [ pkgs.nodejs ]}
        '';
      });

      lspServers.nushell = {
        args = [ "--lsp" ];
        command = lib.getExe pkgs.nushell;
        extensionToLanguage.".nu" = "nushell";
      };

      settings = {
        model = "claude-opus-5-5";
        theme = "dark-ansi";
        outputStyle = "Concise";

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
          ;
      };
    };
    # noctalia claude code widget
    jq.enable = true;
  };
}
