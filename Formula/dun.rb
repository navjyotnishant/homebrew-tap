class Dun < Formula
  desc "Local-only git trailer standard for AI-attribution provenance"
  homepage "https://github.com/navjyotnishant/whodunit"
  version "0.9.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.0/dun_v0.9.0_darwin_arm64.tar.gz"
      sha256 "5e72981a61a4c8d5a0568d0eecd1d5be7724699b9ce3ae081ebdd07f03180765"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.0/dun_v0.9.0_darwin_amd64.tar.gz"
      sha256 "008a5887ca910c8df9466096c1522aec231ed64dece2e79bfce19371b893d1a8"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.0/dun_v0.9.0_linux_arm64.tar.gz"
      sha256 "e5867a6ecb40cfdae346407c0c42592ccec513d1669254700c3b3401c5cb2b20"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.0/dun_v0.9.0_linux_amd64.tar.gz"
      sha256 "6175fd4a78bfff5a297fbd9c2394110e22374e70d642ce2d558ebee9f6d00612"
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
