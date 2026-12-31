cask "autachi-vpn" do
  version "0.3.1"

  on_macos do
    sha256 "949ae88d6985a8b00f4e89b1b0c11f21be36f04bb2e55ed145e26594ec29c93f"

    url "https://github.com/autachi-p2p/autachi-vpn/releases/download/v-#{version}/autachi-vpn-#{version}.pkg"

    pkg "autachi-vpn-#{version}.pkg"

    # The networks and keys in /Library/Application Support/autachi-vpn stay.
    uninstall launchctl: "com.autachi.vpn",
              quit:      "com.autachi.vpn.desktop",
              pkgutil:   "com.autachi.vpn.pkg"
  end
  on_linux do
    on_arm do
      sha256 "a35452b45020c8ec0f6dcaca055ccdeda6d17ad57c7c4fbec3c1e4ec4ab634e7"

      url "https://github.com/autachi-p2p/autachi-vpn/releases/download/v-#{version}/autachi-vpn-#{version}-linux-aarch64.tar.gz"
    end
    on_intel do
      sha256 "a2624135fbcf664c8f3a18934365474c269361aecb2d106c7b2088f11034008b"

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
