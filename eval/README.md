# AI tool eval: the Rollcage software factory

A 30-day pilot readout, in the shape of Rollcage piece 14's
[PILOT.md](https://github.com/frankTurtle/rollcage/blob/main/pieces/14-ai-dev-tool-eval/PILOT.md),
for the one AI coding tool this repository runs: the Rollcage software factory (piece 15), a
Claude-driven agent that turns a labelled issue into a draft pull request.
[`ai-tool-eval.yml`](../.github/workflows/ai-tool-eval.yml) runs it on the first of each month, by
hand, and on any pull request that changes it or this folder.

## What it runs

1. Piece 03 reads this repository's GitHub history and computes the five delivery metrics for the
   30 days before day 0 and the days from day 0 (up to 30), with [`dora.yml`](dora.yml).
2. Piece 14 scores [`scorecard.csv`](scorecard.csv) with the piece's default weights and gates, and
   fetches every link in this folder.
3. The last step fails unless the report has a before and an after window, each with at least one
   deployment, and the scorecard was ranked. Its notice gives the ranking and the before and after
   numbers.

## Day 0

2026-12-06 (UTC). The factory workflows reached `main` that evening
([#28](https://github.com/frankTurtle/rollcage-example/pull/28)). The factory's first run was on
[issue #30](https://github.com/frankTurtle/rollcage-example/issues/30) and its first pull request
was [#36](https://github.com/frankTurtle/rollcage-example/pull/36), both the same day. Piece 03
splits at midnight, so the after window also holds two merges from that morning (#25 and #26),
made before the factory existed.

## Read this before the numbers

- The windows are short and the sample is small. The repository was created on 2026-11-25, so the
  before window holds about 11 days of activity. The after window holds the days since day 0. Expect
  most metrics to show "insufficient" (fewer than 5 data points), and treat any number that does
  appear as a count of a few events.
- This repository has one GitHub release, so a successful `ci` run on a push to `main` stands in for
  a deployment ([`dora.yml`](dora.yml)). The weekly report in `dora-weekly.yml` uses releases and is
  not changed.
- Neither factory pull request was merged. #36 and
  [#38](https://github.com/frankTurtle/rollcage-example/pull/38) were opened as drafts in a live
  trial and closed. So the factory wrote none of the changes counted in the after window. Much of the
  after window is the work of setting the factory up and fixing it.
- No control group. Any change between the windows can come from anything else that happened.
- Nothing here calls a model. Piece 03 and piece 14 are deterministic.

## Scores and evidence

Levels are piece 14's
[RUBRIC.md](https://github.com/frankTurtle/rollcage/blob/main/pieces/14-ai-dev-tool-eval/RUBRIC.md).
The rubric says missing evidence scores 0. This repository holds no reading of the model provider's
terms, so every criterion that depends on them scores 0 here. That is a gap in the evidence, not a
statement about the provider. Evidence read on 2026-12-14.

"No agent (baseline)" is this repository without the factory. An agent's data, admin, audit and
cost risks do not exist without an agent, so the baseline scores 3 on A1 to D3 by absence. It
scores 1 on E1 and E2 (nothing to compare), and 0 on E3 like the factory. It is a reference point:
what the factory must justify against, not a tool.

| ID  | Factory | Evidence for the factory's score                                                                                                                                                                                                                                                                                                          |
| --- | ------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A1  | 0       | Training use and retention are set by the model provider's terms. Not read or recorded here. This is a gate, so the factory is blocked until someone reads the terms and records them.                                                                                                                                                    |
| A2  | 0       | Hosting region and sub-processors: provider terms, not recorded here.                                                                                                                                                                                                                                                                     |
| A3  | 0       | The agent's read tools can read any file in the checkout and send it to the model. There is no path exclusion for reads ([tools.ts](https://github.com/frankTurtle/rollcage/blob/main/pieces/15-software-factory/src/tools.ts)). Outbound traffic is limited to an allowlist, which is a different control.                               |
| A4  | 1       | In transit only: the run job blocks all egress except port 443 to the listed hosts ([software-factory.yml](../.github/workflows/software-factory.yml), `harden-runner`). Encryption at rest is a provider fact, not recorded here.                                                                                                        |
| A5  | 1       | A run starts only when someone with write access applies the label, checked by the workflow, so starts are tied to individual GitHub accounts. The model is reached with one shared repository secret.                                                                                                                                    |
| B1  | 1       | One policy file per repository ([factory.yaml](../factory.yaml)) and two roles (write access to start, a maintainer to approve). Not organization-wide, so level 2 is not met.                                                                                                                                                            |
| B2  | 3       | Kill switch (`FACTORY_ENABLED`), budgets, protected paths that need approval, a fixed tool set with no shell, network, git or MCP tools, only the commands in `factory.yaml` checks, and an egress allowlist ([factory.yaml](../factory.yaml), [software-factory.yml](../.github/workflows/software-factory.yml)).                        |
| B3  | 1       | One provider. `factory.yaml` can pin a model id; this repository leaves it unset and uses the piece default. No published model list or change notice is recorded here.                                                                                                                                                                   |
| B4  | 1       | No seats. Removing someone's write access removes their ability to start runs; that is a manual step.                                                                                                                                                                                                                                     |
| C1  | 2       | Each run uploads its record and ledger as a workflow artifact, which the GitHub API can export, and posts a summary on the issue ([#35](https://github.com/frankTurtle/rollcage-example/issues/35)). Retention against a policy is not documented, so level 3 is not met.                                                                 |
| C2  | 3       | Tool calls in order, files changed, token usage, and approvals and declines with the person's login: [#37](https://github.com/frankTurtle/rollcage-example/issues/37) (approved), [#40](https://github.com/frankTurtle/rollcage-example/issues/40) (declined). Configuration changes are in git history, and `factory.yaml` is protected. |
| C3  | 0       | Records are tamper-evident (a resumed run checks the record's digest, and the receipt on #36 is a signed attestation), but artifact retention is not documented here, and level 1 needs it.                                                                                                                                               |
| D1  | 0       | Price is a provider fact, not recorded. Per-run caps exist (`maxTokens`, `maxToolCalls`, `wallClockMinutes` in [factory.yaml](../factory.yaml)), but level 2 also needs the price.                                                                                                                                                        |
| D2  | 0       | No cost estimate. Token use per run is recorded on each issue, not priced.                                                                                                                                                                                                                                                                |
| D3  | 0       | No factory change was merged, and spend is not measured in money, so cost per merged change is not measurable.                                                                                                                                                                                                                            |
| E1  | 1       | Too few samples to tell (see the run's notice). The workflow warns when both windows meet `min_samples` for throughput, which is the cue to re-score.                                                                                                                                                                                     |
| E2  | 1       | Too few samples to tell. Verification did block a bad change ([#39](https://github.com/frankTurtle/rollcage-example/issues/39)), and a budget halt stopped another ([#45](https://github.com/frankTurtle/rollcage-example/issues/45)); neither is a delivery metric.                                                                      |
| E3  | 0       | No developer survey or agreed task measure.                                                                                                                                                                                                                                                                                               |

## Result

On this evidence the factory scores 30.33 and is blocked by gate A1; the baseline scores 89.00.
By PILOT.md's decision rule that means stop at rule 1 until A1 has evidence, and rule 2 (enough
data) is not met either. The quickest changes that would move the score are reading and recording
the provider's terms (A1, A2, A4, D1) and setting `retention-days` on the factory's record
artifact (C3).
