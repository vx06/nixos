{ ... }:
let
  gitsigns = key: cmd: desc: {
    mode = "n";
    inherit key;
    action = "<cmd>Gitsigns ${cmd}<cr>";
    options.desc = desc;
  };
  # ]c/[c keep their built-in meaning inside :diffthis / vimdiff
  navHunk = key: direction: {
    mode = "n";
    inherit key;
    action.__raw = ''
      function()
        if vim.wo.diff then
          vim.cmd.normal({ "${key}", bang = true })
        else
          require("gitsigns").nav_hunk("${direction}")
        end
      end
    '';
    options.desc = "${direction} git hunk";
  };
in
{
  programs.nixvim = {
    # Changed-line signs in the sign column, hunk staging, blame
    plugins.gitsigns.enable = true;

    keymaps = [
      (navHunk "]c" "next")
      (navHunk "[c" "prev")
      (gitsigns "<leader>hs" "stage_hunk" "Stage hunk")
      (gitsigns "<leader>hr" "reset_hunk" "Reset hunk")
      (gitsigns "<leader>hS" "stage_buffer" "Stage buffer")
      (gitsigns "<leader>hR" "reset_buffer" "Reset buffer")
      (gitsigns "<leader>hp" "preview_hunk" "Preview hunk")
      (gitsigns "<leader>hb" "blame_line" "Blame line")
      (gitsigns "<leader>hd" "diffthis" "Diff against index")
      (gitsigns "<leader>tb" "toggle_current_line_blame" "Toggle inline blame")
      # `ih` text object = the hunk under the cursor, e.g. dih, vih
      {
        mode = [
          "o"
          "x"
        ];
        key = "ih";
        action = ":<C-U>Gitsigns select_hunk<cr>";
        options.desc = "Select hunk";
      }
      # gitui (already installed via ../git.nix) in a floating terminal
      {
        mode = "n";
        key = "<leader>gg";
        action.__raw = "function() Snacks.terminal('gitui') end";
        options.desc = "gitui";
      }
    ];
  };
}
