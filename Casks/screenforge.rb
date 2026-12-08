cask "screenforge" do
  version "0.1.72"
  sha256 arm:          "ba3868ea05b659c1963251a29ee9e0d977f8d21e0a8478c7088d1cfd0b770462",
         x86_64_linux: "8b6dd6e43e0c2b51285cf8e71f8ab4102415410e51daf71f2b70dde69b30e454"

  on_macos do
    url "https://dl.screenforge.studio/v#{version}/ScreenForge-#{version}.dmg"

    depends_on arch: :arm64
    depends_on macos: :sonoma

    app "ScreenForge.app"
    # `sf` is also the Salesforce CLI, so the command line tool goes on the PATH as screenforge-cli.
    binary "#{appdir}/ScreenForge.app/Contents/MacOS/sf", target: "screenforge-cli"

    # Recordings (Application Support/dev.screenforge.ScreenForge/Recordings) and the license key
    # (Application Support/ScreenForge/license.key) are the user's, so zap leaves them.
    zap trash: [
      "~/Library/Application Support/dev.screenforge.ScreenForge/music-favorites",
      "~/Library/Application Support/dev.screenforge.ScreenForge/music-library.json",
      "~/Library/Application Support/dev.screenforge.ScreenForge/my-voice-local",
      "~/Library/Application Support/dev.screenforge.ScreenForge/prefs.json",
      "~/Library/Application Support/dev.screenforge.ScreenForge/share-with-export",
      "~/Library/Application Support/ScreenForge/models",
      "~/Library/Caches/dev.screenforge.ScreenForge",
      "~/Library/HTTPStorages/dev.screenforge.app",
      "~/Library/Preferences/dev.screenforge.app.plist",
      "~/Library/Saved Application State/dev.screenforge.app.savedState",
    ]
  end
  on_linux do
    url "https://dl.screenforge.studio/v#{version}/ScreenForge-#{version}-linux-x86_64.tar.gz"

    depends_on arch: :x86_64

    binary "ScreenForge/screenforge"
    binary "ScreenForge/sf", target: "screenforge-cli"
    artifact "ScreenForge/screenforge.desktop",
             target: "~/.local/share/applications/screenforge.desktop"

    # The binaries need the desktop's GTK 3, ALSA, PipeWire and X11 libraries and load them with no RPATH,
    # and Homebrew does not set LD_LIBRARY_PATH, so formula dependencies would not help. When this system
    # lacks them, stop the install with the apt/dnf command instead of linking an app that cannot start.
    preflight_steps do
      run "/bin/sh", args: ["-c", <<~'SH', "screenforge-preflight", "{{staged_path}}/ScreenForge/screenforge"]
        bin="$1" fail="" missing="" apt="" dnf=""
        add() { case " $2 " in *" $1 "*) echo "$2" ;; *) echo "$2 $1" ;; esac; }

        glibc=$(/usr/bin/ldd --version 2>/dev/null | awk 'NR == 1 { print $NF }')
        major=${glibc%%.*} minor=${glibc#*.}
        minor=${minor%%[!0-9]*}
        case "$major.$minor" in
          [0-9]*.[0-9]*) [ "$major" -gt 2 ] || { [ "$major" -eq 2 ] && [ "$minor" -ge 39 ]; } || fail=1 ;;
          *) fail=1 glibc="" ;;
        esac
        if [ -n "$fail" ]; then
          echo "ScreenForge needs glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40)${glibc:+; this system has $glibc}." >&2
        fi

        if [ -x /usr/bin/ldd ] && [ -f "$bin" ]; then
          missing=$(/usr/bin/ldd "$bin" 2>/dev/null | awk '/=> not found/ { print $1 }')
        elif [ -x /sbin/ldconfig ]; then
          cache=$(/sbin/ldconfig -p 2>/dev/null)
          for so in libgtk-3.so.0 libasound.so.2 libpipewire-0.3.so.0 libXtst.so.6 libxkbcommon.so.0; do
            case "$cache" in *"$so "*) ;; *) missing="$missing $so" ;; esac
          done
        fi

        for so in $missing; do
          case "$so" in
            libgtk-3.so.0 | libgdk-3.so.0) apt=$(add libgtk-3-0t64 "$apt") dnf=$(add gtk3 "$dnf") ;;
            libasound.so.2) apt=$(add libasound2t64 "$apt") dnf=$(add alsa-lib "$dnf") ;;
            libpipewire-0.3.so.0) apt=$(add libpipewire-0.3-0t64 "$apt") dnf=$(add pipewire-libs "$dnf") ;;
            libXtst.so.6) apt=$(add libxtst6 "$apt") dnf=$(add libXtst "$dnf") ;;
            libxkbcommon.so.0) apt=$(add libxkbcommon0 "$apt") dnf=$(add libxkbcommon "$dnf") ;;
          esac
        done
        if [ -n "$missing" ]; then
          echo "ScreenForge cannot start without" $missing >&2
          if [ -n "$apt" ]; then printf 'On Debian or Ubuntu:\n  sudo apt install%s\n' "$apt" >&2; fi
          if [ -n "$dnf" ]; then printf 'On Fedora:\n  sudo dnf install%s\n' "$dnf" >&2; fi
          fail=1
        fi

        [ -z "$fail" ]
      SH

      # Desktop sessions often lack Homebrew's bin on PATH, so the menu entry runs and shows the staged files.
      # A changed upstream entry keeps its own Exec and Icon instead of failing the install.
      inreplace "ScreenForge/screenforge.desktop", "Exec=screenforge ",
                "Exec={{staged_path}}/ScreenForge/screenforge ", audit_result: false
      inreplace "ScreenForge/screenforge.desktop", "Icon=screenforge",
                "Icon={{staged_path}}/ScreenForge/screenforge.png", audit_result: false
    end

    # Recordings (~/.local/share/screenforge/Recordings) are the user's, so zap leaves them.
    zap trash: [
      "~/.cache/screenforge",
      "~/.config/screenforge",
      "~/.local/share/screenforge/models",
      "~/.local/share/screenforge/music-favorites",
      "~/.local/share/screenforge/music-library.json",
      "~/.local/share/screenforge/my-voice-local",
      "~/.local/state/screenforge",
    ]

    # Printed by `brew info` when this machine lacks something the binaries load. When ldconfig cannot be
    # read, every requirement is listed.
    caveats do
      packages = {
        "libgtk-3.so.0"        => "libgtk-3-0t64",
        "libasound.so.2"       => "libasound2t64",
        "libpipewire-0.3.so.0" => "libpipewire-0.3-0t64",
        "libXtst.so.6"         => "libxtst6",
        "libxkbcommon.so.0"    => "libxkbcommon0",
      }
      glibc = ::Utils.popen_read("/usr/bin/ldd", "--version")[/ (\d+\.\d+)$/, 1] if File.executable?("/usr/bin/ldd")
      cache = File.executable?("/sbin/ldconfig") ? ::Utils.popen_read("/sbin/ldconfig", "-p") : ""
      cache = cache.scan(/^\s*(\S+) \(/).flatten
      missing = packages.except(*cache)
      old_glibc = glibc.nil? || Version.new(glibc) < "2.39"

      lines = []
      if old_glibc
        found = glibc ? "; this system has #{glibc}, so it will not start" : ""
        lines << "ScreenForge needs glibc 2.39 or newer (Ubuntu 24.04, Debian 13, Fedora 40)#{found}."
      end
      if missing.any?
        lines << if cache.empty?
          "ScreenForge needs the desktop's GTK 3, ALSA, PipeWire and X11 libraries."
        else
          "ScreenForge cannot find #{missing.keys.join(", ")}."
        end
        lines << "On Debian or Ubuntu:"
        lines << "  sudo apt install #{missing.values.join(" ")}"
      end
      lines.join("\n") if lines.any?
    end
  end

  name "ScreenForge"
  desc "Screen recorder and timeline editor"
  homepage "https://screenforge.studio/"

  livecheck do
    url "https://github.com/screenforgestudio/screenforge"
    strategy :github_latest
  end
end
