# AGENTS.md

This file provides guidance to AI coding agents (Claude Code, GitHub Copilot, Codex, ...) when working with code in this repository.

## Purpose

This repo stores dotfiles and setup scripts for bootstrapping new machines on Ubuntu (Linux) and macOS. It is not a software project — there are no tests, builds, or linting pipelines.

## Key Commands

```bash
make help                        # Show all available make targets
make apply-configurations        # Copy configs from repo → home directory (OS-aware)
make copy-configurations-to-git  # Copy configs from home directory → repo (strips name/email from .gitconfig)
make install-software            # Run the OS-appropriate install script
```

## Architecture

The repo has two concerns:

1. **Config files** (`configs/`) — dotfiles for zsh, bash, vim, tmux, git, prettier, asdf, and the oh-my-zsh theme. Tmux status scripts are split by OS: `configs/tmux/linux/` and `configs/tmux/macos/`. AI agent settings live in subdirectories:
   - `configs/claude/` — Claude Code `settings.json` (→ `~/.claude/`)
   - `configs/copilot/` — GitHub Copilot hooks, instructions and helper script (→ `~/.copilot/`)

   VS Code settings are deliberately not managed here (see README).

2. **Install/helper scripts** (`helper_scripts/`) — one install script per OS. They install packages and asdf (a single binary since v0.16; `.zshrc` only adds its shims to the PATH), clone plugin managers (Vundle for vim, tpm for tmux) if missing, install oh-my-zsh unattended if missing, then call `make apply-configurations` at the end. They are safe to re-run.
`dmenu/` contains Linux-only scripts deployed to `~/.local/bin` and `/usr/bin/dmenu_run`.

The Makefile uses `$(shell uname -s)` to branch between `Linux` and `Darwin` for OS-specific file placements.

## Style Guide

In Markdown files, write one sentence per line.

## Workflow

- To update a config: edit the file in `configs/`, then run `make apply-configurations` on the target machine.
- To capture changes made directly on a machine: run `make copy-configurations-to-git`, then commit.
- The `.gitconfig` copy drops the `[user]` and `[includeIf]` sections via `awk` to avoid committing personal identity; `apply-configurations` keeps any existing `[includeIf]` sections in `~/.gitconfig`.
