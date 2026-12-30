cask "autachi-vpn" do
  version "0.1.0"

  on_macos do
    sha256 "828e6965cb6e1f5ca3a9515719075ed09f3a9e00124272901f7ff255908de3e1"

    url "https://github.com/autachi-p2p/autachi-vpn/releases/download/v-#{version}/autachi-vpn-#{version}.pkg"

    pkg "autachi-vpn-#{version}.pkg"

    # The networks and keys in /Library/Application Support/autachi-vpn stay.
    uninstall launchctl: "com.autachi.vpn",
              quit:      "com.autachi.vpn.desktop",
              pkgutil:   "com.autachi.vpn.pkg"
  end
  on_linux do
    on_arm do
      sha256 "2ab7409afcb4dad37a4a822e63489e59a18bfd4af916c973ea9dd8ad17627e1c"

      url "https://github.com/autachi-p2p/autachi-vpn/releases/download/v-#{version}/autachi-vpn-#{version}-linux-aarch64.tar.gz"
    end
    on_intel do
      sha256 "18cdb6a980519744f58a4561267fc25c093daea5d4d9d474b6930d69788751e5"

      url "https://github.com/autachi-p2p/autachi-vpn/releases/download/v-#{version}/autachi-vpn-#{version}-linux-x86_64.tar.gz"
    end

    binary "bin/autachi-vpn"
    artifact "bin/autachi-vpn-desktop",
             target: "#{HOMEBREW_PREFIX}/bin/autachi-vpn-desktop"
    artifact "share/applications/com.autachi.vpn.desktop",
             target: "#{Dir.home}/.local/share/applications/com.autachi.vpn.desktop"
    artifact "share/icons/hicolor/256x256/apps/com.autachi.vpn.png",
             target: "#{Dir.home}/.local/share/icons/hicolor/256x256/apps/com.autachi.vpn.png"
    artifact "share/mime/packages/com.autachi.vpn.xml",
             target: "#{Dir.home}/.local/share/mime/packages/com.autachi.vpn.xml"

    # Desktops usually don't look for programs in Homebrew's folder.
    preflight_steps do
      inreplace "share/applications/com.autachi.vpn.desktop",
                "Exec=autachi-vpn-desktop",
                "Exec={{HOMEBREW_PREFIX}}/bin/autachi-vpn-desktop"
    end

    # Lets the desktop open .autachi-vpn files with the app. Not with ~ because a
    # step has a temporary home folder.
    postflight_steps do
      run "/bin/sh",
          args:           ["-c", "update-mime-database mime; update-desktop-database applications"],
          chdir:          "#{Dir.home}/.local/share",
          must_succeed:   false,
          print_stderr:   false,
          writable_paths: ["#{Dir.home}/.local/share/mime", "#{Dir.home}/.local/share/applications"]

      # Uninstalls first because `install` keeps a service that already exists, e.g.
      # one that was installed without Homebrew. Containers often have no systemd.
      run "/bin/sh",
          args:         ["-c", 'test ! -d /run/systemd/system || { "$0" uninstall && "$0" install; }',
                         "{{staged_path}}/bin/autachi-vpn"],
          sudo:         true,
          must_succeed: false
    end

    # Also runs before an upgrade. The networks and keys in /etc/autachi-vpn stay.
    uninstall script: {
      executable: "bin/autachi-vpn",
      args:       ["uninstall"],
      sudo:       true,
    }

    caveats <<~EOS
      The VPN runs as a service. If it didn't start, start it with:
        sudo #{HOMEBREW_PREFIX}/bin/autachi-vpn install
    EOS
  end

  name "Autachi VPN"
  desc "Peer-to-peer VPN"
  homepage "https://github.com/autachi-p2p/autachi-vpn"
end
