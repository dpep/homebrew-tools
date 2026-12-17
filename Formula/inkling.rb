class Inkling < Formula
  desc "Tells agents when a pull request, Jira issue or Slack message changes"
  homepage "https://github.com/dpep/inkling"
  url "https://github.com/dpep/inkling/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "f7693833b8ab6d083aef399add9b5488c62e4d707f67dd1499a06fdec6d3b4e4"
  license "MIT"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match(/^inkling \d+\.\d+\.\d+$/, shell_output("#{bin}/inkling --version").strip)

    # Every path points into the sandbox, so nothing touches a real store.
    args = %W[
      --config #{testpath}/config.toml
      --state #{testpath}/state.json
      --watches #{testpath}/watches.json
      --log-dir #{testpath}/logs
    ]
    assert_match "watching nothing", shell_output("#{bin}/inkling #{args.join(" ")} watch")

    # A pull request link resolves to its canonical name; unwatching what was
    # never watched says so rather than failing.
    pr = "https://github.com/dpep/inkling/pull/1"
    assert_match "github.com/dpep/inkling#1: you aren't watching that",
                 shell_output("#{bin}/inkling #{args.join(" ")} unwatch #{pr}")
  end
end
