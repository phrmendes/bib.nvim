{ pkgs, ... }:

let
  grammars = pkgs.tree-sitter.withPlugins (
    p: with p; [
      tree-sitter-bibtex
      tree-sitter-latex
      tree-sitter-markdown
      tree-sitter-markdown-inline
      tree-sitter-yaml
    ]
  );
in
{
  env = {
    MINI_NVIM = "${pkgs.vimPlugins.mini-nvim}";
    NVIM_RUNTIME = "${pkgs.neovim-unwrapped}/share/nvim/runtime";
    LLS_CHECK_LEVEL = "Hint";
    LLS_LOG_PATH = "~/.cache/bib.nvim/luals/log";
    LLS_META_PATH = "~/.cache/bib.nvim/luals/meta";
    LD_LIBRARY_PATH = "${pkgs.sqlite.out}/lib";
    LIBSQLITE = "${pkgs.sqlite.out}/lib/libsqlite3.so";
    BIB_GRAMMARS = grammars;
    SQLITE_LUA = "${pkgs.vimPlugins.sqlite-lua}";
  };

  languages.lua = {
    enable = true;
    package = pkgs.luajit;
    lsp.package = pkgs.lua-language-server;
  };

  packages = with pkgs; [
    neovim
    nushell
    sqlite
    pandoc
  ];

  enterTest = "nu scripts/test.nu";

  git-hooks.hooks = {
    stylua.enable = true;
    selene.enable = true;
    luals = {
      enable = true;
      name = "luals";
      entry = "${pkgs.lua-language-server}/bin/lua-language-server --check=.";
      language = "system";
      always_run = true;
      pass_filenames = false;
    };
    nufmt.enable = true;
    nu-lint.enable = true;
    commitizen = {
      enable = true;
      name = "commitizen";
      package = pkgs.uv;
      extraPackages = [ pkgs.python3 ];
      entry = "${pkgs.uv}/bin/uvx --from commitizen==4.19.4 cz check --commit-msg-file";
      language = "system";
      stages = [ "commit-msg" ];
    };
    docs = {
      enable = true;
      name = "docs";
      entry = "${pkgs.neovim}/bin/nvim --headless --noplugin -u ./scripts/init.lua -c 'lua MiniDoc.generate({ \"lua/bib/init.lua\" }, \"doc/bib.txt\")' -c 'qa!'";
      files = "^lua/";
      pass_filenames = false;
      language = "system";
    };
  };
}
