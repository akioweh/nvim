- This is currently used with `NVIM v0.13`.
- This is a LazyVim-based configuration.
- Yes, I have very non-standard keybinds
- This was initially iterated on a Windows machine so some settings are Windows & MSYS2 specific (but is now mainly used on Linux)
- Plugin git operations use SSH (targeted at GitHub's system) due to 1) better firewall circumvention 2) ease of using plugins with private repos.
  - You might have to use `local use_ssh = false` in [lua/config/lazy.lua:9](lua/config/lazy.lua) if you do not have SSH set up.
    (Or `lazy.nvim` will fail horribly on startup)
- I mostly do *not* use mason but rather system-wide LSP/tool installations.

Some me-specific things that you might want to change:

- keybinds ([lua/config/keymaps.lua](lua/config/keymaps.lua) as well as key mappings in various plugin configs)
- hardcoding of paths and my own username in `lazy`'s `dev` option in [lua/config/lazy.lua:41](lua/config/lazy.lua)

### todos

- [ ] ~migrate to blink v2~ (deferred until v2 is stable)
- [ ] increase LanguageTool quality: polish up new `lt-utils.nvim` plugin (the LanguageTool thing)
  - [ ] fix msg spam
  - [ ] replace `ltex-plus` (??)
    it uses a *lot* (as much as LanguageTool itself) of memory for idk why
- [ ] replace `typst-preview.nvim`: do our own (minimal) Typst preview plugin using `tinymist`'s native live-preview
- [ ] maximally reduce complexity, increase modernness, and favor nativeness
  - [ ] move off of LazyVim
  - [ ] ~move off of `lazy.nvim`~ (no replacement exists yet due to the goodness of compositional config feature)
    - [ ] maximally use plugins that self-lazy-load
- [ ] add stuff that enhance multicursor
