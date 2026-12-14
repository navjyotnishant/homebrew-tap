class Dun < Formula
  desc "Local-only git trailer standard for AI-attribution provenance"
  homepage "https://github.com/navjyotnishant/whodunit"
  version "0.9.2"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.2/dun_v0.9.2_darwin_arm64.tar.gz"
      sha256 "9d8b9f33fd4f3db288343cbf00c8c5c022d09aabedc6a2ce047190e25ce41b3f"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.2/dun_v0.9.2_darwin_amd64.tar.gz"
      sha256 "2043a55cef88a0cf2badbff888fbb1c2e7bfc33abac5eb7f225bb639c6c230ab"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.2/dun_v0.9.2_linux_arm64.tar.gz"
      sha256 "e6ddb11d584f1aada23bd0491adfdb1adb8ed50e4333b80e02109856621bfa14"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.2/dun_v0.9.2_linux_amd64.tar.gz"
      sha256 "227063bce785a1b5f5012219b2b5debe086c59e90fa2ade42f176e33dbf97f87"
    end
  end

  def install
    # The archive contains a plain `dun` (NAV-101). Before v0.3.0 it held
    # the versioned filename, which is why this used to rename per
    # platform - four lines that all resolve to the same thing now, and
    # that would each fail with "no such file" against a current archive.
    bin.install "dun"
  end

  # Hooks carry the version that wrote them, so a change to the hook
  # script's own shape does not reach a repository just because the binary
  # was upgraded (NAV-76). dun repairs a repository on the next command run
  # there, but a repository nobody visits stays stale indefinitely - and
  # stale hooks attribute less while looking like they are working.
  #
  # An earlier version of this formula claimed Homebrew has no post-install
  # hook. It does: post_install runs on install and on upgrade.
  #
  # The failure is swallowed deliberately. A repository that has moved, or
  # whose hooks directory is not writable, must not fail the upgrade -
  # ending up with stale hooks is a far better outcome than ending up with
  # no new binary. `dun repos update` prints what it did either way.
  def post_install
    system bin/"dun", "repos", "update"
  rescue StandardError
    opoo "could not refresh git hooks; run `dun repos update` when convenient"
  end

  test do
    assert_match "dun", shell_output("#{bin}/dun --help")
  end
end
