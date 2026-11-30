# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.1"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.1/ddbd-0.4.1-macos-aarch64.tar.gz"
      sha256 "1254c4fe1ef686fb092be5855c4f46fd2662657f7e9e463e221d7c1ea12a16f2"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.1/ddbd-0.4.1-macos-x86_64.tar.gz"
      sha256 "be0a868eefd3afced4f43dfabb5bda6139ac8549b60612af68252e44221534be"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.1/ddbd-0.4.1-linux-aarch64.tar.gz"
      sha256 "72252c8fcbcd91d7b125a97b505e059dce20d20d90eef94f2777ad5054b0648f"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.1/ddbd-0.4.1-linux-x86_64.tar.gz"
      sha256 "73f4215a64c21beb4bbda5d789b93f2a512249695a01bb91af73bb2a2ecd0dfe"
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
