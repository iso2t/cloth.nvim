# cloth.nvim

Cloth syntax highlighting for Neovim. Opening a `.co` or `.clib` file selects
the `cloth` filetype. The plugin uses Neovim’s built-in syntax engine and your
active colorscheme.

It highlights declarations, type arguments, function calls, operators, comments
and literals, including Unicode decimal digits. Inside `#"…"`, expressions in
braces get Cloth highlighting. Doubled braces stay literal, and an adjacent
quoted fragment can continue the interpolation. Triple-quoted raw strings can
span lines. Braced `interop<C>` bodies use Neovim’s bundled C highlighting.

## Installation

### lazy.nvim

To have lazy.nvim clone the plugin from GitHub, add this spec to your config.
If your config imports `plugins`, save it in `lua/plugins/cloth.lua`.

```lua
return {
    "iso2t/cloth.nvim",
    lazy = false,
}
```

If you prefer to manage the checkout yourself, clone the repository first.

```sh
git clone https://github.com/iso2t/cloth.nvim.git ~/Documents/Projects/cloth.nvim
```

Use this local plugin spec with the path where you cloned the repository.

```lua
return {
    dir = vim.fn.expand("~/Documents/Projects/cloth.nvim"),
    lazy = false,
}
```

### Git with Neovim’s built-in package loader

Neovim loads plugins from `site/pack/local/start/` under its data directory.
This command uses the default data directory on Linux and macOS.

```sh
git clone https://github.com/iso2t/cloth.nvim.git \
    ~/.local/share/nvim/site/pack/local/start/cloth.nvim
```

You can check your data directory in Neovim with `:echo stdpath('data')`.

### Verify the installation

Restart Neovim and open a `.co` or `.clib` file. In that buffer,
`:setlocal filetype? syntax?` should show `filetype=cloth` and `syntax=cloth`.

## Tests

Run the file detection and highlighting tests from this directory.

```sh
nvim --clean --headless --cmd 'set rtp^=.' -l tests/highlight.lua
```
