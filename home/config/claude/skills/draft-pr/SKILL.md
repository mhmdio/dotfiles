---
name: draft-pr
description: Push the branch, open a draft PR by the repo's rules, wait for the checks and report them.
argument-hint: "[anything the PR should say]"
disable-model-invocation: true
---

Open a draft PR for this branch. Extra notes, if any: $ARGUMENTS

1. Stop and tell me if there is uncommitted work, or if Codex has not reviewed the current commit (`/codex-review`).
2. Push the branch. Never force-push.
3. Open a draft PR, with the title and description the repo's own rules ask for. If the branch has a PR already, the push is enough.
4. Wait for its checks in the background, then report:
   - the PR link
   - each failed check and its cause
   - for a Terraform plan, each stack's counts to add, change and destroy, and what merging would apply
5. Never mark it ready, merge it, or fix a failure before I decide.
