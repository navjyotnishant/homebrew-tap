class Dun < Formula
  desc "Local-only git trailer standard for AI-attribution provenance"
  homepage "https://github.com/navjyotnishant/whodunit"
  version "0.10.0"
  license "Apache-2.0"

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.10.0/dun_v0.10.0_darwin_arm64.tar.gz"
      sha256 "aa584b1d25d24c8c044abd4c2bde79591f7103f3729f2e0af0d2e72d210d788f"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.10.0/dun_v0.10.0_darwin_amd64.tar.gz"
      sha256 "49e87da76e9be2bb8010c3b9d6a531378a6e3c60a77763988253257949490e7a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.10.0/dun_v0.10.0_linux_arm64.tar.gz"
      sha256 "4b92639500f4b4986dc517669ad3a5700691b7492b333d27b26c95a6037ca5ba"
    else
      url "https://github.com/navjyotnishant/whodunit/releases/download/v0.10.0/dun_v0.10.0_linux_amd64.tar.gz"
      sha256 "0b8957f5bb8ced871461311477e049e4cd24ce40a64ffcd519dbde863eed66f1"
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
