# speclang-header lines:10
id: "@specs/docs/releasing"
version: 1.0.0
layer: 5
project_level: Alpha
agent_support: agent_assisted
tags: [documentation, release, npm, publishing]
short: Release procedure and channel specification
target: docs/RELEASING.md
---

# Releasing Specification

This spec defines the release procedure for SpecLang: the npm publish channel
(`@dexdat/speclang` — the unscoped `speclang` name is third-party-owned), the
credentials each channel needs, and the credential-free rehearsal commands that
prove the release path end to end without publishing.

## Requirements

- The release procedure MUST be followable by a non-author maintainer.
- The rehearsal (`npm run release:rehearse`) MUST compute the version from
  `package.json`, build, pack, and print the artifact sha256, exiting nonzero on
  any failure, with no network publish and no credential.
- The publish-wire rehearsal (`npm run release:publish-dry-run`) MUST exercise
  `npm publish --dry-run` against the scoped name.
- Credential values MUST never appear in the repo; documents name the required
  credential and where it is configured, never its value.

## Source of Truth

The procedure itself lives in `docs/RELEASING.md` (this directory), which
references `docs/RELEASE-TAGS.md` and `docs/CHANGELOG.md`. The rehearsal script
is `scripts/release-rehearse.sh`, wired into `package.json` scripts
`release:rehearse` and `release:publish-dry-run`.
