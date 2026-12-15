class Dun < Formula
  desc "Local-only git trailer standard for AI-attribution provenance"
  homepage "https://github.com/navjyotnishant/whodunit"
  version "0.9.3"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.3/dun_v0.9.3_darwin_arm64.tar.gz"
      sha256 "1659e21298884ec795639747f7122d11b8463b2ef2804fa05f7d2f6254fca685"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.3/dun_v0.9.3_darwin_amd64.tar.gz"
      sha256 "55e6004fd1cdfc0749238511b8f0753f6d9644e4a9a1c836dd9cb663b0ab83db"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.3/dun_v0.9.3_linux_arm64.tar.gz"
      sha256 "d9ce8bb46101b8fe37806b3520718ea30b2677e8fb1c0222cd8654de5b40343d"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.9.3/dun_v0.9.3_linux_amd64.tar.gz"
      sha256 "7440ba2c1f5def65a624df1bf667870201f19de1c09c0824358b0ab19900bac1"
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
