# Session variables and per-shell scope

This document records the different places Home Manager can set environment
variables, what scope each one has, and why this configuration picks the ones
it does. The goal is to avoid running into the "once-guard" trap again.

## Core principle: every shell only gets its own variables

This configuration follows one rule: **a shell — interactive or not — should
only ever see the session variables meant for that shell**, and should not
inherit another shell's settings because of how it was launched.

Example: zsh uses the `tokyo-night` theme and fish uses `gruvbox-rainbow`.
A zsh started from fish must therefore still use `tokyo-night`, rather than
inheriting fish's theme.

## Where Home Manager can put a variable

| Landing spot | Written to | Effective scope | Affected by once-guard |
| --- | --- | --- | --- |
| `home.sessionVariables` | `hm-session-vars.sh` / `.fish` | every Home Manager managed session | **yes** |
| `programs.zsh.sessionVariables` | `~/.config/zsh/.zshenv` | zsh | **yes** |
| `programs.zsh.initContent` | `~/.config/zsh/.zshrc` | interactive zsh only | no |
| `programs.zsh.envExtra` | `~/.config/zsh/.zshenv` | every zsh instance (interactive or not, login or not) | no |
| `programs.fish.shellInit` | `~/.config/fish/config.fish` | every fish instance | no |
| `programs.fish.interactiveShellInit` | `~/.config/fish/config.fish` (inside the `status is-interactive` block) | interactive fish only | no |
| `programs.starship.configPath` | — | decides which file the global `STARSHIP_CONFIG` points at | — |

## The trap: the once-guard is inherited through the environment

When Home Manager writes session variables it adds a "only source this once"
guard, and the guard variable itself is **exported**, so every child process
inherits it:

```
# Generated ~/.config/zsh/.zshenv (excerpt)
if [[ ! -o login ]]; then
  . ".../hm-session-vars.sh"            # the script has its own __HM_SESS_VARS_SOURCED guard
  if [[ -z "${__HM_ZSH_SESS_VARS_SOURCED-}" ]]; then
    export __HM_ZSH_SESS_VARS_SOURCED=1
  fi
fi
```

Consequences:

- **Nested shells think the variables were already set** and skip them,
  keeping whatever value they inherited from the parent process.
- The global default from `home.sessionVariables` therefore only applies to the
  **first** shell in a process tree.
- `programs.zsh.sessionVariables` adds an outer `! -o login` check on top, so a
  **login zsh** (`zsh -l`) never sets these variables at all.

Hence: **to guarantee that a shell always gets its own variable, use a landing
spot that has no guard and covers every instance** — `envExtra` for zsh,
`shellInit` for fish.

Note that `home.file.*.text` has type `types.lines` (multiple definitions are
concatenated line by line), so `envExtra` does **not** conflict with the
`.zshenv` content Home Manager writes itself; it is safely appended.

## What this configuration does

The starship theme differs per shell. The relevant settings live in three
files:

| File | Content |
| --- | --- |
| `home/cli/starship/default.nix` | `programs.starship.configPath` points at `~/.config/tokyo-night.toml`, so the global default is a theme that actually exists (the module's default `~/.config/starship.toml` is never generated) |
| `home/cli/shell/zsh.nix` | `programs.zsh.envExtra` unconditionally exports `STARSHIP_CONFIG=…/tokyo-night.toml` |
| `home/cli/shell/fish.nix` | `programs.fish.shellInit` unconditionally sets `STARSHIP_CONFIG=…/gruvbox-rainbow.toml` |

The theme presets themselves are managed by `home.file.".config"` in
`home/cli/starship/default.nix`.

Aliases follow the same idea: `commonAliases` in `home/cli/shell/aliases.nix` is
only injected into zsh and fish. **bash is deliberately kept minimal** — the
Home Manager bash module is not enabled, so bash receives no Home Manager
session variables at all and merely inherits the parent environment.

## One thing that cannot be avoided

`STARSHIP_CONFIG` inevitably escapes the scope of the shell it is set in:
starship is an external binary, and the fish prompt is really the
`starship prompt` **child process**, which can only read its configuration
through the environment.

So every process started from that shell inherits the value. What can be
controlled is whether the inherited value is the right one — not whether it is
passed down at all.

## Verification

Inside single quotes, `$` needs no escaping:

```
zsh -c 'echo $STARSHIP_CONFIG'                    # expect tokyo-night.toml
fish -c 'echo $STARSHIP_CONFIG'                   # expect gruvbox-rainbow.toml
zsh -l -c 'echo $STARSHIP_CONFIG'                 # expect tokyo-night.toml
fish -c 'zsh -c "echo \$STARSHIP_CONFIG"'         # expect tokyo-night.toml (nested zsh)
```

To see what Home Manager actually generated:

```
nix eval --raw .#homeConfigurations.rum.config.programs.zsh.envExtra
nix eval --raw .#homeConfigurations.rum.config.programs.fish.shellInit
nix eval --json .#homeConfigurations.rum.config.home.sessionVariables
```

To read a generated file, build it first and then cat the result:

```
nix build --no-link --impure --expr \
  '(builtins.getFlake "git+file:///home/rum/nixos-config").homeConfigurations.rum.config.home.file.".config/zsh/.zshenv".source'
```
