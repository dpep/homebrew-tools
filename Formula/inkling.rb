class Inkling < Formula
  desc "Tells agents when a pull request, Jira issue or Slack message changes"
  homepage "https://github.com/dpep/inkling"
  url "https://github.com/dpep/inkling/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "84413fb82746bd6d5e5a8f45dfd303bad62fe999af5200affff6319f3d2bcd97"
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
      --state #{testpath}/state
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
