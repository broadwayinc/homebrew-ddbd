# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.6"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.6/ddbd-0.4.6-macos-aarch64.tar.gz"
      sha256 "a924b5b95364238df5b5d1341ca1b69eb45086f6a90701b6966bfa016d02f781"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.6/ddbd-0.4.6-macos-x86_64.tar.gz"
      sha256 "e1e1f16cfc140628ed33c385a6c407a863b07ce056baaf58e17ef84d9ed3f716"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.6/ddbd-0.4.6-linux-aarch64.tar.gz"
      sha256 "d4cb61ff64e1856584aa1847792b5c76d804dc4a98c3f2d1a97342b50716a8fa"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.6/ddbd-0.4.6-linux-x86_64.tar.gz"
      sha256 "9c8ca6e55183bef08f8d3b8b794a6a7fa5b12417458f2583ffdee54917923a87"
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
