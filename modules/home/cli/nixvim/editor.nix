{ lib, ... }:
{
  programs.nixvim = {
    plugins = {
      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
        folding.enable = true; # za toggle fold, zR open all, zM close all
        languageRegister.bash = "env"; # .env files: highlight with the bash parser
      };

      # Commenting is built into neovim (0.10+):
      #   gcc       toggle comment on the current line
      #   gc{motion} toggle comment over a motion, e.g. gcap = paragraph
      #   gc        (visual) toggle comment on the selection
      # ts-comments picks the right comment style inside embedded languages.
      ts-comments.enable = true;

      # Highlights TODO/FIXME/HACK/NOTE/... in comments; keymaps below
      todo-comments.enable = true;

      # Surround text objects:
      #   ys{motion}{char}  add, e.g. ysiw" wraps the word in quotes
      #   ds{char}          delete, e.g. ds( removes surrounding parens
      #   cs{old}{new}      change, e.g. cs"' swaps " for '
      #   S{char}           (visual) surround the selection
      nvim-surround.enable = true;

      mini = {
        enable = true;
        mockDevIcons = true;
        modules = {
          icons = { };
          pairs = { }; # auto-close brackets and quotes
          # Extra text objects: a/i + ( [ { " ' ` f (function call) a (argument) t (tag)
          # e.g. daa deletes an argument, ci( works from anywhere on the line
          ai = { };
        };
      };

      # Completion. "default" preset:
      #   <C-Space> open menu / docs   <C-y> accept     <C-e> close
      #   <C-n>/<C-p> next/previous    <C-b>/<C-f> scroll docs
      #   <Tab>/<S-Tab> jump between snippet placeholders
      #   <C-k> toggle signature help
      blink-cmp = {
        enable = true;
        settings = {
          signature.enabled = true;
          completion.documentation.auto_show = true;
        };
      };

      # Shows the available next keys after a short pause, e.g. after <leader>
      which-key = {
        enable = true;
        settings.spec =
          lib.mapAttrsToList
            (key: group: {
              __unkeyed-1 = "<leader>${key}";
              inherit group;
            })
            {
              b = "Buffers";
              c = "Code";
              f = "Find";
              g = "Git";
              h = "Git hunks";
              m = "Markup preview";
              t = "Toggle";
            };
      };

      # Habit coach: pressing h/j/k/l/+/gj/gk/<CR> more than 3 times within 1s shows a
      # hint, and so do clumsy patterns, e.g. `$a` suggests `A`, `d$` suggests `D`.
      # Hint mode never blocks a key. :Hardtime report lists your most frequent hints.
      hardtime = {
        enable = true;
        settings = {
          restriction_mode = "hint";
          disable_mouse = false;
          # Arrow keys are blocked by default; false allows them. Raw Lua because
          # nixvim drops empty lists, the documented way to allow a key.
          disabled_keys.__raw = ''
            { ["<Up>"] = false, ["<Down>"] = false, ["<Left>"] = false, ["<Right>"] = false }
          '';
        };
      };

      lualine.enable = true;

      # Shows #rrggbb, rgb(), hsl() and named colors in their own color
      highlight-colors.enable = true;

      snacks = {
        enable = true;
        settings = {
          bigfile.enabled = true; # disables heavy features on huge files
          notifier.enabled = true;
          indent.enabled = true; # indent guides
          image.enabled = true; # images in markdown/typst and image files, via kitty graphics
          dashboard = {
            enabled = true;
            preset.keys = [
              {
                icon = " ";
                key = "f";
                desc = "Find file";
                action = ":Telescope find_files";
              }
              {
                icon = " ";
                key = "g";
                desc = "Find text";
                action = ":Telescope live_grep";
              }
              {
                icon = " ";
                key = "r";
                desc = "Recent files";
                action = ":Telescope oldfiles";
              }
              {
                icon = "󰇥 ";
                key = "y";
                desc = "Yazi";
                action = ":Yazi cwd";
              }
              {
                icon = " ";
                key = "n";
                desc = "New file";
                action = ":ene | startinsert";
              }
              {
                icon = " ";
                key = "q";
                desc = "Quit";
                action = ":qa";
              }
            ];
            # The default layout has a lazy.nvim startup section, which needs lazy.nvim
            sections = [
              { section = "header"; }
              {
                section = "keys";
                gap = 1;
                padding = 1;
              }
              {
                icon = " ";
                title = "Recent files";
                section = "recent_files";
                indent = 2;
                padding = 1;
              }
            ];
          };
        };
      };
    };

    dependencies.imagemagick.enable = true; # snacks.image converts non-PNG images

    keymaps = [
      {
        mode = "n";
        key = "]t";
        action.__raw = "function() require('todo-comments').jump_next() end";
        options.desc = "Next TODO comment";
      }
      {
        mode = "n";
        key = "[t";
        action.__raw = "function() require('todo-comments').jump_prev() end";
        options.desc = "Previous TODO comment";
      }
    ];
  };
}
