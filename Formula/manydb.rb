class Manydb < Formula
  desc "Database client for the terminal and the browser, driven by tmux-style keys"
  homepage "https://github.com/manydb/engine"
  version "0.2.0"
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
      url "https://github.com/manydb/engine/releases/download/v0.2.0/manydb_0.2.0_darwin_arm64.tar.gz"
      sha256 "b9656e111e020506ac10cbee82ac6a293d77dcb181d3338ab2ffda8b5ad1b68e"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.0/manydb_0.2.0_darwin_amd64.tar.gz"
      sha256 "d3b83c66b5a22543bab04cb96e9e01f4f9c56b46a18d1c08694a4576a9cb405c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/manydb/engine/releases/download/v0.2.0/manydb_0.2.0_linux_arm64.tar.gz"
      sha256 "463ae5a7a3ba82485088296eff92cfe63d4ba93a76e4f75aa7774deebaf8aa09"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.0/manydb_0.2.0_linux_amd64.tar.gz"
      sha256 "b6e04a301962f15b9d749f743b7061761727fb41bb633f9e2d70a7dc1715f710"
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
