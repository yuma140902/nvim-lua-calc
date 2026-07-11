# nvim-lua-calc

`nvim-lua-calc` is a small Neovim plugin that evaluates Lua code in the current buffer and replaces the selected text with the result.

Its main purpose is to provide a calculator-like workflow that can be used casually from normal mode while editing text.

(English / [日本語](README.ja.md))

## Requirements

- Neovim 0.7 or later

## Installation

With lazy.nvim:

```lua
{
  'yuma140902/nvim-lua-calc',
}
```

Lazy-load with lazy.nvim:

```lua
{
  'yuma140902/nvim-lua-calc',
  cmd = 'LCalc',
}
```

## Usage

Select Lua code and run:

```vim
:'<,'>LCalc
```

The selected text is evaluated and replaced with:

```text
{source} = {result}
```

Use the bang form to replace the selection with only the result:

```vim
:'<,'>LCalc!
```

Examples:

```lua
1 + 2
```

becomes:

```lua
1 + 2 = 3
```

Functions and constants from Lua's `math` library can be used without the `math.` prefix:

```lua
sin(pi / 2)
```

becomes:

```lua
sin(pi / 2) = 1
```

The plugin registers `:LCalc` automatically when loaded.
