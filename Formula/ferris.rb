class Ferris < Formula
  desc "Local remote cache, RBE worker, BES, and web UI for Bazel"
  homepage "https://ferris.build"
  url "https://github.com/ferrisbuild/releases/releases/download/v5.0.0/ferrisbuild-5.0.0-darwin-arm64.tar.gz"
  sha256 "38c67b2284ca87a3cfa9e0db41a1288750178be9cb83870ece6d22c32c10a169"
  license all_of: ["MIT", "Apache-2.0"]

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    on_arm do
      url "https://github.com/ferrisbuild/releases/releases/download/v5.0.0/ferrisbuild-5.0.0-linux-arm64.tar.gz"
      sha256 "600f25b477ade892367cc0a8fb39482d198cb970a83e746701e7c6360f4c5ac5"
    end

    on_intel do
      url "https://github.com/ferrisbuild/releases/releases/download/v5.0.0/ferrisbuild-5.0.0-linux-amd64.tar.gz"
      sha256 "23e8acff8987a215089e00fcd7651ed51fec700011735fcd86bce9419500cc03"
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
