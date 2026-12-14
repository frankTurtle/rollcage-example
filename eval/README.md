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
   fetches every link in this folder, so every evidence URL below is checked live on each run.
3. The last step fails unless the report has a before and an after window, each with at least one
   deployment, and the factory was scored. Its notice gives the score, the gate result and the
   before and after numbers.

## Day 0

2026-12-06 (UTC). The factory workflows reached `main` that evening
([#28](https://github.com/frankTurtle/rollcage-example/pull/28)). The factory's first run was on
[issue #30](https://github.com/frankTurtle/rollcage-example/issues/30) and its first pull request
was [#36](https://github.com/frankTurtle/rollcage-example/pull/36), both the same day. Piece 03
splits at midnight, so the after window also holds two merges from that morning (#25 and #26),
made before the factory existed.

## Read this before the numbers

- **No factory-written change has ever merged here.** The factory opened two draft pull requests,
  [#36](https://github.com/frankTurtle/rollcage-example/pull/36) and
  [#38](https://github.com/frankTurtle/rollcage-example/pull/38), in the live trial on 2026-12-06.
  Both were closed unmerged at 00:14 UTC on 2026-12-07, when the trial ended. Checked again on
  2026-12-14: no commit from the factory's `factory/*` branches is in `main` or `develop`, no other
  factory pull request exists, and no factory run has happened since 2026-12-07. So the factory
  wrote none of the changes counted in the after window. Most of the after window is the work of
  setting the factory up, fixing it, and wiring other pieces.
- The windows are short and the sample is small. The repository was created on 2026-11-25, so the
  before window holds about 11 days of activity. Expect most metrics to show "insufficient" (fewer
  than 5 data points), and treat any number that does appear as a count of a few events.
- This repository has one GitHub release, so a successful `ci` run on a push to `main` stands in for
  a deployment ([`dora.yml`](dora.yml)). The weekly report in `dora-weekly.yml` uses releases and is
  not changed.
- No control group. Any change between the windows can come from anything else that happened.
- Nothing here calls a model. Piece 03 and piece 14 are deterministic.

## Why there is no baseline column

An earlier version of this scorecard had a second column, "No agent (baseline)", that scored 3 on
every data, admin, audit and cost criterion because those risks do not exist without an agent. That
is not evidence: the rubric scores a tool from its documents and tests, and "no tool" has none. It
also made the comparison meaningless, because a column of 3s by definition outranks any real tool.

So the scorecard has one column. The factory is judged against the rubric's levels and its two
gates (A1 training use and retention, C1 audit export), which is what PILOT.md's decision rule
asks first. Whether the factory is worth it compared with not using it is the job of the delivery
numbers (E1 and E2), not of an invented row.

## Sources and how they were read

Levels are piece 14's
[RUBRIC.md](https://github.com/frankTurtle/rollcage/blob/main/pieces/14-ai-dev-tool-eval/RUBRIC.md).
Missing evidence scores 0. All sources were read on 2026-12-14. The factory sources are this
repository (its workflows, `factory.yaml`, and the issues and pull requests of the live trial) and
the Rollcage piece 15 code at the tag this repository pins,
[v0.10.0](https://github.com/frankTurtle/rollcage/tree/v0.10.0/pieces/15-software-factory). The
factory calls the Anthropic API with this repository's API key under Anthropic's Commercial Terms,
with the piece default model `claude-sonnet-5-5` (`factory.yaml` sets no model). The provider
pages, and the exact statements used from them:

- [Commercial Terms of Service](https://www.anthropic.com/legal/commercial-terms), effective
  Jun 17, 2025. They "govern Customer's use of Anthropic API keys". Section B: "Anthropic may not
  train models on Customer Content from Services." Section C: data "will be processed in accordance
  with the Anthropic Data Processing Addendum ("DPA"), which is incorporated into these Terms by
  reference."
- [Data Processing Addendum](https://www.anthropic.com/legal/data-processing-addendum), effective
  Feb 24, 2025. Schedule 2, E: "a minimum of AES-256 for data at rest, and TLS1.2+ for data in
  transit over public networks." C.3: "Anthropic will provide Customer reasonable notice of the new
  Subprocessor prior to giving the Subprocessor access to Customer Personal Data", and the customer
  may object within fifteen days. Schedule 4: "Anthropic's list of subprocessors is available at
  https://www.anthropic.com/subprocessors."
- [Is my data used for model training?](https://privacy.claude.com/en/articles/7996868-is-my-data-used-for-model-training)
  (Privacy Center): "By default, we will not use your inputs or outputs from our commercial
  products", with the Anthropic API named as one; the exception is feedback or bug reports you
  choose to send.
- [How long do you store my organization's data?](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data)
  (Privacy Center): "we automatically delete inputs and outputs on our backend within 30 days of
  receipt or generation", except inputs and outputs flagged as Usage Policy violations, kept "for up
  to 2 years".
- [API and data retention](https://platform.claude.com/docs/en/build-with-claude/api-and-data-retention)
  (platform docs): "Retained data is never used for model training without your express
  permission." Zero data retention is arranged per organization through sales; this repository's
  organization records no such arrangement, so the standard 30-day policy above applies.
- [Where are your servers located?](https://privacy.claude.com/en/articles/7996890-where-are-your-servers-located-do-you-host-your-models-on-eu-servers)
  (Privacy Center): "Note that data is stored in the US." and "To receive proactive updates of where
  we or our Subprocessors operate, please subscribe to our Trust Center News Feed."
- [Pricing](https://platform.claude.com/docs/en/about-claude/pricing): Claude Sonnet 5.5 costs $2
  per million input tokens and $10 per million output tokens.
- [Rate limits](https://platform.claude.com/docs/en/api/rate-limits): "You can also set your own
  spend limit below your tier's cap to control costs", as an organization or workspace monthly
  spend limit in the Claude Console. The page describes no spend alerts.
- [Models overview](https://platform.claude.com/docs/en/about-claude/models/overview) lists the
  model IDs, and [Model deprecations](https://platform.claude.com/docs/en/about-claude/model-deprecations)
  says: "For publicly released models, Anthropic gives at least 60 days' notice before retirement."
  The overview labels `claude-sonnet-5-5` a "Claude API alias".
- GitHub, where the factory's records live:
  [artifact and log retention](https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization)
  says artifacts and logs "are retained for 90 days before they are automatically deleted", and for
  public repositories the period can be set "between 1 day or 90 days".

Two limits of this reading. The subprocessor list itself
([trust.anthropic.com/subprocessors](https://trust.anthropic.com/subprocessors)) renders in the
browser and could not be read as text, so its contents are not used. And these are the provider's
own statements; nothing here tested them.

## Scores and evidence

One evidence link per score: the source the level rests on. Total: **48.33 of 100, not blocked**.

| ID  | Score | Evidence                                                                                                                                                                                         | Why this level, and not the next                                                                                                                                                                                                                                                                                                               |
| --- | ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A1  | 2     | [Retention, Privacy Center](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data)                                                                         | The Commercial Terms forbid training on Customer Content, and the commercial retention policy gives 30 days (2 years if flagged) for the API this repository uses. Not 3: no admin control to shorten API retention or delete stored prompts is documented for this plan; zero data retention needs a sales arrangement this repository lacks. |
| A2  | 2     | [Where are your servers located?](https://privacy.claude.com/en/articles/7996890-where-are-your-servers-located-do-you-host-your-models-on-eu-servers)                                           | Storage region (US) is stated, and the DPA names where the subprocessor list is published. Not 3, although the DPA is part of the Commercial Terms and a change feed exists: the list itself could not be read on the date read, so it is not claimed as reviewed.                                                                             |
| A3  | 0     | [workspace.ts](https://github.com/frankTurtle/rollcage/blob/v0.10.0/pieces/15-software-factory/src/workspace.ts)                                                                                 | The agent's read tools can read any file in the checkout except `.git`, and send it to the model. There is no setting to exclude paths. Mitigations (no credentials in the checkout, the model key as the only secret, an egress allowlist) are other controls. No exclusion exists, so this stays 0.                                          |
| A4  | 2     | [Data Processing Addendum](https://www.anthropic.com/legal/data-processing-addendum)                                                                                                             | Schedule 2 documents AES-256 at rest and TLS 1.2+ in transit. The run job also blocks all egress except port 443 to listed hosts. Not 3: no customer-managed keys.                                                                                                                                                                             |
| A5  | 1     | [#37, approved by login](https://github.com/frankTurtle/rollcage-example/issues/37)                                                                                                              | Runs start, and are approved or declined, only by individual GitHub accounts whose permission the workflow checks; the record names the person. Not 2: this is a personal-account repository with no organization single sign-on. The model is reached with one repository secret.                                                             |
| B1  | 1     | [intake.ts](https://github.com/frankTurtle/rollcage/blob/v0.10.0/pieces/15-software-factory/src/intake.ts)                                                                                       | One policy file per repository ([factory.yaml](../factory.yaml)) and one role: write, maintain or admin access may start, approve or decline. Not 2: no separate roles and no organization-wide policy.                                                                                                                                        |
| B2  | 3     | [software-factory.yml](../.github/workflows/software-factory.yml)                                                                                                                                | Per repository: kill switch (`FACTORY_ENABLED`), budgets, protected paths that need approval, a fixed tool set with no shell, network, git or MCP tools, only the commands `factory.yaml` lists as checks, and an egress allowlist enforced by `harden-runner`.                                                                                |
| B3  | 2     | [Models overview](https://platform.claude.com/docs/en/about-claude/models/overview)                                                                                                              | The provider publishes the model list, and `factory.yaml` can set a model from it (this repository uses the piece default). Not 3: retirement notice is documented (60 days), but the ID in use is labelled an alias, and no version pin was confirmed.                                                                                        |
| B4  | 1     | [software-factory.yml, labeler check](../.github/workflows/software-factory.yml)                                                                                                                 | No seats. Removing someone's write access removes their ability to start or approve runs, by hand. Not 2: nothing automated.                                                                                                                                                                                                                   |
| C1  | 2     | [#35, run summary](https://github.com/frankTurtle/rollcage-example/issues/35)                                                                                                                    | Each run uploads its record and ledger as a workflow artifact, exportable through the GitHub API, and posts a summary on the issue. Not 3: no retention policy of our own to meet, and the records are not sent to a log store.                                                                                                                |
| C2  | 3     | [#40, declined by login](https://github.com/frankTurtle/rollcage-example/issues/40)                                                                                                              | Tool calls in order, files changed, token usage, and approvals and declines with the person's login (#37 approved, #40 declined). Configuration changes are in git history, and `factory.yaml` is a protected path.                                                                                                                            |
| C3  | 1     | [GitHub artifact retention](https://docs.github.com/en/organizations/managing-organization-settings/configuring-the-retention-period-for-github-actions-artifacts-and-logs-in-your-organization) | Records are artifacts kept 90 days by GitHub's documented default (the workflow sets no `retention-days`), and repository admins can delete them. A resumed run checks the record's digest, and #36's receipt is a signed attestation, but that covers the patch, not the whole record. Not 2.                                                 |
| D1  | 2     | [Rate limits: spend limits](https://platform.claude.com/docs/en/api/rate-limits)                                                                                                                 | Published per-token [price](https://platform.claude.com/docs/en/about-claude/pricing), an organization spend limit, and per-run caps in [factory.yaml](../factory.yaml) (`maxTokens` 400,000). Not 3: the page documents caps but no spend alerts.                                                                                             |
| D2  | 1     | [#35, tokens used](https://github.com/frankTurtle/rollcage-example/issues/35)                                                                                                                    | Unit price applied to measured usage: the largest trial run used 8,639 tokens, at most $0.09 even if every token were output. Not 2: no estimate of rollout and admin time, which was most of the trial's cost.                                                                                                                                |
| D3  | 0     | [#36, closed unmerged](https://github.com/frankTurtle/rollcage-example/pull/36)                                                                                                                  | No factory change has merged, so cost per merged change cannot be computed. Spend is not recorded in money for the organization either.                                                                                                                                                                                                        |
| E1  | 1     | [ai-tool-eval.yml](../.github/workflows/ai-tool-eval.yml)                                                                                                                                        | Too few samples to tell (see the run's notice). The workflow warns when both windows meet `min_samples` for throughput, which is the cue to re-score.                                                                                                                                                                                          |
| E2  | 1     | [#39, verification blocked a change](https://github.com/frankTurtle/rollcage-example/issues/39)                                                                                                  | Too few samples to tell. Verification did block a bad change (#39), and a budget halt stopped another ([#45](https://github.com/frankTurtle/rollcage-example/issues/45)); neither is a delivery metric.                                                                                                                                        |
| E3  | 0     | [PILOT.md](https://github.com/frankTurtle/rollcage/blob/main/pieces/14-ai-dev-tool-eval/PILOT.md)                                                                                                | No developer survey and no agreed task measure. Nothing was measured, so 0.                                                                                                                                                                                                                                                                    |

## Result

On this evidence the factory scores 48.33 and passes both gates (A1 2, C1 2). That is a reading of
its documents and controls, not a verdict on its value. By PILOT.md's decision rule the pilot is
still at "no decision yet": rule 2 (enough data) is not met, and the factory has no merged change to
measure. What would move the score most: an admin control or zero data retention for the API
organization (A1), path exclusions for the agent's reads (A3), a `retention-days` and a copy of the
records to storage the repository's admins cannot change (C1, C3), and above all a merged factory
change measured over a full window (D3, E1, E2).
