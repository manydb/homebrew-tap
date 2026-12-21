class Manydb < Formula
  desc "Database client for the terminal and the browser, driven by tmux-style keys"
  homepage "https://github.com/manydb/engine"
  version "0.2.1"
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
      url "https://github.com/manydb/engine/releases/download/v0.2.1/manydb_0.2.1_darwin_arm64.tar.gz"
      sha256 "862eeeca8bc64bdedd81beb34a5d35e14ad55706279f5032c21ea492716634a8"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.1/manydb_0.2.1_darwin_amd64.tar.gz"
      sha256 "d3aa6c7028ecf2381eb4f2bce1536a630558c74e8a3e053bcee5126d5aca8f7a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/manydb/engine/releases/download/v0.2.1/manydb_0.2.1_linux_arm64.tar.gz"
      sha256 "4a66320bc32e55a7ad23cdeefab4229013ebc9d6ebd7bc66e20fb02f2054ab7c"
    end
    on_intel do
      url "https://github.com/manydb/engine/releases/download/v0.2.1/manydb_0.2.1_linux_amd64.tar.gz"
      sha256 "f193577701348ec9924d4afd932ff7647e473f77adb63b40702a48382aa85a17"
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
