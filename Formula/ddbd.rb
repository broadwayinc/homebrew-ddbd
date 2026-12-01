# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.4"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.4/ddbd-0.4.4-macos-aarch64.tar.gz"
      sha256 "a1ff5a23a46f4fadc839406ad956116c992031daa8e7c16c308045044c678cc1"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.4/ddbd-0.4.4-macos-x86_64.tar.gz"
      sha256 "d023c3d68182bd29f12fb4c9c28b206c073c4d787505f24c781e3c87e2525730"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.4/ddbd-0.4.4-linux-aarch64.tar.gz"
      sha256 "8109407176fe5886877d2aaa1b63596c4d3b657d22868f523c03ec960f81b863"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.4/ddbd-0.4.4-linux-x86_64.tar.gz"
      sha256 "0f553ae8917215d63b1fed76c765a47735be6776a22abd4bcb9395f1b75b644e"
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
