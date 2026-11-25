# Written by tools/formula.sh in the DDBD repository for each release; change that script, not this file.
class Ddbd < Formula
  desc "Lightweight schemaless record database server"
  homepage "https://ddbd.skapi.com"
  version "0.4.0"
  license "Apache-2.0"

  on_macos do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.0/ddbd-0.4.0-macos-aarch64.tar.gz"
      sha256 "b918ed850956797b6d35e600d0733e62ff4f563c978ce6f20b6419d76135d08b"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.0/ddbd-0.4.0-macos-x86_64.tar.gz"
      sha256 "df4615376c3218eb02df950022e20928665a4fa7796012d906580f9b0c7da331"
    end
  end

  on_linux do
    on_arm do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.0/ddbd-0.4.0-linux-aarch64.tar.gz"
      sha256 "343e41f24a0a916506fa46eb4d0409a164823a29f35c1394cf369a45ee45b91f"
    end
    on_intel do
      url "https://cdn.broadwayinc.com/get/ddbd/0.4.0/ddbd-0.4.0-linux-x86_64.tar.gz"
      sha256 "03990128ca2f859e8cf1230b7eb303dc0625e8a33139389288654c24f9165f0e"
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
