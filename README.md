# GitHub Actions Feature Playground

This repository is a shell-only GitHub Actions demo intended to exercise a wide range of workflow triggers and features without bringing in a language runtime or application framework.

## What This Repo Demonstrates

The workflows in `.github/workflows/` cover:

- `push`
- `pull_request`
- `workflow_dispatch`
- `schedule`
- `workflow_call`
- `release`
- `issue_comment`
- `repository_dispatch`
- `workflow_run`

The examples also demonstrate:

- matrix jobs
- artifacts
- cache keys and restore behavior
- job outputs
- workflow inputs
- reusable workflows
- concurrency
- explicit permissions
- environment variables and GitHub Environments
- step summaries

## Repository Layout

- `.github/workflows/`: focused workflow examples
- `.github/actions/collect-context/`: local composite action used by multiple workflows
- `scripts/`: small shell helpers used by the workflows

## How It Fits Together

### 1. GitHub Actions Hierarchy

This diagram shows the conceptual layers from a GitHub event down to the actual work performed on the runner.

```mermaid
flowchart TD
  A[GitHub Event] --> B[Workflow]
  B --> C[Job]
  C --> D[Step]
  D --> E[Run shell commands]
  D --> F[Use an action]
  F --> G[Official action]
  F --> H[Third-party action]
  F --> I[Local action]
  E --> J[Project scripts]
  C --> K[Artifacts]
  C --> L[Cache]
  C --> M[Job outputs]
  C --> N[Step summary]
```

### 2. This Repository's Workflow Map

This diagram shows the workflows in this repository and the events that trigger them.

```mermaid
flowchart LR
  push[push] --> pushpr[push-pr.yml]
  pr[pull_request] --> pushpr
  push --> validate[validate-demo.yml]
  pr --> validate
  manual[workflow_dispatch] --> validate
  manual --> manualplay[manual-playground.yml]
  manual --> scheduled[scheduled-demo.yml]
  manual --> callreusable[call-reusable.yml]
  schedule[schedule cron] --> scheduled
  release[release published] --> releasedemo[release-demo.yml]
  comment[issue_comment on PR] --> commentdemo[comment-command.yml]
  dispatch[repository_dispatch demo.run] --> dispatchdemo[repository-dispatch.yml]
  completed[workflow_run after Push and PR Demo] --> workflowrun[workflow-run.yml]
  callreusable --> reusable[reusable-core.yml via workflow_call]
```

### 3. What A Typical Run Does In This Repo

This diagram shows the common pattern used by several workflows in this repository.

```mermaid
flowchart TD
  A[Trigger fires] --> B[Workflow starts]
  B --> C[Job starts on GitHub runner]
  C --> D[actions/checkout]
  D --> E[Optional cache restore]
  E --> F[Local collect-context action]
  F --> G[generate-context-report.sh]
  F --> H[write-summary.sh]
  C --> I[Workflow-specific script]
  I --> J[build-payload.sh or manual-control.sh or prime-cache.sh]
  G --> K[JSON context report]
  J --> L[JSON payload or outputs]
  K --> M[upload-artifact]
  L --> M
  H --> N[Step summary in Actions UI]
```

### 4. Reusable Workflow Relationship

This diagram shows how `call-reusable.yml` invokes `reusable-core.yml` and then consumes its outputs.

```mermaid
flowchart TD
  A[call-reusable.yml] --> B[invoke job]
  B --> C[reusable-core.yml]
  C --> D[Input name]
  C --> E[Input upload_artifact]
  C --> F[Optional secret demo_token]
  C --> G[reusable job runs]
  G --> H[collect-context action]
  G --> I[build reusable payload]
  G --> J[artifact_name output]
  G --> K[run_label output]
  J --> L[consume job in call-reusable.yml]
  K --> L
  L --> M[summary shown in Actions UI]
```

## Setup

1. Push this repository to GitHub.
2. In the repository settings, create an environment named `demo`.
3. Ensure GitHub Actions is enabled for the repository.
4. Optional: install the GitHub CLI if you want to trigger `repository_dispatch` from the command line.

## Trigger Matrix

| Workflow | Trigger(s) | Notes |
| --- | --- | --- |
| `validate-demo.yml` | `push`, `pull_request`, `workflow_dispatch` | Validates shell scripts and workflow syntax with `actionlint`. |
| `push-pr.yml` | `push`, `pull_request` | Branch/path filters, matrix, cache, concurrency, outputs, artifacts. |
| `manual-playground.yml` | `workflow_dispatch` | Typed inputs, optional failure path, environment usage, summaries. |
| `scheduled-demo.yml` | `schedule`, `workflow_dispatch` | Lets you test scheduled behavior without waiting for cron. |
| `reusable-core.yml` | `workflow_call` | Reusable workflow with inputs, optional secrets, and outputs. |
| `call-reusable.yml` | `workflow_dispatch` | Calls the reusable workflow so both sides are visible in one repo. |
| `release-demo.yml` | `release` | Runs when a release is published. |
| `comment-command.yml` | `issue_comment` | Responds to a PR comment containing `/demo-run`. |
| `repository-dispatch.yml` | `repository_dispatch` | Custom event type `demo.run`. |
| `workflow-run.yml` | `workflow_run` | Runs after `push-pr.yml` completes successfully. |

## Manual Dispatch Inputs

`manual-playground.yml` accepts:

- `target_env`: `dev`, `stage`, or `prod`
- `run_matrix`: `true` or `false`
- `should_fail`: `true` or `false`
- `note`: optional free-form note

## Reusable Workflow Contract

`reusable-core.yml` exposes:

- input `name` (required string)
- input `upload_artifact` (optional boolean, default `true`)
- secret `demo_token` (optional)
- outputs `artifact_name` and `run_label`

## Repository Dispatch Contract

`repository-dispatch.yml` expects:

- event type `demo.run`
- optional payload fields `source`, `note`, and `priority`

Example with GitHub CLI:

```bash
gh api \
  --method POST \
  repos/OWNER/REPO/dispatches \
  -f event_type='demo.run' \
  -f client_payload[source]='cli' \
  -f client_payload[note]='manual repository dispatch' \
  -f client_payload[priority]='high'
```

## Slash Command Demo

`comment-command.yml` only runs for pull request comments. Add a comment containing:

```text
/demo-run
```

The workflow ignores comments on issues and PR comments without that command.

## Notes on GitHub-Only Behavior

- `schedule` runs only on the default branch and may be delayed by GitHub.
- `release` requires publishing a release, not just creating a tag locally.
- `workflow_run` only triggers from completed workflow runs already known to GitHub.
- `repository_dispatch` requires an authenticated API request.
- `issue_comment` is easiest to test on an open pull request in the GitHub UI.
- The demo uses the `demo` environment only in the manual workflow so environment setup stays simple.

## What to Look For

When the workflows run, inspect:

- artifact contents in the run summary
- cache hit or miss messages in `push-pr.yml`
- step summary content on each workflow run
- matrix variation across `ubuntu-latest` and `macos-latest`
- outputs passed from `reusable-core.yml` into `call-reusable.yml`
- the payload details rendered by `repository-dispatch.yml`

## Local Sanity Checks

You can run basic shell validation locally:

```bash
bash -n scripts/*.sh
```

Workflow validation is handled in GitHub by `validate-demo.yml`, which also runs `actionlint`.

push demo: 2026-04-06T09:58:17Z
