# Changelog

## Unreleased

- The software factory's three workflows are pinned to the Rollcage branch that adds piece 16 (commit
  8cc9651, Rollcage pull request 97) until it is released. Its verify workflow now also runs the
  strict secrets rescan, the fix verifier and the fix evidence step. Everything else stays on
  v0.16.0. `factory.yaml` lists the three new fixed protected paths in its comment.
- Rollcage v0.16.0 pinned (commit 8ebc8f6) everywhere, and the piece 02 hook rebuilt from it. The
  hook now refuses `git commit --no-verify`, `git commit -n`, `--no-verify` on push and other
  subcommands, and `HUSKY=0` / `SKIP=` style hook switches. The policy gains a "Skip git hooks" clause.
- Rollcage v0.15.0 pinned (commit fb39cf0) everywhere, and the piece 02 hook rebuilt from it. The
  Claude Code, Codex and Qwen Code settings run it at session start, so each session opens with
  "Rollcage guard loaded" (or "NOT ready" and why).
- Rollcage v0.14.0 pinned (commit dee181e) on every workflow, the Azure Pipelines resource and the
  golden path ref, and the piece 02 hook rebuilt from it.
- Piece 02 now guards OpenAI Codex CLI (`.codex/hooks.json`) and Qwen Code (`.qwen/settings.json`)
  as well as Claude Code, with one policy. `.rollcage.json` lists the agents.
- The live triage, postmortem and onboarding workflows pass the key as `llm-api-key`, so switching
  to another model provider is a step input, not a code change.

- Every model call is opt-in. The PR risk gate's model review runs only on pull requests with the
  `model-review` label. CI triage, postmortem and RAG onboarding run offline on schedules and pull
  requests, and call the model only when run by hand with `live` on.
- Rollcage v0.12.0 pinned (commit 399182f) on every workflow, the Azure Pipelines resource and the golden
  path ref.
- Rollcage v0.11.0 pinned (commit d9d4490) on every workflow, the Azure Pipelines resource and the golden
  path ref. The live workflows for pieces 07, 09, 11, 14 and 15 move off feature-branch commits onto the
  release.
- Rollcage v0.10.0 pinned (commit f4f3457) on every workflow, the Azure Pipelines resource and the golden
  path ref. Adds `azure-pipelines.yml` (the Rollcage gates on Azure Pipelines) and `infra/azure/` Bicep
  templates checked by the piece 06 Azure rules.
- Rollcage v0.9.0 pinned (commit c9fcffb) on every workflow and the golden path ref. The piece 02 hook
  bundle is rebuilt from v0.9.0 (always-protected core paths, inline-code and `git -c` checks).
- The agent-policy workflow verifies the exported agent audit trail (`.agent-audit/`) on every run, checks
  that merged history only grows, and signs the verified trail on `main`. See "Agent audit trail" in the README.
- Rollcage v0.8.0 pinned (commit a2fda5e) on every workflow, including the software factory (piece 15) and its verify workflow, and the golden path ref.
- Rollcage v0.7.0 pinned (commit e7ebd45), replacing v0.6.0 on all eight workflows, the golden path ref and the README.
- Rollcage v0.6.0 pinned (commit 73151de). Pieces 02 and 04 now call Rollcage's actions instead of cloning it or inlining gitleaks.

- Rollcage v0.4.0 pinned (commit e311c8e). Piece 07 CI failure triage added as a weekly read-only workflow.
- `main` is protected: six required checks, one code-owner review, linear history.

## 0.1.0 (2026-11-25)

First release.

- Orders service (`GET /healthz`, `GET /hello`, `POST /orders`, `GET /orders/:id`) with validation and tests.
- Rollcage v0.3.0 wired in: PR risk gate (01), secrets guard (04), SBOM and CVE triage (05), policy gates (06), agent policy with `protected_paths` (02), weekly DORA metrics (03) and a manual provenance workflow (10).
- README rewritten as an adoption guide, plus corrected branch-protection settings.
