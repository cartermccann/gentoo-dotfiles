# atlas fish config — at parity with kronos (~/dotfiles home/shell.nix).
#
# Everything interactive is guarded by `command -q`: this file is symlinked
# into place by the dotfiles phase, which can run before the packages phase
# has finished, and a fish that errors on startup is a fish you cannot use to
# fix the packages phase.
#
# Re-synced 2026-11-23 with nix-config home/shell.nix: host-wordmark greeting
# (atlas-banner, outside tmux only), worktrunk shell integration, `ai` alias.
# Still NOT ported: nrs/update (nix), heavy/heavy-stop (systemd + podman).

# ── PATH ───────────────────────────────────────────────────────
fish_add_path -g ~/.npm-global/bin
# Vendor CLIs that ship their own installers and live under $HOME
# (phases/32-devtools.sh). Added here rather than by their install scripts, so
# the entry exists in exactly one place instead of appended to a shell rc too.
fish_add_path -g ~/.fly/bin
fish_add_path -g ~/apps/google-cloud-sdk/bin
fish_add_path -g ~/.local/bin
fish_add_path -g ~/.cargo/bin
fish_add_path -g ~/.bun/bin
fish_add_path -g ~/projects/worldbanc/private/bin
# ~/.deno/bin is deliberately absent: deno comes from portage (dev-lang/deno-bin,
# pulled in by yt-dlp) at /usr/bin/deno. This entry used to shadow it with a
# second copy from the upstream installer — see phases/30-ai-tools.sh.
fish_add_path -g ~/go/bin # `go install` target (gum lives here)
fish_add_path -g ~/.opencode/bin

set -gx EDITOR nvim
set -gx VISUAL nvim

# ── Interactive tools ──────────────────────────────────────────
if status is-interactive
    command -q starship; and starship init fish | source
    command -q zoxide; and zoxide init fish | source
    command -q atuin; and atuin init fish | source
    command -q direnv; and direnv hook fish | source

    # fzf ships its fish bindings as a plain file rather than an init
    # subcommand — sourcing it defines fzf_key_bindings, calling it installs
    # C-t (files), C-r (history), M-c (cd).
    # NOTE: atuin also binds C-r and initialises after this, so atuin wins
    # there by design; C-t and M-c are fzf's.
    if command -q fzf; and test -f /usr/share/fzf/key-bindings.fish
        source /usr/share/fzf/key-bindings.fish
        fzf_key_bindings
    end

    # Greeting: the host wordmark, once per terminal, never inside tmux panes.
    function fish_greeting
        if not set -q TMUX; and command -q atlas-banner
            atlas-banner
        end
    end

    # worktrunk (`wt`): git worktree manager; shell init lets `wt switch` cd.
    command -q wt; and wt config shell init fish | source

    # Autosuggestion colour — visible but subtle on the near-black glass
    set -U fish_color_autosuggestion 90909a

    # ── Modern replacements ────────────────────────────────────
    # vi/vim -> nvim, matching kronos. Neither command exists on this machine
    # otherwise: app-editors/vim is not installed, only neovim, so muscle
    # memory hits "command not found" rather than falling back.
    command -q nvim; and alias vi nvim; and alias vim nvim

    command -q eza; and alias ls 'eza --icons'; and alias ll 'eza -la --icons'
    command -q bat; and alias cat bat
    command -q rg; and alias grep rg
    command -q duf; and alias df duf
    command -q yazi; and alias y yazi
    command -q glow; and alias md glow
    command -q tv; and alias tvf 'tv files'

    # ── Git ────────────────────────────────────────────────────
    # (worktree helpers gwa/gwr live in functions/, autoloaded)
    alias gs 'git status'
    alias ga 'git add'
    alias gc 'git commit'
    alias gp 'git push'
    alias gl 'git log --oneline --graph'
    alias gd 'git diff'
    alias gb 'git branch'

    # ── Docker ─────────────────────────────────────────────────
    alias dc 'docker compose'
    alias dps 'docker ps'
    alias dimg 'docker images'
    alias dlog 'docker logs'
    # ── Misc ─────────────────────────────────────────────────
    alias reload 'source ~/.config/fish/config.fish'
    alias cursor cursor-agent
    # Local chat model (same tag as nix-config lib/llm-models.nix `daily`).
    command -q ollama; and alias ai 'ollama run gemma4:12b-it-qat'
end

# Generated for envman. Do not edit.
test -s ~/.config/envman/load.fish; and source ~/.config/envman/load.fish

# >>> grok installer >>>
fish_add_path $HOME/.grok/bin
# <<< grok installer <<<


# Added by Antigravity CLI installer
set -gx PATH "/home/cjm/.local/bin" $PATH
