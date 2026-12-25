class Ferris < Formula
  desc "Local remote cache, Build Event Service, and web UI for Bazel"
  homepage "https://github.com/ferrisbuild/ferrisbuild"
  version "4.4.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.4.0/ferrisbuild-4.4.0-darwin-arm64.tar.gz"
      sha256 "83674f70d2d577fe39d7cac13937b38d280af217798953d337d849e3c56af865"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.4.0/ferrisbuild-4.4.0-linux-arm64.tar.gz"
      sha256 "f35d9ed7f0511361ec41afd380500312345911e328cba160746b65e57ff95934"
    end

    on_intel do
      url "https://github.com/ferrisbuild/ferrisbuild/releases/download/v4.4.0/ferrisbuild-4.4.0-linux-amd64.tar.gz"
      sha256 "a1cbca8dcc9523290ce19930e479a2c739702cf9b7450ef11b6424b694dfe46e"
    end
  end

  def install
    bin.install "ferris"
  end

  def caveats
    <<~EOS
      Start a local FerrisBuild server (127.0.0.1 only, no containers):
        ferris start

      Add --config=ferris and --config=ferris-bes to ~/.bazelrc:
        ferris env --write
    EOS
  end

  test do
    assert_match "ferris start", shell_output("#{bin}/ferris --help")
    out = shell_output("#{bin}/ferris env --dir #{testpath}/local")
    assert_match "build:ferris --remote_cache=grpc://127.0.0.1:9094", out
    assert_match "build:ferris-bes --bes_backend=grpc://127.0.0.1:9094", out
  end
end
