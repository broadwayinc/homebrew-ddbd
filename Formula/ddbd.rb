# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.2"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.2/ddbd-0.4.2-macos-aarch64.tar.gz"
      sha256 "c15e3b8f48aa6d8a37fa12db6391030427f0d5e21337624fb2c73c2988e259c4"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.2/ddbd-0.4.2-macos-x86_64.tar.gz"
      sha256 "87f02a4f7c280c80782a58a375a8a04ea303b634baf6b9a8ce08cde872cfb773"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.2/ddbd-0.4.2-linux-aarch64.tar.gz"
      sha256 "4e97cf7c94dba8e6281ef881d75ae38275e73e1b0b169cc952da39b6e007d2ab"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.2/ddbd-0.4.2-linux-x86_64.tar.gz"
      sha256 "f84f999bd2b2af148c451af0812f8d6cef58633c54b24dba04c4a69cfe74a097"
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
