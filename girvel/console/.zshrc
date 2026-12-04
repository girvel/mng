export EDITOR="nvim"
export WORKSHOP="$HOME/workshop"
source $HOME/.config/zsh/config.zsh
export TERMINAL="ghostty"
export PATH=$PATH:"$HOME/.local/bin/:$HOME/.zvm/bin:$HOME/.cargo/bin"

if [[ -f "$HOME/.desktop" ]]; then
    $HOME/.desktop
fi
