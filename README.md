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

With lazy.nvim, add the checkout as a local plugin. Adjust the directory to
match its location.

```lua
return {
    dir = vim.fn.expand("~/Documents/Projects/cloth.nvim"),
    lazy = false,
}
```

For Neovim’s built-in package loader, place the plugin directory at
`stdpath('data')/site/pack/local/start/cloth.nvim`.

Start Neovim and open a Cloth file. In that buffer, `:setlocal filetype? syntax?`
should show `filetype=cloth` and `syntax=cloth`.

## Tests

Run the file detection and highlighting tests from this directory.

```sh
nvim --clean --headless --cmd 'set rtp^=.' -l tests/highlight.lua
```
