class Ferris < Formula
  desc "Local remote cache, RBE worker, BES, and web UI for Bazel"
  homepage "https://ferris.build"
  url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.1/ferrisbuild-4.5.1-darwin-arm64.tar.gz"
  sha256 "2722d1246c6355dc9e87a5e55c204224dd6e90948505e7bcc0b77e4e61a3f85e"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.1/ferrisbuild-4.5.1-linux-arm64.tar.gz"
      sha256 "a15bc297c142fbfd39e98da3d964b8cf7a619c09417a68bbcd453768bba2e137"
    end

    on_intel do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.1/ferrisbuild-4.5.1-linux-amd64.tar.gz"
      sha256 "6034032cf606c063f335fe0e01680b5a2de8fa728a54e794da6082d76eda61ee"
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
