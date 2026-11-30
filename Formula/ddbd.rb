# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.3"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.3/ddbd-0.4.3-macos-aarch64.tar.gz"
      sha256 "3a0a132e4a63c4e9204bdbcc3508e9a467e7872220160149be819778eca83a33"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.3/ddbd-0.4.3-macos-x86_64.tar.gz"
      sha256 "e7b6094ddcb2fb1103313323c56a22dae7f65f86a22b6024565ea648892b7ff3"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.3/ddbd-0.4.3-linux-aarch64.tar.gz"
      sha256 "b9b215244122e2eb9805c12a7ac248e07817674050c94550f9828d6051797d1c"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.3/ddbd-0.4.3-linux-x86_64.tar.gz"
      sha256 "201a670eaf586218192a367b6a09044dd591c353f8965e6140a1b00318f52638"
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
