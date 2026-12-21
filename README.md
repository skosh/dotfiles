# dotfiles

Config for Neovim, Git, Lazygit, mise, Starship and Rex (macOS).

## 1. Install tools

```sh
xcode-select --install
brew install git neovim tree-sitter-cli ripgrep fd lazygit git-delta mise starship
brew install --cask font-jetbrains-mono-nerd-font
```

- Neovim must be **0.12+**.
- Install `tree-sitter-cli` from brew, not npm.

## 2. Clone

```sh
git clone <repo-url> ~/Projects/dotfiles
cd ~/Projects/dotfiles
```

## 3. Link configs

```sh
mkdir -p ~/.config
for dir in git lazygit mise nvim rex; do
  ln -sfn "$PWD/.config/$dir" ~/.config/$dir
done
ln -sf "$PWD/.config/starship.toml" ~/.config/starship.toml
```

## 4. Shell setup

Add to `~/.zshrc`:

```sh
eval "$(mise activate zsh)"
eval "$(starship init zsh)"
```

Then restart the shell.

## 5. Languages (mise)

```sh
mise install
rustup component add rust-analyzer
```

## 6. Git identity

- Edit emails in `.config/git/personal.gitconfig` and `.config/git/work.gitconfig`.
- Work identity applies to repos under `~/Projects/work_directory/`.

## 7. Neovim

```sh
nvim
```

- Plugins, LSP servers and formatters install on first start. Wait, then restart.
- Check with `:checkhealth`.

## 8. Rex

- Set a Nerd Font in Settings > Terminal.
- Prefix key: `ctrl+s`. Reload config: `ctrl+s r`.
