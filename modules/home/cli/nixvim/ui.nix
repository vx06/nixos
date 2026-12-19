{ ... }:
{
  programs.nixvim = {
    plugins = {
      # Floating command line (:), messages and LSP hover docs.
      # Search (/ and ?) stays at the bottom; notifications go to snacks.notifier.
      noice = {
        enable = true;
        settings = {
          presets = {
            bottom_search = true;
            long_message_to_split = true; # long messages open in a split instead of a popup
            lsp_doc_border = true;
          };
          lsp.signature.enabled = false; # blink-cmp already shows signature help
        };
      };

      # Open buffers as tabs along the top; keymaps below
      bufferline = {
        enable = true;
        settings = {
          highlights.__raw = "require('catppuccin.special.bufferline').get_theme()";
          options = {
            diagnostics = "nvim_lsp"; # error/warning counts on each tab
            # closing a tab keeps the window layout (default :bdelete also closes the split)
            close_command.__raw = "function(n) Snacks.bufdelete(n) end";
            right_mouse_command.__raw = "function(n) Snacks.bufdelete(n) end";
            offsets = [
              {
                filetype = "NvimTree";
                text = "File Explorer";
                highlight = "Directory";
                separator = true;
              }
            ];
          };
        };
      };
    };

    keymaps = [
      # Built in since neovim 0.11: [b / ]b previous/next buffer (by buffer number)
      {
        mode = "n";
        key = "<S-h>";
        action = "<cmd>BufferLineCyclePrev<cr>";
        options.desc = "Previous buffer tab";
      }
      {
        mode = "n";
        key = "<S-l>";
        action = "<cmd>BufferLineCycleNext<cr>";
        options.desc = "Next buffer tab";
      }
      {
        mode = "n";
        key = "[B";
        action = "<cmd>BufferLineMovePrev<cr>";
        options.desc = "Move buffer tab left";
      }
      {
        mode = "n";
        key = "]B";
        action = "<cmd>BufferLineMoveNext<cr>";
        options.desc = "Move buffer tab right";
      }
      {
        mode = "n";
        key = "<leader>bd";
        action.__raw = "function() Snacks.bufdelete() end";
        options.desc = "Delete buffer";
      }
      {
        mode = "n";
        key = "<leader>bo";
        action.__raw = "function() Snacks.bufdelete.other() end";
        options.desc = "Delete other buffers";
      }
      {
        mode = "n";
        key = "<leader>bp";
        action = "<cmd>BufferLineTogglePin<cr>";
        options.desc = "Pin buffer tab";
      }
      # Shows a letter on each tab; press it to jump there
      {
        mode = "n";
        key = "<leader>bj";
        action = "<cmd>BufferLinePick<cr>";
        options.desc = "Pick buffer tab";
      }
    ];
  };
}
