# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.5"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.5/ddbd-0.4.5-macos-aarch64.tar.gz"
      sha256 "df64d655fbef309918768abcec2482a7eb8e24def2f8f624f9a45fad68832b05"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.5/ddbd-0.4.5-macos-x86_64.tar.gz"
      sha256 "6423723df5b99e22b27c04baacf174e8268ad1fa0c2dc60d2730a151dfb32f3b"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.5/ddbd-0.4.5-linux-aarch64.tar.gz"
      sha256 "a09940045ed3c3c6738fd3cb24f2f5f2763b828ca91d9dd8f06da134bac3962a"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.5/ddbd-0.4.5-linux-x86_64.tar.gz"
      sha256 "460a35e31ac75fb9311bffb43ba152a19ac6c15a92f570af65677dd183a6d3d2"
    end
  end

  livecheck do
    url "https://cdn.broadwayinc.com/get/ddbd/latest"
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  def install
    bin.install "ddbd"
    prefix.install "LICENSE", "NOTICE", "THIRD-PARTY-NOTICES"
  end

  # A data folder for `brew services`, made once and kept across upgrades. It listens on this machine
  # only (127.0.0.1:7070, plain HTTP); its settings are in ddbd.toml.
  def post_install
    return if (var/"ddbd/ddbd.toml").exist?

    system bin/"ddbd", "init", "--data", var/"ddbd", "--bind", "127.0.0.1"
  end

  def caveats
    <<~EOS
      A data folder is set up at #{var}/ddbd, listening on 127.0.0.1:7070 (plain HTTP).
      Its settings are in #{var}/ddbd/ddbd.toml.

      Once it runs (brew services start ddbd), add the first user:
        ddbd admin --data #{var}/ddbd user add <name> --level 00
      To have ddbd commands find this folder without --data:
        export DDBD_DATA=#{var}/ddbd
    EOS
  end

  service do
    run [opt_bin/"ddbd", "start", "--data", var/"ddbd"]
    # started again after a crash, but not after `ddbd stop`
    keep_alive crashed: true
    working_dir var/"ddbd"
    log_path var/"log/ddbd.log"
    error_log_path var/"log/ddbd.log"
  end

  test do
    assert_equal "ddbd #{version}", shell_output("#{bin}/ddbd version").strip
    system bin/"ddbd", "init", "--data", testpath/"data", "--bind", "127.0.0.1"
    assert_path_exists testpath/"data/ddbd.toml"
  end
end
