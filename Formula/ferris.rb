class Ferris < Formula
  desc "Local remote cache, RBE worker, BES, and web UI for Bazel"
  homepage "https://ferris.build"
  url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.2/ferrisbuild-4.5.2-darwin-arm64.tar.gz"
  sha256 "ea049351cc7f297a36c5c1c0e1d48e869b2c825dc166e448757dc199da1e0934"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.2/ferrisbuild-4.5.2-linux-arm64.tar.gz"
      sha256 "55f65bdf2b2e79a8bcd0be3cc8ba0959e38fc1bd51309089cbb1c580d6136308"
    end

    on_intel do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.5.2/ferrisbuild-4.5.2-linux-amd64.tar.gz"
      sha256 "3feb63f8133f7de7a9030e5b9f1a9ab982c6ccdeff35a2756a623b16b9a566f9"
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
