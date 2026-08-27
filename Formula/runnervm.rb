class Runnervm < Formula
  desc "GitHub Actions runner orchestrator on Apple Virtualization.framework"
  homepage "https://github.com/andrejvysny/github-managed-runners"
  # No tag exists yet (docs/release.md in the source repo has the cut-a-release procedure).
  # Set both fields together whenever a version is actually released; a git-strategy formula
  # needs the tag's commit SHA, not a tarball sha256.
  url "https://github.com/andrejvysny/github-managed-runners.git",
      tag:      "v0.1.0",
      revision: "0000000000000000000000000000000000000000"
  # TODO: the source repo has no LICENSE file yet (only NOTICE, covering derived Tart code under
  # FSL-1.1-ALv2). Set this once a license is chosen -- `brew audit --strict` needs a real value.
  # license "TODO"

  depends_on "go" => :build              # cross-compiles the guest agent (CGO_ENABLED=0, no cgo)
  depends_on xcode: ["16.0", :build]     # full Xcode, not just CLT: Swift 6.1 + Virtualization
  depends_on arch: :arm64
  depends_on macos: :sequoia             # Package.swift: platforms: [.macOS(.v15)]

  def install
    system "swift", "build", "-c", "release",
           "--product", "runnerd", "--product", "runnerctl", "--product", "vmworker"

    libexec.install ".build/release/runnerd", ".build/release/vmworker"
    bin.install ".build/release/runnerctl"

    # Ad-hoc sign, same entitlement + method scripts/sign-dev.sh and scripts/install.sh use.
    # Ad-hoc is sufficient here: this entitlement needs no Apple provisioning, and the binary is
    # launched by launchd/CLI, not double-clicked through Gatekeeper's quarantine path.
    system "codesign", "--force", "--sign", "-",
           "--entitlements", "Resources/vmworker.entitlements", libexec/"vmworker"
    system "codesign", "--verify", "--strict", libexec/"vmworker"

    system "make", "-C", "GuestAgent", "build-linux"
    (pkgshare/"guest-agent/linux-arm64").install "GuestAgent/bin/linux-arm64/runnervm-guest-agent"
    pkgshare.install "GuestAgent/packaging/systemd" => "guest-agent/systemd"
    pkgshare.install "images/recipes" => "recipes"
    pkgshare.install "Resources"
    pkgshare.install "scripts"
  end

  def caveats
    <<~EOS
      brew installed the binaries only. Finishing host setup (dedicated service account,
      state directory, launchd job) needs root, which Homebrew formulae must never request —
      run it yourself:

        sudo #{opt_pkgshare}/scripts/install.sh --prebuilt-dir #{opt_prefix} \\
          --launchd agent --config /path/to/config.yaml

      See: https://github.com/andrejvysny/github-managed-runners/blob/master/docs/install.md
    EOS
  end

  test do
    system libexec/"vmworker", "probe", "--json"
    system bin/"runnerctl", "--help"
  end
end
