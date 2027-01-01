class Fabrique < Formula
  desc "Local software factory that orchestrates tasks on Git repositories"
  homepage "https://github.com/nmasella/homebrew-lafabrique"
  version "0.0.0-dev.202701011029"
  license :cannot_represent

  on_macos do
    on_arm do
      url "https://raw.githubusercontent.com/nmasella/homebrew-lafabrique/main/bin/fabrique-darwin-arm64"
      sha256 "e112122d1f40dd7e4542d9df70f7981532cf02ae8f9a015b0667e88273b9db5f"
    end
    on_intel do
      url "https://raw.githubusercontent.com/nmasella/homebrew-lafabrique/main/bin/fabrique-darwin-amd64"
      sha256 "c832a56ca07d2dedcf3a3844c028aaf1fd4c6673580b3e892bf65beb987e8fdc"
    end
  end

  on_linux do
    on_arm do
      url "https://raw.githubusercontent.com/nmasella/homebrew-lafabrique/main/bin/fabrique-linux-arm64"
      sha256 "1bab4f93f1d5045b4131697e05b8bfc1a2f4fc33fc5f49ef9864c1606e4c65c3"
    end
    on_intel do
      url "https://raw.githubusercontent.com/nmasella/homebrew-lafabrique/main/bin/fabrique-linux-amd64"
      sha256 "6f63e240b1f7227eb212db4f7ef8b743049a49e599960624a21297f78c994607"
    end
  end

  def install
    bin.install Dir["fabrique-*"].first => "fabrique"
  end

  test do
    assert_match "fabrique", shell_output("#{bin}/fabrique version")
  end
end
