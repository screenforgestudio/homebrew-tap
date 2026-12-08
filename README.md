# ScreenForge Homebrew Tap

Official Homebrew tap for [ScreenForge](https://screenforge.studio), the open-source screen recorder and timeline editor.

```bash
brew install --cask screenforgestudio/tap/screenforge
```

Installing by the full name taps `screenforgestudio/tap` and trusts the cask. Homebrew 7 refuses to load casks from a tap you have not trusted, so after `brew tap screenforgestudio/tap` alone, run `brew trust screenforgestudio/tap` before `brew install --cask screenforge`.

In a `Brewfile`:

```ruby
cask "screenforgestudio/tap/screenforge"
```

## What it installs

| Cask | Platforms | Installs |
| --- | --- | --- |
| `screenforge` | macOS 14+ (Apple silicon), Linux x86_64 | `ScreenForge.app` on macOS, `screenforge` on Linux, and the command line tool (also the MCP server agents use) as `screenforge-cli` |

The cask installs the signed and notarized builds published at [dl.screenforge.studio](https://dl.screenforge.studio), the same files attached to each [GitHub release](https://github.com/screenforgestudio/screenforge/releases).

On Linux, ScreenForge needs glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40) and the desktop's GTK 3, ALSA, PipeWire and X11 libraries. If any are missing, the install stops and prints the `apt` or `dnf` command that adds them.

## Moving from `zot24/tap`

The cask used to live in `zot24/homebrew-tap`. That tap's `tap_migrations.json` now points `screenforge` here, so Homebrew sends an existing install to this tap and asks you to trust it the first time. To move in one step:

```bash
brew uninstall --cask screenforge
brew install --cask screenforgestudio/tap/screenforge
```

Your recordings and settings stay where they are.

## How updates land

- The [release workflow](https://github.com/screenforgestudio/screenforge/blob/main/.github/workflows/release.yml) in `screenforgestudio/screenforge` pushes the new version and its checksums here right after it publishes a build.
- `.github/workflows/autobump.yml` runs `brew bump` daily as a fallback. It reads the latest GitHub release through the cask's `livecheck` block and opens a pull request when the cask is behind.
- `.github/workflows/tests.yml` runs `brew test-bot` on every push and pull request: `brew style`, `brew audit`, and a real install and uninstall on macOS and on Ubuntu 24.04.

## Documentation

`brew help`, `man brew` or [Homebrew's documentation](https://docs.brew.sh).
