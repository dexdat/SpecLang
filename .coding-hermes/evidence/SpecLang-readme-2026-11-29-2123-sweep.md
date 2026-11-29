# SpecLang readme-lane sweep — tick SpecLang-readme-2026-11-29-21-23-01

Frozen producer artifact for the README health sweep. Every command below was run in
`/home/kara/SpecLang` (canonical checkout) during this tick; outputs are copied verbatim.

## Identity / published tip

```
$ git rev-parse HEAD            -> ce4cad455c10c7d0c6e4b24f79c2e78bf2562d2f
$ git rev-parse origin/main     -> ce4cad455c10c7d0c6e4b24f79c2e78bf2562d2f
$ git ls-remote --symref origin HEAD -> ref: refs/heads/main	HEAD
$ git rev-list --count origin/main..HEAD ; HEAD..origin/main -> 0 ; 0
$ sha256sum README.md           -> c23e0401c1718c1f9f28d43f26dd30e2fb3151cc9a784261484342a301b46a49
$ git cat-file -p origin/main:README.md | sha256sum -> c23e0401 (same content digest)
$ git rev-parse origin/main:README.md -> 103e311a84fb19b23818a4cd13baecb6def08840 (blob id)
README: 893 lines, 43432 bytes
```

Worktree README digest == tip blob digest, so every README probe below is a published-tip probe.

## Arm results

| # | Arm | Command | rc | Result |
|---|-----|---------|----|--------|
| 1 | tip identity/parity | `git fetch; rev-parse HEAD origin/main; rev-list --count` | 0 | 0/0 parity; HEAD == origin/main |
| 2 | README content digest | `sha256sum README.md` vs `git cat-file -p origin/main:README.md \| sha256sum` | 0 | equal (c23e0401…) |
| 3 | doc-severity census | `readme-doc-severity-census.py --repo /home/kara/SpecLang` | 1 | 60 doc rows; pending 1 (DOC-026, a foreman-process row — not a reader-facing doc artifact); distribution P1=2 P2=1 P3=4 P4=48 P5=5. Duty discharged by census; no doc row below the ceiling except the process row. |
| 4 | structure census | `readme-structure-census.py README.md --cli-name speclang` | 0 | 15 H2, 0 contents bullets; census self-flags the NO-TOC lines as a parser artifact (README carries no TOC by design); 49 documented table rows, 49 distinct, 0 duplicated |
| 5 | link check | `readme-link-check.py /home/kara/SpecLang` | 0 | local_missing=0 external_non_200=0 |
| 6 | anchor check | `check-md-anchors.py README.md` | 0 | anchors_checked=5 broken=0 |
| 7 | Getting Started pointers | `git cat-file -e origin/main:<path>` | 0 | GETTING-STARTED.md, specs/000-bootstrap.md, specs/_index.md, specs/project.scl all EXIST |
| 8 | Documentation-section paths | `git cat-file -e origin/main:<path>` | 0 | docs/AGENT_DRIVER.md, docs/CONFIGURATION.md, docs/CASCADE_DEMO.md, specs/cascade-protocol.spec.md, specs/examples.spec.dir/hello-world.spec.md, .opencode/agents all EXIST |
| 9 | CLI vocabulary vs table | `grep .command(' bin/speclang` vs table first cells | 0 | installed {agent bootstrap build cascade check daemon downgrade expand generate history init maturity mcp new search start status stop upgrade validate} == documented set; only `help` is documented extra (commander built-in) |
| 10 | README-authoritative live graph | `python3 scripts/generate_index.py --graph` | 0 | "Found 498 spec files / Specs: 488 / References: 1385 / Missing refs: 0 (read-only: _index.json not written)" |
| 11 | README-authoritative validate | `python3 scripts/generate_index.py --validate` | 0 | green (README's "both reference checks are green" claim holds) |
| 12 | scripts census | `find scripts -maxdepth 1 -type l \| wc -l`; `find scripts -maxdepth 1 -type f \( -name '*.sh' -o -name '*.mjs' \) \| wc -l` | 0 | symlinks 33 (agrees with README) ; harnesses **12** (README:815 states 10) — finding 1 |
| 13 | footer date | `grep -n 'Last Updated' README.md`; `git log -4 --format='%h %cI %s' -- README.md` | 0 | footer "2026-11-18" vs README content commits 2026-11-20/11-24/11-25 (8a66aab8 last) — finding 2 |

## Freshness notes

- README hard counts were hardened by earlier sweeps to point at live commands (`npm test`,
  `generate_index.py --graph`, `check_compliance.py --report`) instead of quoted totals;
  remaining hard numbers are explicitly DATED and commit-attributed citations
  (2026-11-18 @ 1a2134ac, 2026-11-17 @ 6e69f3ae, 2026-11-25 count fix) — the honest class.
- Both findings are drift in DATED citations, re-measured at the published tip.

## Findings

1. **README-027 (P4)** — README.md:815: "33 symlinks and 10 harnesses at the 2026-11-25 census";
   live at ce4cad45: 33 symlinks, 12 harnesses (`check_home_paths.mjs` landed 2026-11-26 with
   the DOC-030 home-path gate; one further harness landed at/after the census). Recurrence of
   the DOC-12 hard-count class. Harness set: audit-dual-view-links.mjs, audit-evidence-runids.sh,
   audit-specdir-requires.mjs, check_home_paths.mjs, check-specdir-parity.mjs, gen-migrations.mjs,
   guard-build.sh, postinstall-lint-deps.sh, postinstall-ts-node.sh, reap-test-tmp.mjs,
   regenerate-specdir-layer.mjs, test.sh.
2. **README-028 (P5)** — README.md:891 "**Last Updated**: 2026-11-18" is stale: README content
   commits after that date: 76378c24 (11-20), a61a0c53 (11-24), 8a66aab8 (11-25). The body
   itself cites the 2026-11-25 count fix at :403, so the footer contradicts the page.

## Unverified arms (this fire)

- `./bin/speclang --help` iteration: BLOCKED by the session lifecycle guard (script scan budget);
  not retried per unattended-surface discipline. The CLI vocabulary arm was instead read from the
  commander declarations in bin/speclang source (arm 9).
- `npm test` (full suite): NOT run this fire (suite cost; prior dated transcript cited at
  evidence/readme-25-2026-11-18/transcript.md and remains the dated citation the README carries).
- Stranger install / fresh-HOME clone: NOT run this fire.
- Quick Start fenced-command walk: NOT walked this fire (bin/speclang execution unavailable after
  the guard block).

## Boundary

- Board was moving at tick start (sibling docs-lane fire on CLN-005, events 676/677); its closeout
  landed and pushed as 902c64e3 before this sweep's writes.
- Two untracked CLN-005 evidence artifacts written by the 2026-11-29 20:47 pm/perf fires are cited
  by the committed CLN-005 row note but were left unpublished by that closeout; this tick lands
  them with the README rows (cited artifact sha256 7515dd40… verified byte-identical before staging).
