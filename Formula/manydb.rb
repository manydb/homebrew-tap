class Manydb < Formula
  desc "Database client for the terminal and the browser, driven by tmux-style keys"
  homepage "https://github.com/manydb/engine"
  version "0.2.2"
  license :cannot_represent

  # `brew install --HEAD manydb/tap/manydb` builds the dev branch: `make web` downloads the web app
  # pinned in web.lock, then the binary embeds it.
  head do
    url "https://github.com/manydb/engine.git", branch: "dev"

    depends_on "go" => :build
  end

  # The release archives hold the binary (with the web app built in), the README and the man page.
  on_macos do
    on_arm do
      url "https://github.com/manydb/engine/releases/download/v0.2.2/manydb_0.2.2_darwin_arm64.tar.gz"
      sha256 "106a79b230760db20b2f2b53480fb489cec91ec84be4d4795e4dc3fe7bdece15"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.2/manydb_0.2.2_darwin_amd64.tar.gz"
      sha256 "b7a5c0bb9b936abc11edb22e68f1300b3a9b560f53ddc6b3083bc37eca357412"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/manydb/engine/releases/download/v0.2.2/manydb_0.2.2_linux_arm64.tar.gz"
      sha256 "6c2ed659fd1cef443fbfc77c243a2f52c1388f3c171fd581ec0dd2557ebf5ad9"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.2/manydb_0.2.2_linux_amd64.tar.gz"
      sha256 "2ba3610a2ebd45d0001563cf55cbd33e8cf351f141795e263c47f1145be6d3f3"
    end
  end

  def install
    if build.head?
      system "make", "web"
      system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}"), "."
    elsif File.exist?("manydb")
      bin.install "manydb"
    else
      # Releases up to 0.1.2 were published under the earlier name, webtuidb (kept for anyone pinning one).
      bin.install "webtuidb" => "manydb"
    end
    if File.exist?("man/manydb.1")
      man1.install "man/manydb.1"
    else
      man1.install "man/webtuidb.1" => "manydb.1"
    end
    generate_completions_from_executable(bin/"manydb", "-completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/manydb -version")
    assert_match "[global]", shell_output("#{bin}/manydb -keys")
  end
end
