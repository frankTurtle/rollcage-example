# rollcage-example

[![ci](https://github.com/frankTurtle/rollcage-example/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/frankTurtle/rollcage-example/actions/workflows/ci.yml)
[![Azure Pipelines](https://dev.azure.com/frankturtle/rollcage/_apis/build/status/rollcage-example?branchName=develop&label=Azure%20Pipelines)](#on-azure-devops)

This is a small working app with [Rollcage](https://github.com/frankTurtle/rollcage) set up, so you
can see what Rollcage does on a real repository and copy the parts you want into your own.

Rollcage is a set of safety checks for code written with AI tools. On every pull request here, it
scores how risky the change is, scans for leaked secrets and vulnerable dependencies, and checks the
workflows against policy. It also keeps coding agents from doing dangerous things, and reports
delivery metrics every week.

It isn't tied to one AI vendor. The agent hooks guard Claude Code, OpenAI Codex CLI and Qwen Code
here, all with one policy, and the pieces that call a model can use Claude, OpenAI, Qwen, Gemini or
a free local model through Ollama. See [Other agents and models](#other-agents-and-models).

## See it work

1. Fork this repository. Forks start with GitHub Actions turned off, so turn them on in your fork's
   Actions tab.
2. In your fork, change one line in `src/greeting.ts` and open a pull request against your fork's
   `main` branch.
3. Watch the checks run, and read the comment the risk gate posts on the pull request.

## Add Rollcage to your own repository

The quickest way is the installer. You need [Node.js](https://nodejs.org) 24 or newer. In your
repository, on a new branch, run:

```bash
npx rollcage-init
```

It writes workflows like the ones in this repository and prints what is left for you to do. Add
`--dry-run` to see what it would do without changing anything.

Starting a brand new service instead? Rollcage's piece 12 creates a new repository with the checks
already in place. Run this in a clone of Rollcage:
`pnpm --filter @adl/golden-path-template scaffold <dir> --name <n> --owner <o>`.

### Or copy files by hand

Start with the first two rows, your build and the PR risk gate in `observe` mode, and add the rest
as you go. Copy the files, then change what the last column says.

| Copy this                                                                               | Piece                          | What you see on a pull request                                                                                                                                                                   | What to change                                                                                                                            |
| --------------------------------------------------------------------------------------- | ------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `.github/workflows/ci.yml`, `build-test.yml`                                            | Your build                     | `ci.yml` runs the other checks, except the risk gate                                                                                                                                             | `build-test.yml`: your install, test and build commands                                                                                   |
| `.github/workflows/pr-risk-gate.yml`, `gate-pr-risk.yml`, `risk-gate.yml`               | 01 PR risk gate                | One comment with a risk level and what the pull request still needs. Changes to workflows, infrastructure or secrets config score high.                                                          | `risk-gate.yml`: start in `observe`, then move to `enforce`. All options are in Rollcage's `pieces/01-pr-risk-gate/risk-gate.example.yml` |
| `.github/workflows/secrets-scan.yml`, `.pre-commit-config.yaml`                         | 04 Secrets guard               | A failed check if a commit contains a secret. On your machine, the commit is refused.                                                                                                            | GitHub organizations need a `GITLEAKS_LICENSE` secret                                                                                     |
| `.github/workflows/sbom-vuln.yml`                                                       | 05 SBOM and CVE triage         | A list of vulnerabilities, most urgent first. It fails only for critical ones that are being exploited or likely to be.                                                                          | `fail-on`, `epss-threshold`, a waivers file                                                                                               |
| `.github/workflows/policy-gates.yml`                                                    | 06 Policy gates                | A failed check that names the broken rule, for example an action not pinned to a commit SHA                                                                                                      | Terraform rules need a plan file; only the workflow rules run here                                                                        |
| `policy/`, `.claude/`, `.github/workflows/agent-policy.yml`                             | 02 Agent policy                | A failed check if the policy or its guardrails are removed. On your machine, Claude Code is blocked from reading secrets, force-pushing, writing outside the repository and editing these files. | `policy/`: owner and review dates. `.claude/agent-policy.yml`: `allowed_hosts` (keep `protected_paths`)                                   |
| `.github/workflows/ci-triage.yml`                                                       | 07 CI failure triage           | A weekly report that sorts failed runs into regressions, flaky tests, infrastructure and dependency problems                                                                                     | `days`: how far back to look                                                                                                              |
| `.github/workflows/postmortem.yml`, `incidents/`                                        | 09 Postmortem drafter          | A blameless postmortem draft from a redacted incident bundle. Nothing unless the pull request changes it; run it by hand for another bundle, with `live` on for a model draft.                   | `incidents/<incident>/`: the bundle to draft from                                                                                         |
| `.github/workflows/rag-onboarding.yml`, `rag.yml`                                       | 11 RAG onboarding              | Answers to onboarding questions from this repository's docs, each with the `file:line` it quotes. Run it by hand with your own question, with `live` on for model answers.                       | `rag.yml`: the files to index                                                                                                             |
| `.github/workflows/dora-weekly.yml`, `dora.yml`                                         | 03 DORA metrics                | A weekly report of five delivery metrics, once there are a few weeks of history                                                                                                                  | `compare-at`: the date your team started using AI tools                                                                                   |
| `.github/workflows/ai-tool-eval.yml`, `eval/`                                           | 14 AI dev tool eval            | Nothing unless the pull request changes it. Monthly, a pilot readout for the software factory: delivery before and after day 0 (piece 03) and a scored, ranked scorecard                         | `DAY0` in the workflow, and the scores and evidence in `eval/`                                                                            |
| `.github/workflows/provenance.yml`                                                      | 10 Provenance (optional)       | Nothing on pull requests. Run it by hand to build, sign and verify a release file.                                                                                                               | Not run in this repository yet (see Limits)                                                                                               |
| `.github/workflows/software-factory.yml`, `software-factory-verify.yml`, `factory.yaml` | 15 Software factory (optional) | Nothing on pull requests. It works from issues; see the next section.                                                                                                                            | `factory.yaml`: budgets, protected files and the test command                                                                             |

Also copy `.github/CODEOWNERS` with your own team in it, and `docs/branch-protection.md`.

## On Azure DevOps

The same gates also run on Azure Pipelines from [`azure-pipelines.yml`](azure-pipelines.yml), using
Rollcage's Azure templates
([docs](https://github.com/frankTurtle/rollcage/blob/main/docs/azure-devops.md)). Each run shows up
as an "Azure Pipelines" check on the commit or pull request here on GitHub.

[`infra/azure/main.bicep`](infra/azure/main.bicep) is the Azure side of the app: private, HTTPS-only
artifact storage with read access for the pipeline identity, and a Key Vault for the signing key,
split into modules. On every run, piece 06 compiles it with `bicep build` and checks the ARM output
against rules PG007 to PG009 (storage access and TLS, Key Vault purge protection and network
access, no wildcard roles or Owner grants). A separate job lints it and publishes the compiled
template. To deploy it:

```bash
az deployment group create -g <resource-group> -f infra/azure/main.bicep -p infra/azure/main.bicepparam
```

## The software factory

The software factory (piece 15) turns a GitHub issue into a draft pull request. Claude writes the
change, separate checks verify it, and a person reviews and merges it. The factory can never merge
anything itself.

How it works here:

1. Someone with write access adds the `factory:ready` label to an issue.
2. Claude reads the code, makes the change and runs the tests, inside a job that has no write access
   and can only reach an approved list of websites.
3. If the change touches a protected file (such as `package.json`, `.github/` or `infra/`), the run
   stops and asks. A maintainer adds `factory:approve` or `factory:decline` to the issue.
4. A separate workflow re-runs the tests plus the secret, vulnerability and policy checks. If any
   fail, it comments on the issue and stops.
5. Green checks are not enough, so the same workflow also looks at how they went green:
   - It scans for secrets a second time with every suppression switched off, so a
     `gitleaks:allow` comment or an ignore entry hides nothing.
   - The fix verifier (piece 16) reads the change. A new suppression comment fails it. A scanner
     config change, a removed resource or a removed test sends the pull request to a code owner.
   - It collects evidence that the change fixed something. A key the old code had must be gone, not
     moved to another file or encoded. The change's tests are run against the old code, where they
     should fail. If they pass there, or the change has no test, a code owner is asked to look.
6. If everything passes, it opens a draft pull request with a signed record of the run.

This shows the change did not cheat and gives a reviewer evidence to check. It does not prove the
fix is correct, which is why a person still reviews every pull request.

It has run live in this repository. For example,
[issue #35](https://github.com/frankTurtle/rollcage-example/issues/35) became draft pull request
[#36](https://github.com/frankTurtle/rollcage-example/pull/36), and
[issue #37](https://github.com/frankTurtle/rollcage-example/issues/37) waited for a maintainer's
approval before it changed `package.json`.

To turn it on in your repository:

1. Add your Claude API key as a secret: `gh secret set ANTHROPIC_API_KEY`.
2. In Settings > Actions > General > Workflow permissions, allow GitHub Actions to create pull
   requests.
3. Create the labels: `factory:ready`, `factory:approve`, `factory:decline` and
   `factory:codeowner-review`.
4. Turn it on with `gh variable set FACTORY_ENABLED --body true`. Set it to anything else to stop
   every run at once.

The details are in the
[piece 15 README](https://github.com/frankTurtle/rollcage/blob/develop/pieces/15-software-factory/README.md).

## Settings

- Secrets: the pull request checks need none for a personal repository. The risk gate runs without
  an AI key and uses its fixed rules. Only the software factory needs `ANTHROPIC_API_KEY`.
- Model calls cost money, so every one here is opt-in. The risk gate adds a model review only to
  pull requests with the `model-review` label. Triage, postmortem and onboarding make a model call
  only when you run them by hand with `live` on; scheduled and pull request runs stay offline. The
  software factory runs only when someone adds `factory:ready` and `FACTORY_ENABLED` is `true`.
- Branch protection: after your first pull request has run, make the checks required by following
  `docs/branch-protection.md`. Until then a red check is only advice.

## Other agents and models

**Agents.** `.rollcage.json` lists the agents piece 02 guards: `claude`, `codex` and `qwen`. Each
has its own hook settings file (`.claude/settings.json`, `.codex/hooks.json`, `.qwen/settings.json`),
and all three call the same hook with the same `.claude/agent-policy.yml`. Codex and Qwen Code run
project hooks only after you approve them once in an interactive session (`/hooks` in Codex). Then
check each one:

```bash
node .claude/hooks/agent-policy-hook.mjs selftest --agent codex
node .claude/hooks/agent-policy-hook.mjs selftest --agent qwen
```

To add an agent to your own repository, run `npx rollcage-init --agent claude,codex,qwen` (Gemini CLI
is `gemini`).

**Is the guard on?** Each agent's settings also run the hook at session start. Open a session in this
repository and its first line reads like this:

```text
Rollcage guard loaded (v0.17.0, claude): policy .claude/agent-policy.yml sha256:ec0a113fe246; every tool call is checked and logged to .claude/audit/agent.audit.jsonl.
```

Agents load project hooks only when the session starts in this folder (Claude Code also needs the
folder trusted), and they say nothing when no hooks loaded. If you don't see that line, the guard
is not running. If the setup is broken, the line says `Rollcage guard NOT ready` and why.

**Models.** The workflows here pass the key as `llm-api-key`, which is the Anthropic key by default.
To use another provider, add `llm-provider: openai`, `llm-model` and `llm-base-url` to the step (for
example Qwen on Alibaba Model Studio, or OpenAI), and store that provider's key in the secret. The
[models guide](https://github.com/frankTurtle/rollcage/blob/main/docs/models.md) lists the settings
for each provider, including a free local model through Ollama.

## Agent audit trail

The Claude Code hook logs every tool call it sees to `.claude/audit/agent.audit.jsonl`, which stays on
your machine and out of git. That log is written by the same user the agent runs as, so on its own it
can't prove every action was recorded. To put the record where you don't control it alone, export it
with the change before you open a pull request:

```bash
node .claude/hooks/agent-policy-hook.mjs audit export   # new records into .agent-audit/
git add .agent-audit
```

CI's `agent-policy` job checks that the trail has no edited, missing or unfinished records and that
nothing already merged was changed. On `main` it signs the verified trail with Sigstore. To find tool
calls the hook never saw, compare the log with Claude Code's own transcript:
`node .claude/hooks/agent-policy-hook.mjs audit reconcile --transcript <session>.jsonl`.
What this covers and what it doesn't:
[tamper-evident audit trail](https://github.com/frankTurtle/rollcage/blob/main/pieces/02-agent-policy/README.md#tamper-evident-audit-trail).

## Using the actions directly

Each piece is also a reusable GitHub Action, so a workflow step can be one line. The
[action catalog](https://github.com/frankTurtle/rollcage/blob/main/docs/github-actions.md) lists
them all:

```yaml
- uses: frankTurtle/rollcage/pieces/02-agent-policy@<sha> # v0.17.0
```

The workflows in this repository add checkout and permissions around those actions.

## Keeping Rollcage up to date

Every workflow calls Rollcage at a full commit SHA, with the version in a comment, because the
policy check rejects anything that isn't pinned that way. All of them here are on `v0.17.0`.

To upgrade, look up the commit for the new version and replace the SHA everywhere:

```bash
git ls-remote https://github.com/frankTurtle/rollcage 'refs/tags/v0.17.0'
```

## Limits

- The agent rules are enforced for Claude Code, Codex CLI and Qwen Code. For other AI tools they are
  written policy.
- Text written by the AI model is advice. Pass or fail always comes from fixed rules in code.
- No agent audit trail has been exported here yet, so the signing step hasn't run.
- `provenance.yml` hasn't been run here. Signing writes a public Sigstore entry that names your
  repository.
- Piece 08 runs on AWS, not here, and piece 13 isn't set up in this repository.
- The compliance mappings in Rollcage are examples, not compliance attestations.

## Run the sample app

The app is a small orders service with no runtime dependencies. It has `GET /healthz`, `GET /hello`,
`POST /orders` and `GET /orders/:id`. `infra/main.tf` is an S3 bucket module that piece 06 can check
once you add a Terraform plan step. `infra/azure/main.bicep` is the Azure equivalent, checked on
every Azure Pipelines run.

```bash
pnpm install
pnpm check:all   # lint, format, typecheck, tests with coverage
pnpm build && node dist/main.js
```

## Where to go next

- [Adopting Rollcage in a real project](https://github.com/frankTurtle/rollcage/blob/develop/docs/adopting.md):
  the order to turn pieces on, with a check at each step
- [Rollcage](https://github.com/frankTurtle/rollcage): every piece's README and demo
