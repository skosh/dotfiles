# Neovim setup spec

My Neovim config, written as a spec in plain English.
It describes *what* I want and *why*, never *how*. The agent writes the Lua.

Terms used here (Spec, Step, Check, Overlap, …) are defined in `CONTEXT.md`.

## How to use this spec

### The loop

1. Pick the next **Step**.
2. Ask the agent to implement only that Step.
3. `ZR` (from Step 1.8 on; `:restart` before that) and run the Step's **Check** by hand.
4. Review the diff and commit: `step X.Y: <title>`.

### Prompt for the agent

```
Read SPEC.md and CONTEXT.md. Implement only Step <X.Y>. Add nothing beyond it.
Check your work lightly:
- Neovim starts without errors: nvim --headless +qa
- New keymaps exist: nvim --headless -c 'verbose map <key>' +qa
Don't build test projects or drive the UI. I run the Check myself after :restart.
If the spec is ambiguous or contradicts the code, ask me instead of guessing.
```

### Rules

- Run the agent in a separate terminal split (a Rex pane), not in `:terminal`. `:restart` kills it.
- `:restart` is blocked by unsaved buffers. `ZR` saves first.
- After a Step adds a plugin, lazy.nvim installs it on restart. Wait for it to finish, then `ZR` once more.

---

## 0. Prerequisites

### 0.1 Neovim

- Neovim **0.12** or newer (`vim.lsp.enable`, `after/lsp/`, ui2, `:restart`).

### 0.2 CLI tools

| Tool | Why | Install |
| --- | --- | --- |
| `git` | lazy.nvim clones plugins with it | |
| `tree-sitter` CLI **0.26.1+** + C compiler | nvim-treesitter's main branch builds parsers locally. Must come from the package manager, **not npm**. | `brew install tree-sitter-cli` |
| `curl` and `tar` | Parser and blink.cmp binary downloads | |
| Node.js + npm | Mason installs most language servers through npm | |
| `ripgrep` and `fd` | Back telescope's live grep and file finder | |
| `lazygit` and `git-delta` | The git UI and its diff renderer | `brew install lazygit git-delta` |
| `make` | Builds telescope-fzf-native | |
| `rust-analyzer` | Rust language server, from rustup so it matches the toolchain (not Mason) | `rustup component add rust-analyzer` |

### 0.3 Font

- A Nerd Font in Rex (Settings > Terminal).
  - Icons appear in the tabline, statusline, completion menu, and neo-tree. A plain font shows boxes.

### 0.4 Git

- `~/.config/nvim` is a git repository.
- `lazy-lock.json` is **committed**, not ignored.
  - Plugin versions are reproducible, and `:Lazy restore` rolls back a bad update.
- `SPEC.md` and `CONTEXT.md` (the terms this spec uses) are tracked.

### Check

- `nvim --version` shows 0.12+.
- `tree-sitter --version` prints 0.26.1 or newer. `lazygit --version`, `delta --version`, `rust-analyzer --version` all print a version.
- `git -C ~/.config/nvim status` works, and `git ls-files` lists `SPEC.md` and `CONTEXT.md`.

---

## 1. Foundation

### 1.1 Layout

- `~/.config/nvim`: the config root
  - `init.lua`: enables `vim.loader` for faster startup, then requires these, in order:
    1. `skosh.utils`, assigned to the global `Skosh`
    2. `skosh.config.options`, `.keymaps`, `.autocmds`, `.commands`
    3. `skosh.lazy`
  - `lua/skosh/`
    - `utils/init.lua`: returns a table of helper modules.
      - Later Steps add modules like `utils/tabline.lua`, exposed as `Skosh.tabline`.
    - `config/`: plain Neovim settings, one file per name above. No plugin code.
    - `lazy.lua`: bootstraps lazy.nvim and imports every file in `skosh/plugins/`.
      - Update checker **off**. Plugins update only when I run `:Lazy update`, and I review the lockfile diff.
      - Change detection notifications **off**.
      - Luarocks support **off**. No plugin needs it.
    - `plugins/`
      - One file per plugin group (e.g. `ui.lua`, `lsp.lua`, `git.lua`), each returning lazy.nvim specs.
      - Group files hold **no keymaps**.
      - `keymaps.lua`: every keymap that uses a plugin. One file to read when I want to know what a key does.
        - Global keys: lazy.nvim specs (`{ "<plugin>", keys = { … } }`). lazy.nvim merges them with the group files, so the keys still trigger lazy-loading.
        - Keys inside a plugin's own window (telescope, neo-tree): `opts` fragments (`{ "<plugin>", opts = { … } }`), merged with the group file's `opts`.
        - Per-buffer keys that must override Neovim's built-in filetype keys: set from autocmds at the top of the file.
  - `after/lsp/<name>.lua`: per-server LSP settings (Step 5.3).
- Lua files are indented with tabs, formatted by stylua with its defaults.

#### Check

- `nvim --headless +qa` prints nothing.
- `:lua print(vim.inspect(Skosh))` prints `{}` (no helpers yet at this Step).
- `:Lazy` opens and lists only lazy.nvim.

### 1.2 Leader and basics

- Leader and local leader are **Space**. Both are set before lazy.nvim loads.
- Mouse is **off**. Keyboard only.
- Node, Perl, Python, and Ruby providers are **off**. No plugin uses them. Language servers and formatters don't need them.
- Clipboard is `unnamedplus`, so yank and paste go through the system clipboard.
- Indent is **2 spaces**:
  - `tabstop`, `shiftwidth`, `softtabstop` are all **2**
  - `expandtab` **on**
  - No `smartindent`: Treesitter indent (Step 4.1) replaces it, and Neovim's built-in indent files cover the rest.
  - Languages with their own style guide keep it: Neovim's built-in ftplugins set 4 spaces for Python (PEP 8), Rust, and Markdown. These are not overridden.
- `-` counts as part of a word only in **css, scss, sass, less, html** buffers.
  - Fits CSS classes and kebab-case. In Python, Ruby, and TS, `a-b` stays three tokens.

#### Check

- `:set mouse?` → empty. Clicking does nothing.
- `:checkhealth vim.provider lazy` shows no warnings.
- `yy` in Neovim, then `Cmd-V` in another app pastes the line.
- `:verbose set ts? sw? sts? et?` → 2, 2, 2, expandtab (in a Lua or CSS file). In a `.py` file → 4, 4, 4, expandtab, set by Neovim's Python ftplugin.
- In a `.css` file, `ciw` on `foo-bar` replaces the whole name. In a `.py` file, `ciw` on `a-b` replaces only `a`.

### 1.3 Look of the buffer

- **Hybrid** line numbers: `number` + `relativenumber`.
- `cursorline` **on**. No wrap by default (`<leader>uw` toggles it; wrapped lines break between words), `scrolloff` **10**, `sidescrolloff` **8**.
- `signcolumn` **always on**, so text doesn't jump when git or diagnostic marks appear.
- `cmdheight` **0** and one global statusline (`laststatus` **3**). Maximizes vertical space.
- **Rounded** borders on every float (`winborder`).
- Popup menu: at most **10** rows, slightly see-through (`pumheight` **10**, `pumblend` **10**).
- Matching brackets flash briefly (`showmatch` **on**, `matchtime` **2**).
- `title` **on**, so the Rex tab shows the file name.
- Diagonal `╱` fill in empty diff areas.

#### Check

- Open `init.lua`: the cursor line shows its real number, others are relative.
- No command line row at the bottom.
- `:lua vim.lsp.util.open_floating_preview({"hi"}, "")` has rounded corners.
- `:diffsplit` on a changed file shows `╱` in the empty side.

### 1.4 Search, files, undo

- `ignorecase` + `smartcase`: case-insensitive until a capital letter is typed.
- `path` adds `**`, so `:find` searches subfolders.
- `:` completion:
  - `wildmode` is `longest:full,full`
  - `wildignore` skips `*/node_modules/*`, `*.o`, `*.obj`, `*.pyc`, `*.class`, `*.jar`, `*/__pycache__/*`, `*/.venv/*`
- `swapfile` and `writebackup` **off**.
- Persistent undo (`undofile` **on**) in `~/.cache/nvim/undodir`.
- Snappier timing: `updatetime` **300**, `timeoutlen` **500**, `ttimeoutlen` **0**.

#### Check

- `/skosh` in `init.lua` matches `Skosh` too. `/Skosh` matches only `Skosh`.
- `:find opt<Tab>` completes to `lua/skosh/config/options.lua`.
- Edit `init.lua`, `:wq`, reopen it, `u` undoes the edit.

### 1.5 Splits and folds

- New splits open **below** and to the **right**.
- Folds come from **Treesitter**, `foldlevel` **99**: everything starts unfolded.
  - Folds work once Step 4.1 installs parsers. Before that, files just don't fold.

#### Check

- `:split` opens below, `:vsplit` opens right.
- `:e $VIMRUNTIME/lua/vim/keymap.lua`, `zc` / `zo` inside a function, then `zM` / `zR`.

### 1.6 Messages

Neovim 0.12's experimental **ui2** handles messages. It's turned on at the end of `config/options.lua`.

- ui2 is enabled through an internal module, so its API may change in a later Neovim. If it breaks after an upgrade, turn ui2 off rather than patching around it.
- Short messages: corner popup up to **30%** of the screen tall, gone after **5 seconds**.
- Long output (errors, `:ls`, `:verbose`, shell commands, progress): a scrollable pager up to **half** the screen.
- Search count, completion, `:` completion list, and confirm prompts stay in the command line.
  - The entered search pattern isn't echoed after `Enter`: with `cmdheight` 0, ui2 drops it. The count (`[3/12]`) and the highlighted matches show what was searched.
- Output of a command I type goes to the command line too, whatever its kind.
  - It expands over the bottom of the screen until the next key. `Enter` moves it into the pager.

[tiny-cmdline.nvim](https://github.com/rachartier/tiny-cmdline.nvim) shows the `:` command line as a floating box, centered left to right, **20%** from the top. Set up in `plugins/ui.lua`.

- With `cmdheight` 0, the command line needs somewhere to appear, and near the top is where the eyes already are.

#### Check

- `:echo "hi"`, `:lua print("hi")`, `:foo`, `:!ls`, `:verbose set ts?`, `:ls`
- Typing `:` opens a centered float near the top.

### 1.7 Autocmds

- Yanked text flashes briefly.
- Only the active window shows the cursorline.

#### Check

- `yy` flashes the line.
- `:vsplit`, `<C-w>w`: the cursorline moves with focus.

### 1.8 Core keymaps

| Keys | Mode | Action | Notes |
| --- | --- | --- | --- |
| `ZR` | n | Saves all buffers, then `:restart` | Reloads the config and restores windows, tabs, buffers. |
| `x` | n | Deletes a char without copying | |
| `<leader>d`, `<leader>c`, `<leader>p` | **visual only** | Delete, change, paste without touching the yank register | Normal-mode `<leader>d…` / `<leader>c…` stay free as prefixes for diff and code keys, with no `timeoutlen` pause. No other visual key may start with these. |
| `+` / `-` | n | Increment / decrement numbers | |
| `<C-a>` | n | Selects all | |
| `te` | n | Opens a new tab | |
| `tx` | n | Closes the current tab | Pairs with `te`. Normal-mode `t` + `x` ("till x") is lost; `dtx` / `ctx` still work. |
| `Tab` / `Shift-Tab` | n | Cycle tabs | |
| `ss` / `sv` | n | Split below / right | Short, home-row window control. |
| `sh` `sj` `sk` `sl` | n | Move between windows | |
| `<C-m>` | n | Jumps forward in the jump list | `<C-i>` is Tab in the terminal, and Tab is taken. Needs a terminal that sends `<C-m>` distinctly from Enter (Rex, through libghostty). |
| `<leader>o` / `<leader>O` | n | Open a line below / above without continuing a comment | |
| `<leader>h` | n | Clears search highlight | |
| `gl` | n | Shows the diagnostics of the current line in a float | |
| `<leader>uw` | n | Toggles line wrap in the current window | Wrap is off by default (Step 1.3). |

#### Check

- `:verbose map ZR`, `:verbose map ss`, `:verbose vmap <leader>p` each show one mapping from `config/keymaps.lua`.
- `:verbose nmap <leader>uw` shows one mapping from `config/keymaps.lua`. On a long line, `<leader>uw` wraps it; pressing it again turns wrap off.
- `:verbose nmap <leader>p` and `:verbose nmap dw` show nothing.
- `yiw` on a word, select another word, `<leader>p`, then select a third, `<leader>p` again: the same word is pasted both times.
- `te`, `Tab`, `Shift-Tab` cycle tabs, `tx` closes one. `ss`, `sv`, `sh/sj/sk/sl` work.
- Change a setting in `options.lua`, `ZR`: Neovim comes back with the same windows and the setting applied.
- `<C-o>` then `<C-m>` returns to where I was, and `Enter` still moves down a line (Rex sends them as different keys).

### 1.9 Close hidden buffers

- `<leader>bd` closes every hidden buffer, except unsaved ones.

#### Check

- Open 3 files with `:e`, modify one without saving, `<leader>bd`, `:ls`: only the visible buffer and the modified one remain.

---

## 2. Look & feel

### 2.1 Colorscheme

- [catppuccin](https://github.com/catppuccin/nvim), **macchiato** flavor, **transparent** background.
  - Rex's background shows through.
  - Loads first, before any other plugin.
  - Integrations turned on for the plugins in this spec (telescope, neo-tree, blink.cmp, gitsigns, mini, snacks, …).

#### Check

- `:colorscheme` → `catppuccin-macchiato`.
- The editor background is the terminal's own background.
- `:Lazy` lists catppuccin as loaded.

### 2.2 Icons

- [mini.icons](https://github.com/nvim-mini/mini.icons), also mocking nvim-web-devicons.
  - One icon source for every plugin. nvim-web-devicons is **not** installed.

#### Check

- `:lua print(require("nvim-web-devicons").get_icon("init.lua"))` prints an icon (served by mini.icons).
- `:Lazy` does not list nvim-web-devicons.

### 2.3 Tabline

A custom tabline in `utils/tabline.lua`, no plugin.

- Shown only when there are **2** or more tabs.
- Each tab shows the active window's file name with its icon, padded with **3** spaces, between slanted separators.
  - Both edges slant outward going down, so each tab is a trapezoid, wider at the bottom.
- Colors from the catppuccin palette (current flavor):
  - Active tab: bold **base** text on **yellow**
  - Inactive tab: **text** on **surface0**
  - The icon takes the tab's text color.
  - The separators take the tab's color on a transparent background, and so does the empty area after the last tab.
- Names longer than **20** characters are cut to **17** plus `…`.
- Unsaved tabs show `[+]` before the icon.
- Terminals show `[Terminal]` and empty buffers `[No Name]`, with no icon.
- A neo-tree window shows `[Explorer]`, with no icon.

#### Check

- One tab: no tabline. `te`: the tabline appears.
- Open a file with a long name: it's cut with `…`.
- Modify a buffer: `[+]` appears before the icon.
- `:terminal` in a new tab shows `[Terminal]`.

### 2.4 Statusline

[lualine](https://github.com/nvim-lualine/lualine.nvim), one global bar, theme `auto`.

| Section | Content |
| --- | --- |
| a | Mode |
| b | Git branch |
| c | Project root name (only when it differs from cwd), filetype icon, pretty path |
| x | Macro recording register, diagnostics, git diff counts |
| y | Progress |
| z | line:column |

- The project root is found by searching upward for `.git`, `lua`, `package.json`, `Makefile`, `Cargo.toml`, `go.mod`, `pyproject.toml`, or `Gemfile`.
- Refreshes on cursor move and macro start/stop.
  - The recording indicator replaces the hidden command line.

#### Check

- One statusline across all splits.
- `qa`: the statusline shows `recording @a`. `q` stops it, and it disappears.
- In a git repo, the branch shows. Edit a line and save: diff counts update (while typing from Step 6.1).

### 2.5 Window labels

- [incline.nvim](https://github.com/b0o/incline.nvim) shows a filename tag with an icon in the top-right corner of each window, plus `[+]` when unsaved.
  - With one global statusline, each split still needs to say which file it holds.
- The tag hides when the cursor reaches its line.

#### Check

- `sv` with two different files: each window has its own tag.
- Move the cursor to the first line under the tag: it hides.

### 2.6 Snacks

[snacks.nvim](https://github.com/folke/snacks.nvim) provides the notifier, indent guides, statuscolumn, word highlighting, file-rename helpers, and lazygit.

- **Picker is off.** telescope is the picker (Overlap).
- **Words**: the word under the cursor is highlighted everywhere. `]]` / `[[` jump between occurrences.
  - Needs a language server, so it works after Step 5.1.
- **Smooth scroll** is **off**. Scrolling should feel instant.
- Loads right after the colorscheme, before every other plugin.

#### Check

- `:lua vim.notify("hello")` shows a snacks notification.
- Indent guides appear in a nested Lua file.
- `:lua Snacks.picker` is not used anywhere: `:verbose map ;f` (after Step 3.1) points to telescope.

---

## 3. Navigating

### 3.1 Picker

[telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) with [telescope-fzf-native](https://github.com/nvim-telescope/telescope-fzf-native.nvim) for sorting, built with `make`.

| Keys | Action | Notes |
| --- | --- | --- |
| `;f` | Finds files, including hidden ones, excluding `.git/` | Dotfiles like `.github/` and `.env.example` are part of real projects. |
| `;g` | Live-greps, including hidden files, excluding `.git/` | |
| `;;` | Reopens the last picker | |
| `\\` (press `\` twice) | Lists open buffers | Most recent first. |
| `;d` | Lists diagnostics | |
| `;n` | Shows notification history | Through snacks' notifier history. |
| `;h` | Lists git hunks of the repo | From gitsigns (Step 6.1). Telescope has no hunk picker: gitsigns sends every hunk of the repo to the quickfix list, and telescope shows that list. |
| `;t` | Lists TODO comments | From todo-comments (Step 4.3). |

- Telescope uses a horizontal layout with the prompt on top, results sorted top-down, and rounded borders.
- `<C-j>` / `<C-k>` move through results. `<Esc>` closes it in one press (no normal mode).
- `<C-s>` opens the selection in a split below, replacing telescope's `<C-x>`. Matches `ss`. `<C-v>` (split right) and `<C-t>` (new tab) stay.

#### Check

- `;f` in this repo finds `CONTEXT.md` and a dotfile like `.gitignore` (if any). No `.git/` entries.
- `;g` `Skosh` shows matches. `<Esc>` closes, `;;` reopens it with the same query.
- `\\` lists buffers.
- `:checkhealth telescope` shows fzf-native as found.

### 3.2 File explorer

[neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) replaces netrw and shows hidden files (dotfiles visible, git-ignored files dimmed).

- Opens only on `sf`, never by itself. `nvim .` (or any folder) starts on an empty buffer, like plain `nvim`. netrw is off too.
- Opens as a **left sidebar**, **35** columns, and reveals the current file.
- Follows the current file while open.
- Closes itself when it's the last window.
- Git status and diagnostics marks are on.
- Renaming or moving a file in neo-tree asks the LSP to update imports (through snacks' rename helper), and saves those edits.

| Keys | Action | Notes |
| --- | --- | --- |
| `sf` | Toggles neo-tree, revealing the current file | |
| `h` (in tree) | Closes the node, or goes to the parent | |
| `l` (in tree) | Opens the file or expands the folder | |
| `q` (in tree) | Closes neo-tree | |
| `S` / `v` / `t` (in tree) | Opens the file in a split below / a split right / a new tab | neo-tree's `s` is off, so `sh` `sj` `sk` `sl` and `sf` work in the tree too. |

#### Check

- `nvim .` starts on an empty `[No Name]` buffer, with no tree. `:ls` lists no folder buffer.
- `sf` opens the tree with the current file highlighted. `sf` again closes it.
- `h` / `l` collapse and open folders.
- After Step 5.1, in a TS project: rename `a.ts` to `b.ts` in neo-tree (`r`), and files importing it are updated and saved.

---

## 4. Syntax

### 4.1 Treesitter

[nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter), **main** branch, not lazy-loaded.

- Ensures these parsers:
  - bash, bicep, c, css, diff, dockerfile, embedded_template, git_config, git_rebase, gitcommit, gitignore, html, javascript, jsdoc, json, lua, luadoc, luap, make, markdown, markdown_inline, printf, python, query, regex, ruby, rust, scss, sql, toml, tsx, typescript, vim, vimdoc, xml, yaml
- A FileType autocmd starts highlighting, Treesitter indent, and Treesitter folds whenever a parser exists.
  - Treesitter indent is experimental upstream. If it misbehaves for a language, that language falls back to Neovim's own indent.
- `:TSUpdate` runs after lazy.nvim installs or updates the plugin.
  - Parsers stay in sync with the plugin version.

#### Check

- First start installs parsers. `:checkhealth nvim-treesitter` shows them with no errors.
- Open a `.py`, `.rb`, `.tsx` file: `:Inspect` on a keyword shows `@keyword` from treesitter.
- `zc` inside a Python function folds it (Step 1.5).

### 4.2 Text objects

[nvim-treesitter-textobjects](https://github.com/nvim-treesitter/nvim-treesitter-textobjects), **main** branch, to match nvim-treesitter.

| Keys | Mode | Action |
| --- | --- | --- |
| `af` / `if` | x, o | Around / inside a function |
| `ac` / `ic` | x, o | Around / inside a class |
| `aa` / `ia` | x, o | Around / inside an argument |
| `]f` / `[f` | n, x, o | Next / previous function start |

- Selection jumps ahead to the next match when the cursor isn't inside one.
- Motions add to the jump list.
- No argument or class motions:
  - `]a` / `[a` are Neovim's argument-list keys.
  - `]]` / `[[` belong to snacks words (Step 2.6).
  - `]c` / `[c` belong to mini.diff (Step 6.2).
- The plugin's own default keymaps are off. Only the keys above exist.

#### Check

- In a Python file, `vaf` selects the whole function, `dia` deletes one argument.
- `]f` jumps to the next function, `<C-o>` jumps back.
- `:verbose nmap ]a` still shows Neovim's `:next`.

### 4.3 Small highlights

- [todo-comments.nvim](https://github.com/folke/todo-comments.nvim) highlights `TODO`, `FIXME`, and the like, with defaults. `;t` lists them in telescope (Step 3.1).
- [nvim-highlight-colors](https://github.com/brenoprata10/nvim-highlight-colors) paints hex, rgb, hsl, ANSI, and CSS variable colors as backgrounds. **Tailwind on**.
  - Named colors (`red`, `white`) are **off**: plain words in code shouldn't light up.
  - Tailwind classes are painted in every file from the plugin's own list, and through the tailwindcss server once it's attached (Step 5.1).
  - Neovim's LSP document colors are turned off, so colors aren't painted twice.

#### Check

- Type `-- TODO: test` in a Lua file: it's highlighted.
- Type `#ff0000` in a CSS file: it's painted red.
- Type `bg-red-500` in any file: it's painted red. `red` alone is not.

## 5. Code smarts

### 5.1 Language servers

[Mason](https://github.com/mason-org/mason.nvim) installs tools. Nothing auto-updates.

- [mason-lspconfig](https://github.com/mason-org/mason-lspconfig.nvim) installs the servers and turns them on with `vim.lsp.enable`:
  - vtsls, eslint, basedpyright, ruff, ruby_lsp, lua_ls, cssls, tailwindcss
- rust_analyzer is turned on with `vim.lsp.enable` too, but comes from rustup (Step 0.2), not Mason.
- [mason-tool-installer](https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim) installs the rest on start:
  - Formatters: prettierd, prettier, stylua, shfmt
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) supplies defaults. No `require("lspconfig").x.setup()` calls.
- Every server gets file-rename support (`didRename` / `willRename`).
- Linting comes from the servers (eslint, ruff, ruby_lsp's RuboCop). No nvim-lint.
- ruby_lsp: if a project has a `Gemfile`, the project's bundled ruby-lsp is preferred.

#### Check

- `:Mason` shows every server and tool above as installed, and no rust-analyzer.
- Open a `.ts`, `.py`, `.rb`, `.lua`, `.rs` file: `:checkhealth vim.lsp` lists the expected clients attached.
- A Python file with `import os` unused shows a ruff diagnostic.
- Word highlighting from Step 2.6 now works: `]]` jumps to the next occurrence.

### 5.2 Diagnostics look

- Underlined, not updated while typing, sorted by severity.
- Inline text: `● message`, with the source only when there are several.
- Gutter icons are Nerd Font icons, one each for error, warning, info, and hint. (mini.icons has no diagnostic icons.)
- Floats have a rounded border and show the source when there are several.

#### Check

- In a `.tsx` file type `const x: number = 'a'`:
  - The error is underlined, with `● Type 'string' is not assignable…` inline and an error icon in the gutter.
  - eslint also flags the unused `x`, so messages show their source.
- `gl` shows a float with both.

### 5.3 Per-server settings

Live in `after/lsp/<name>.lua`. Neovim merges them automatically.

- **vtsls**:
  - Uses the workspace TypeScript and updates imports on file move.
  - Server-side fuzzy matching and function-call completion.
  - Inlay hints are short: no variable types, **30** characters max.
- **lua_ls**: [lazydev.nvim](https://github.com/folke/lazydev.nvim) (in `plugins/lsp.lua`, loaded for Lua files only) feeds it the Neovim runtime and plugin types, loaded only for the modules a file actually requires (faster than loading the whole runtime). Shows param-type hints, silences a few noisy checks.
- **basedpyright**:
  - Uses the project's `.venv` when there is one (uv projects), otherwise the `python` on `PATH`.
  - Leaves import organizing and linting to ruff (no duplicate diagnostics).
- **ruff**: hover is off, basedpyright provides it.
- **cssls**: ignores empty rules. Tailwind's at-rules are not errors:
  - v4: `@import "tailwindcss"`, `@theme`, `@utility`, `@variant`, `@custom-variant`, `@source`, `@plugin`, `@config`, `@reference`, `@apply`
  - v3: `@tailwind`, `@apply`, `@layer`, `@screen`
- **tailwindcss**: only starts in Tailwind projects:
  - v3: a `tailwind.config.*` file
  - v4: no config file, so a `tailwindcss` dependency in `package.json`, or a CSS file that imports `tailwindcss`

#### Check

- In this repo, `vim.` in a Lua file completes Neovim APIs. No "undefined global vim" warning.
- In a TS file, `:lua vim.lsp.inlay_hint.enable(true)` shows short hints.
- In a Python file, hover (`K`) comes from basedpyright only, not twice.
- In a uv project, an import of a package installed only in `.venv` resolves (no "import could not be resolved").
- In a Tailwind v4 project, `@theme` in a CSS file shows no error.

### 5.4 Completion

[blink.cmp](https://github.com/saghen/blink.cmp), version `1.*`, `enter` preset: Enter accepts.

- Every language server from 5.1 also gets blink.cmp's completion capabilities.
- Sources: LSP, path, snippets, buffer.
- Auto-brackets after functions. Docs pop up after **200 ms**.
- Menu items are colorized by Treesitter, with kind icons from mini.icons.
- Ghost text **off**. The menu already shows the item.
- In the command line, the menu opens by itself for `:` commands only, with nothing preselected.
- `<C-j>` / `<C-k>` move through the menu, in insert mode and the command line, like telescope (Step 3.1).
  - With no menu open, they keep their usual action (insert-mode `<C-k>` shows signature help from Step 5.7).

#### Check

- In a Lua file, `vim.api.nvim_` opens the menu. Docs appear after a moment. Enter accepts.
- Accepting a function adds `()`.
- Typing `:set` shows a menu. Typing `/foo` doesn't.
- With the menu open, `<C-j>` / `<C-k>` move down / up.

### 5.5 Pairs

- [mini.pairs](https://github.com/nvim-mini/mini.pairs) with defaults, in insert and command mode.

#### Check

- Typing `(` inserts `()`, with the cursor inside.

### 5.6 Formatting

[conform.nvim](https://github.com/stevearc/conform.nvim) formats on save with a **1000 ms** timeout, falling back to the LSP.

| Filetypes | Formatter |
| --- | --- |
| js, ts, jsx, tsx, json, css, scss, less, html, markdown, mdx, yaml | prettierd, then prettier (first available) |
| python | ruff: organize imports, then format. No auto-fix on save (unused imports aren't deleted mid-edit); fixes go through `<leader>ca`. |
| ruby | LSP (ruby_lsp → RuboCop) |
| rust | LSP (rust-analyzer → rustfmt) |
| lua | stylua |
| sh, zsh | shfmt |

- `:ToggleFormatter` turns format-on-save off or back on for the current buffer, with a notification. It lives in `config/commands.lua`.

#### Check

- Mess up the indentation of a Lua file, `:w`: it's fixed.
- In a Python file, unsorted imports get sorted on `:w`, and an unused import is **not** removed.
- `:ConformInfo` shows the formatters for the current buffer as available.
- `:ToggleFormatter`, mess it up, `:w`: it stays messy. `:ToggleFormatter` again re-enables it.

### 5.7 LSP keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `gd` | Goes to the definition | Through telescope, like `gy`, `gr`, `gI`. |
| `gD` | Goes to the declaration | |
| `gy` | Goes to the type definition | |
| `gr` | Lists references | |
| `gI` | Goes to the source definition in TypeScript, the implementation in other languages | Skips `.d.ts` to reach the real code. |
| `;c` | Lists incoming calls | |
| `K` | Shows hover docs | Neovim's own mapping, set when a server attaches. |
| `gK` / `<C-k>` (insert) | Show signature help | Neovim's insert-mode `<C-s>` does the same and stays. |
| `<C-j>` | Jumps to the next diagnostic with a float | Neovim's `]d` / `[d` stay too. |
| `<leader>ca` | Shows code actions | |
| `<leader>cr` | Renames the symbol | |
| `<leader>cR` | Renames the file with import updates | |
| `<leader>f` | Formats now | |
| `<leader>cl` | Shows LSP info (`:checkhealth vim.lsp`) | |

- Neovim's default `gr*` LSP keymaps (`grr`, `gra`, `grn`, `gri`, `grt`, `grx`) are **deleted**.
  - Otherwise `gr` waits `timeoutlen` for a second key on every press. The keys above cover what they did.

#### Check

- `:verbose nmap grr` lists only `gr` (Vim also lists mappings that are a prefix of what you typed). `gr` opens references instantly, with no pause.
- In a TS file with an imported function: `gd` jumps to it, `gr` lists references in telescope, `gI` on a library function lands in `.js`, not `.d.ts`.
- `K` shows a rounded hover. `<C-j>` jumps to the next error with a float.
- `<leader>cr` renames across files. `<leader>cR` renames the file and updates imports.
- `:verbose map gd` points to `plugins/keymaps.lua`.

---

## 6. Git

Since I mostly review code written by my agent, this is the part I use most.

### 6.1 Signs and blame

[gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) with defaults.

- The statusline's diff counts (Step 2.4) come from gitsigns, so they update while typing.
  - Before this Step, lualine runs `git diff` itself and updates only on save.

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>gb` | Blames the line | |
| `<leader>gB` | Blames the buffer | |
| `<leader>go` | Opens the file as of the commit that last touched the line, in a new tab | Shows the context of an old change without leaving the editor. |
| `<leader>gs` | Stages the buffer, or unstages it if nothing is left to stage | |
| `<leader>gh` | Stages or unstages the hunk | |

#### Check

- Edit a tracked file: signs appear in the gutter.
- `<leader>gb` shows a blame float.
- `<leader>gh` on a hunk, then `git diff --cached` in the shell shows it staged. `<leader>gh` again unstages it.
- `<leader>go` opens a new tab with the old version.
- Edit a line without saving: the statusline's diff counts update.

### 6.2 Diff overlay

[mini.diff](https://github.com/nvim-mini/mini.diff) from a fork ([`craftzdog/mini.diff`](https://github.com/craftzdog/mini.diff/tree/feat/grouping), branch `feat/grouping`).

- The fork groups changes into whole hunks, the way `git diff` shows them.
- The fork is pinned to one commit by `lazy-lock.json`. It isn't upstreamed and lags upstream, so I never `:Lazy update` it blindly.
  - If it breaks, switch to upstream [`nvim-mini/mini.diff`](https://github.com/nvim-mini/mini.diff) and lose only the grouping.
- Its gutter signs are **off**. gitsigns owns the gutter.

| Keys | Action |
| --- | --- |
| `<leader>gd` | Toggles the overlay |
| `]c` / `[c` | Jump between hunks. In a diff-mode window (`:diffsplit`, codediff), they keep Neovim's built-in diff jump. |

#### Check

- Edit a tracked file, `<leader>gd`: deleted lines show inline above the changes. `<leader>gd` hides them.
- `]c` / `[c` move between hunks.
- In `:diffsplit`, `]c` jumps to the next diff block as usual.
- Only one set of signs in the gutter.

### 6.3 Diff view

[codediff.nvim](https://github.com/esmuellert/codediff.nvim) for side-by-side diffs and history. Used when my agent changes many files.

- Explorer: **tree** view, **50** columns wide, opens files as the cursor moves, shows +/- line stats.
- Compact mode: only changes plus **8** context lines, folds synced across panes.

| Keys | Action |
| --- | --- |
| `<leader>dv` | Toggles the diff view |
| `<leader>dh` | Shows the current file's history |
| `<leader>dH` | Shows the repo history |

#### Check

- Change two files, `<leader>dv`: an explorer tree lists both with +/- counts, and moving the cursor opens each side by side.
- `<leader>dv` closes it.
- `<leader>dh` lists the commits of the current file.

### 6.4 Lazygit

`sg` opens [lazygit](https://github.com/jesseduffield/lazygit) in a float through snacks.nvim, with the theme synced and the active border in the WarningMsg color.

Pressing `e` on a file closes lazygit and opens the file in the window it was launched from, through `$NVIM` and `nvim --server --remote`.

- Built on lazygit's own `nvim-remote` edit preset (which snacks already sets). Only the "back to the launching window" part is custom.
- `sg` remembers the current window.
- `e` quits lazygit, focuses that window with `--remote-send`, then opens the file, so the cursor ends up in the file.
- Not a new tab and not a nested Neovim. Outside Neovim, it just runs `nvim <file>`.
- The edit command is written in POSIX `sh` syntax.

Lazygit's own config lives in `~/.config/lazygit/config.yml`, outside the Neovim config. snacks.nvim loads it together with the synced theme. It holds:

- Diffs render with `delta --dark --paging=never`.
- Mouse events off, auto-fetch off.

#### Check

- `sg` opens lazygit in a float with catppuccin colors.
- Diffs in lazygit are rendered by delta.
- Select a file, `e`: lazygit closes and the file opens in the window I started from.
- From a plain shell, `lazygit` then `e` opens `nvim <file>`.

### 6.5 Links

- [gitlinker.nvim](https://github.com/linrongbin16/gitlinker.nvim): `:GitLink` copies a GitHub URL for the current line, or the selected range.

#### Check

- In a repo with a GitHub remote, `:GitLink`, paste in a browser: it opens the right line.
- Visual-select 3 lines, `:GitLink`: the URL has `#L<a>-L<b>`.

---

## 7. Agentic coding

Small helpers for passing context from Neovim to an agent.

### 7.1 Copy paths for agents

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>yf` | Copies the current file's path relative to cwd with `#L<line>` | e.g. `lua/skosh/config/options.lua#L12` |
| `<leader>yp` | Copies the absolute path the same way | |

- Both show the copied text in a notification.
  - Pasting the path into the agent's prompt points it at the exact line.

#### Check

- `<leader>yf` on line 12 of `options.lua`: notification shows `lua/skosh/config/options.lua#L12`, and `Cmd-V` in the agent pastes it.
- `<leader>yp` gives the absolute path.

### 7.2 Helper keymaps

| Keys | Action | Notes |
| --- | --- | --- |
| `<leader>yc` (visual) | Copies the selection as a Markdown code block, preceded by a `path:L<start>-L<end>` line | Path relative to cwd. Short language names (`tsx`, `jsx`, `ts`, `js`, `py`, `rb`). In the `<leader>y` group with the path keys; `<leader>c` in visual mode is "change without yanking" (Step 1.8). |
| `<leader>j` | Opens the project's `package.json` in a centered **80%** float. `q` or `Esc` closes it. | Notifies if there is none. |

Example of `<leader>yc` output:

````
lua/skosh/config/options.lua:L10-L12
```lua
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
```
````

#### Check

- Select 3 lines in `options.lua`, `<leader>yc`, paste in the agent: the path line and fenced block match the example.
- In visual mode, `<leader>c` changes the selection instantly, with no pause.
- In a JS project, `<leader>j` opens `package.json` in a float. `q` closes it.
- In this repo, `<leader>j` notifies that there's no `package.json`.
