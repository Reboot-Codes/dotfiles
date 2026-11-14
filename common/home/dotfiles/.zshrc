if [ -e /bin ]; then
  PATH="$PATH:/bin"
fi

if [ -e /usr/bin ]; then
  PATH="$PATH:/usr/bin"
fi

if [ -e /usr/sbin ]; then
  PATH="$PATH:/usr/sbin"
fi

if [ -e /run/current-system/sw/bin ]; then
  PATH="$PATH:/run/current-system/sw/bin"
fi

if [ -e ~/dev/scripts/remind.sh ]; then
  source ~/dev/scripts/remind.sh
fi

if [ -e "/home/reboot/.local/bin" ]; then
  PATH="$PATH:/home/reboot/.local/bin"
fi

if [ -e ~/dev/bin ]; then
  PATH="$PATH:/home/reboot/dev/bin"
fi

if [ -e ~/bin ]; then
  PATH="$PATH:/home/reboot/bin"
fi

if [ -e "/home/reboot/.config/emacs/bin" ]; then
  PATH="$PATH:/home/reboot/.config/emacs/bin"
fi

if command -v plasmashell &> /dev/null; then
	alias restart-plasmashell="killall plasmashell; kstart plasmashell"
fi

if command -v eza &> /dev/null; then
  alias ll="eza -l --icons always"
  alias ls="eza --icons always"
  alias tree="eza --icons always --tree --git-ignore"
fi

if command -v wget &> /dev/null; then
  alias wget-persistent="wget -c --tries=0 --user-agent=\"Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:109.0) Gecko/20100101 Firefox/115.0\" --waitretry=3 --timeout=30"
fi

if command -v git &> /dev/null; then
  if [ -d /etc/nixos ]; then
    alias nix-git="git -C '$@'"
  fi
fi

if command -v cargo-mommy &> /dev/null; then
  export CARGO_MOMMYS_PRONOUNS="his/their"
  export CARGO_MOMMYS_LITTLE="boy/pup/puppy"
  export CARGO_MOMMYS_ROLES="daddy/master/owner/handler"
  export CARGO_MOMMYS_MOODS="chill/ominous/thirsty/yikes"
  export CARGO_MOMMYS_PARTS="milk/dick/ass/paws/pits/pecs/muscles/musk/piss/balls"
  export CARGO_MOMMYS_FUCKING="slut/toy/pet/pervert/whore/pup/cocksleeve/puppy"

  alias cargo-daddy="cargo-mommy"
fi

if command -v fastfetch &> /dev/null; then
  if command -v fortune &> /dev/null; then
    if command -v lolcat &> /dev/null; then
      alias sclear="clear; fastfetch && fortune | lolcat"
    fi
  fi
fi

if command -v wget &> /dev/null; then
  alias wayback-download="wget --recursive --no-clobber --page-requisites --convert-links --domains web.archive.org --no-parent"
fi

unalias nix-rebuild nix-update nix-config 2>/dev/null || true

if command -v nix-store &> /dev/null; then
  alias nix-clean="sudo nix-collect-garbage -d; nix-store --gc"

  nix-rebuild() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
      local flake_dir="${DOTFILES_DIR:-$HOME/Projects/dotfiles}"
      sudo darwin-rebuild switch --flake "${flake_dir}#$(hostname -s)" --impure -L --show-trace "$@"
    elif command -v nixos-rebuild &> /dev/null; then
      local flake_dir="/etc/nixos"
      if [ ! -d "$flake_dir" ] && [ -d "$HOME/Projects/dotfiles" ]; then
        flake_dir="$HOME/Projects/dotfiles"
      fi
      sudo nixos-rebuild switch --flake "${flake_dir}#" --impure -L --show-trace "$@"
    else
      echo "Error: neither darwin-rebuild nor nixos-rebuild found." >&2
      return 1
    fi
  }

  nix-update() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
      local flake_dir="${DOTFILES_DIR:-$HOME/Projects/dotfiles}"
      nix flake update --flake "$flake_dir" && nix-rebuild "$@"
    elif command -v nixos-rebuild &> /dev/null; then
      local flake_dir="/etc/nixos"
      if [ ! -d "$flake_dir" ] && [ -d "$HOME/Projects/dotfiles" ]; then
        flake_dir="$HOME/Projects/dotfiles"
      fi
      if [ -w "$flake_dir" ] && { [ ! -e "$flake_dir/flake.lock" ] || [ -w "$flake_dir/flake.lock" ]; }; then
        nix flake update --flake "$flake_dir" && nix-rebuild "$@"
      else
        sudo nix flake update --flake "$flake_dir" && nix-rebuild "$@"
      fi
    else
      echo "Error: neither darwin-rebuild nor nixos-rebuild found." >&2
      return 1
    fi
  }

  nix-config() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
      nvim "${DOTFILES_DIR:-$HOME/Projects/dotfiles}"
    elif [ -d /etc/nixos ]; then
      sudo nvim /etc/nixos/configuration.nix
    fi
  }
fi

if [ "$SSH_CLIENT" ]; then
  export PINENTRY_USER_DATA=pinentry-curses
fi

if [ -n "$SSH_CLIENT" ] || [ -n "$SSH_TTY" ]; then
  if [ -e "/run/user/$(id -u)/bus" ]; then
    export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
  fi
fi

unset SSH_AGENT_PID
if [ "${gnupg_SSH_AUTH_SOCK_by:-0}" -ne $$ ]; then
  export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
fi
export GPG_TTY=$(tty)
gpg-connect-agent updatestartuptty /bye >/dev/null 2>&1

PATH="$PATH:."

# hhdfhgh this don't work.
# bindkey  "^[[1~"   beginning-of-line
# bindkey  "^[[4~"   end-of-line
# bindkey  "^[[3~"   delete-char

# Check if this session is interactive (fix `scp` lmao)
if [[ $- == *i* ]]; then
  if [[ -z "$TMUX" ]] && [[ -n "$SSH_TTY" ]]; then
    # Create session detached first if it doesn't exist, set prefix, then attach
    if ! tmux has-session -t ssh_tmux 2>/dev/null; then
      tmux new-session -d -s ssh_tmux
      tmux set-option -t ssh_tmux prefix C-b
      tmux bind-key -T root C-b send-prefix
      tmux set-option -t ssh_tmux status-left "#[fg=colour0,bg=colour3,bold] [C-b] #[default] "
    fi
    exec tmux attach-session -t ssh_tmux
  fi

  fastfetch
  fortune | lolcat
fi
