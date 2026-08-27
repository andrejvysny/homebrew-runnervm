# homebrew-runnervm

Homebrew tap for [RunnerVM](https://github.com/andrejvysny/github-managed-runners), a GitHub
Actions runner orchestrator on Apple's Virtualization.framework.

```sh
brew install andrejvysny/runnervm/runnervm
```

This builds `runnerd`/`runnerctl`/`vmworker` and the Linux guest agent from source and ad-hoc
signs `vmworker` with the virtualization entitlement. It does not perform host setup (dedicated
service account, state directory, launchd job) — Homebrew formulae must never call `sudo`. Run the
one command `brew` prints in its caveats (also in
[`docs/install.md`](https://github.com/andrejvysny/github-managed-runners/blob/master/docs/install.md#installing-via-homebrew))
to finish.

Requires Apple Silicon, macOS 15 (Sequoia) or later, and full Xcode (not just the Command Line
Tools) — Virtualization.framework entitlements and the Swift 6.1 toolchain need it.

Release procedure: see
[`docs/release.md`](https://github.com/andrejvysny/github-managed-runners/blob/master/docs/release.md)
in the main repo.
