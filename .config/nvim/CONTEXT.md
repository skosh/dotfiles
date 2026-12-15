# Context

Terms used in `SPEC.md`.

## Spec

`SPEC.md`, the plain-English description of this Neovim config. It says *what* the config does and *why*, never *how*. The agent writes the Lua from it.

## Step

One numbered section of the Spec (e.g. 2.4). Each Step is implemented and committed on its own, as `step X.Y: <title>`.

## Check

The manual test at the end of a Step. I run it by hand after `ZR` (or `:restart` before Step 1.8) to accept the Step.

## Overlap

Two plugins that can do the same job. The Spec names which one owns it; the other has that feature turned off (e.g. gitsigns owns the gutter, so mini.diff's signs are off).
