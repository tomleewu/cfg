# Dotfiles

Install GNU Stow using your package manager. On macOS, run `brew install stow`.

From this checkout, preview and link the regular configs.

```sh
stow -nv --no-folding -t "$HOME" home
stow --no-folding -t "$HOME" home
```

If Stow reports a conflict, compare the existing file with the copy in this
checkout and save the existing file before creating the link.

On Macs that use Karabiner, link its directory after linking `home`.

```sh
stow -nv -t "$HOME" karabiner
stow -t "$HOME" karabiner
```

Karabiner watches the directory for JSON updates. After moving an existing
installation, restart its console user server as described in the
[Karabiner documentation](https://karabiner-elements.pqrs.org/docs/manual/misc/configuration-file-path/).

Edit the live files or the files in this checkout. They share the same
contents. Run `config status` from zsh to review changes in this repo.
