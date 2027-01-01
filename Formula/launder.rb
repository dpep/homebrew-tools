class Launder < Formula
  desc "Share logs safely"
  homepage "https://github.com/dpep/launder"
  url "https://github.com/dpep/launder/archive/refs/tags/v0.3.4.tar.gz"
  sha256 "ee5afbc1508b25838932f33ff0270cd2f31daf543e1c43fed8e124e53c056c6a"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"launder", "--completions", shells: [:bash, :zsh, :fish])
  end

  test do
    assert_match(/^launder \d+\.\d+\.\d+$/, shell_output("#{bin}/launder --version").strip)

    # zero-config: a home path collapses to ~ while the tail is preserved
    out = pipe_output("#{bin}/launder", "/Users/dpep/code/proj/src/db.rs:42\n")
    assert_equal "~/code/proj/src/db.rs:42", out.strip

    # secrets are always redacted, and never reappear in JSON output
    json = pipe_output("#{bin}/launder -j --with-originals", "ghp_AbCdEf0123456789\n")
    assert_match "<TOKEN_1>", json
    refute_match "ghp_AbCdEf0123456789", json

    assert_match "complete -F", shell_output("#{bin}/launder --completions bash")
  end
end
