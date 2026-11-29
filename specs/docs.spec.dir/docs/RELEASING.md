# RELEASING — SpecLang release procedure and channel decision

Status: active procedure (RELEASE-003). Audience: any maintainer, not just the original
author. Every step below is either runnable without credentials (rehearsal) or names the
exact credential needed for the real step.

Related: `docs/RELEASE-TAGS.md` (v0.1.0 / v1.0.0 tag-containment audit and supersession
record), `docs/CHANGELOG.md` (Keep-a-Changelog format), `package.json` (release identity).

## 1. Channel decision — the `speclang` npm name is owned by a third party

The unscoped npm name `speclang` is owned by an unrelated project and is **not ours**:

```
$ npm view speclang name version description maintainers
name = 'speclang'
version = '0.1.1'
description = '[link to source repository](https://github.com/Specific-Language/speclang)'
maintainers = 'speclang <speclangdev@gmail.com>'
```
(verified against registry.npmjs.org on 2026-11-29)

**Decision: SpecLang publishes to npm as the scoped package `@dexdat/speclang`.**

- The scope mirrors the project's GitHub org (`dexdat`, per `package.json`
  `repository.url`); the package name change is already applied in `package.json`.
- The CLI binary name stays `speclang` (`bin.speclang`); npm package scoping does not
  affect the installed command name.
- Registry check on 2026-11-29: `npm view @dexdat/speclang` returns E404 — the package
  name is not taken by anyone.
- Go-live prerequisite (owner action, needs an npm account): create/claim the npm org
  `dexdat` on npmjs.com. npm only allows publishing `@dexdat/*` from an org (or user)
  named `dexdat`. If that org name turns out to be taken when the owner claims it, the
  fallback decision is: pick the owner's alternative scope, then update BOTH
  `package.json` (`name`) and this document before any publish.
- Until the org is claimed and `NPM_TOKEN` is configured (Section 2), the npm channel is
  chosen-but-not-credentialed: rehearsal works everywhere; the actual `npm publish` does
  not work yet. Secondary channel for the interim: GitHub Releases on
  `dexdat/SpecLang` (forge channel, credentials in Section 2).

## 2. Credentials (names only — values are never committed)

| Channel | Credential | Where it goes |
|---|---|---|
| npm (`@dexdat/speclang`) | `NPM_TOKEN` — an npm automation/granular token with publish rights for the `dexdat` scope | CI secret, or `//registry.npmjs.org/:_authToken=${NPM_TOKEN}` in a local `~/.npmrc` |
| Forge (GitHub Releases on `dexdat/SpecLang`) | `GH_TOKEN` — a GitHub token with `contents: write` (classic `repo` scope covers it) | `gh auth login` locally, or CI secret |

Never paste a token into the repo, docs, or commit messages. The rehearsal commands in
Section 3 deliberately need NO credential.

## 3. Rehearsal (safe on any clone; no network publish, no credentials)

```
npm run release:rehearse
```

What it does (`scripts/release-rehearse.sh`):

1. Reads the release identity (`name`, `version`) from `package.json`.
2. Runs `npm run build`.
3. Packs the publish artifact with `npm pack` into a scratch dir (removed afterwards).
4. Prints one line with the computed version and the artifact sha256, e.g.
   `RELEASE_REHEARSAL_OK package=@dexdat/speclang version=1.0.0 artifact=dexdat-speclang-1.0.0.tgz sha256=<64 hex>`
5. Exits 0 on success, nonzero on any failure. Nothing is uploaded anywhere.

Publish-wire rehearsal (still no upload, no credential — `npm publish --dry-run` does
everything publish does except sending the tarball to the registry):

```
npm run release:publish-dry-run
```

Expected suffix on success: `RELEASE_PUBLISH_DRY_RUN_OK package=@dexdat/speclang version=...`.
This is the rehearsal to run before the first real publish; verified exit 0 on
2026-11-29 (RELEASE-003).

## 4. Release procedure (follow in order)

1. **Version + changelog.** Bump `version` in `package.json` and add a section to
   `docs/CHANGELOG.md` (Keep a Changelog format, semver).
2. **Rehearse.** `npm run release:rehearse` — must exit 0 and print the new version and
   sha256. Fix anything red before continuing.
3. **Rehearse the publish wire.** `npm run release:publish-dry-run` — must exit 0.
4. **Tag.** Cut an annotated tag `v<version>` on the main lineage and push it. Per
   `docs/RELEASE-TAGS.md`: the historical `v0.1.0`/`v1.0.0` tags are dangling on an
   unrelated lineage; the first main-lineage release tag supersedes both — cite that
   record in the release notes.
5. **Publish to npm** (first time only after the Section 1 go-live prerequisite):
   `npm publish` with `NPM_TOKEN` configured. The first publish of a scoped package must
   use `--access public`.
6. **Forge release.** Create the GitHub Release from the tag, as a draft first:
   `gh release create v<version> --draft --verify-tag --notes <file>`, review the draft,
   then publish the draft. Requires the `GH_TOKEN` credential from Section 2.
7. **Verify.** After publish: `npm view @dexdat/speclang version` shows the new version
   and a fresh clone installs it (`npm install @dexdat/speclang`).

## 5. Proven vs pending (honesty ledger, 2026-11-29)

Proven (run in this repo, exit codes recorded in the RELEASE-003 worker report):

- `npm run release:rehearse` exits 0, echoing version + artifact sha256.
- `npm run release:publish-dry-run` exits 0 against the scoped name without credentials.
- `@dexdat/speclang` is unclaimed in the registry (E404); `speclang` is confirmed
  third-party-owned.

Pending (owner actions, cannot be proven from a clone):

- npm org `dexdat` claim, `NPM_TOKEN` configuration, first real `npm publish`.
- First real main-lineage release tag and GitHub Release (forge channel credential
  exists on maintainer machines but no release has been cut).
