class Dun < Formula
  desc "Local-only git trailer standard for AI-attribution provenance"
  homepage "https://github.com/navjyotnishant/whodunit"
  version "0.9.1"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.1/dun_v0.9.1_darwin_arm64.tar.gz"
      sha256 "91509bd33fda2886d0920591b6cd3444acccb5a698f9e9f935e8c8c8c7370c0e"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.1/dun_v0.9.1_darwin_amd64.tar.gz"
      sha256 "90325690acec1f0a7f5e411473968a2f5931a020698cb247e2b5cc8cea7bc0b3"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.1/dun_v0.9.1_linux_arm64.tar.gz"
      sha256 "c2a88d9f8bf214c0237ed3f5907a3980b41de40a36bdcd4adc169b24a0c7e25c"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.1/dun_v0.9.1_linux_amd64.tar.gz"
      sha256 "034f2ded6e85f6fbe3fdd5a7a64fe48562d218f6407cd5a70b77b8a609df99db"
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
