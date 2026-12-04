# Homebrew tap for Agents Bar

Agents Bar shows Claude Code, Codex, Hooch Code and Kimi Code sessions in the macOS menu bar.

Install SwiftBar, open it and select a plugins directory. Then install the plugin and register its hooks:

```sh
brew install --cask swiftbar
brew install alexey-krylov/agents-bar/agents-bar
agents-bar setup
agents-bar doctor
```

If you previously ran setup from an Agents Bar checkout, run that checkout's `bin/agents-bar teardown` before running the Homebrew copy's setup. Session history and preferences are preserved.

To upgrade, run `brew update` and `brew upgrade agents-bar`. To remove the plugin and its hook registrations:

```sh
agents-bar teardown
brew uninstall agents-bar
```
