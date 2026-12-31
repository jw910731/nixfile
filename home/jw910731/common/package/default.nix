{
  pkgs,
  inputs,
  config,
  ...
}:
let
  llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
in
{
  imports = [
    ./claude
    ./emacs.nix
    ./ghostty.nix
    ./git.nix
    ./gpg.nix
    ./halloy.nix
    ./herdr.nix
    ./opencode
    ./tmux.nix
    ./zed
    ./zsh
  ];

  home.packages = with pkgs; [
    fira-code
    nerd-fonts.hack
    _1password-cli
    just
    fzf
    lsd
    bat
    python3
    zip
    unzip
    dig
    jq
    krew
    zsh-completions
    zsh-fast-syntax-highlighting
    zsh-forgit
    curl
    htop
    tcping-go
    yq-go
    devenv
    nil
    nixd
    nixfmt
    nix-output-monitor
    nodejs_24
    fd
    llm-agents.omo-ai
    gh
    docker-client
  ];

  programs.go = {
    enable = true;
    env.GOPATH = "${config.home.homeDirectory}/dev/go";
  };

  programs.direnv = {
    enable = true;
  };

  programs.nh = {
    enable = true;
  };
}
