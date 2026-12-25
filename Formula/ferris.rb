class Ferris < Formula
  desc "Local remote cache, RBE worker, BES, and web UI for Bazel"
  homepage "https://ferris.build"
  url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.0/ferrisbuild-4.5.0-darwin-arm64.tar.gz"
  sha256 "7869e42261814e0a241f1ef94f7e4990aeda36378d3ca95170ebb2a609723f3d"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.0/ferrisbuild-4.5.0-linux-arm64.tar.gz"
      sha256 "873db0fe99a75ba5b4c0bc469336e547a092b1aa5624ff9f1e8c70b5c6518e2a"
    end

    on_intel do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.0/ferrisbuild-4.5.0-linux-amd64.tar.gz"
      sha256 "f2ceecd10e68cb39d9894db98dcdfced4529f654e5e0596d705a04db1c3fe8cd"
    end
  end

  def install
    bin.install "ferris"
  end

  def caveats
    <<~EOS
      Start a local FerrisBuild server (127.0.0.1 only, no containers):
        ferris start

      Include a local execution worker (Seatbelt on macOS, rootless bwrap on Linux):
        ferris start --worker

      Or run cache + BES only (without --worker) as a background service:
        brew services start ferris
      (For local remote execution, use ferris start --worker instead.)

      When managed by brew services, stop it with:
        brew services stop ferris
      (ferris stop triggers an automatic restart while keep_alive is active.)

      Add --config=ferris, --config=ferris-bes, and --config=ferris-rbe to ~/.bazelrc:
        ferris env --write
    EOS
  end

  service do
    run [opt_bin/"ferris", "start", "--foreground"]
    keep_alive true
    log_path var/"log/ferris.log"
    error_log_path var/"log/ferris.log"
  end

  test do
    assert_match "ferris start", shell_output("#{bin}/ferris --help")
    out = shell_output("#{bin}/ferris env --dir #{testpath}/local")
    assert_match "build:ferris --remote_cache=grpc://127.0.0.1:9094", out
    assert_match "build:ferris-bes --bes_backend=grpc://127.0.0.1:9094", out
    assert_match "build:ferris-rbe --remote_executor=grpc://127.0.0.1:9094", out
  end
end
