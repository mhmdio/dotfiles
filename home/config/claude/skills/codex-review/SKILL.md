---
name: codex-review
description: Commit the work, have Codex in the reviewer tab review the branch, then show its findings and wait.
argument-hint: "[what Codex should look at closely]"
disable-model-invocation: true
---

Get a second opinion from Codex on this branch. Extra focus, if any: $ARGUMENTS

1. Commit what is uncommitted, by the repo's own git rules. Never push here. Stop if you are on the default branch.
2. Run `git fetch -q origin`. BASE is the remote's default branch, such as `origin/main`. SHA is the short hash of HEAD.
3. Codex runs in the Rex tab `reviewer` of this session. Check with `rex capture -w reviewer --trim` that it is idle, then send one line with `rex send -w reviewer TEXT; sleep 1; rex send-key -w reviewer enter`. Without the sleep, Codex takes the Enter as part of a paste and the text stays unsent:
   `Review this branch against BASE (git diff BASE...HEAD, commit SHA). <one sentence on what it does and any extra focus.> Report only real problems, each with file and line, or say there are none. Read only: change nothing. End your answer with the line REVIEW COMPLETE SHA.`
   With no `reviewer` tab, run `codex review --base BASE` instead.
4. Check that Codex started working. If the text is still in its input box, press enter once more.
5. Wait in the background for the answer, 15 minutes at most. The request holds the marker too, so wait for the one on a line of its own.
6. Show me every finding, whether you think it is right, and why.
7. Put the findings in the `diff` tab too, if `hunk session get --repo .` finds it open. Clear the last round with `hunk session comment clear --repo . --yes`, which keeps my own notes. Then pipe one batch into `hunk session comment apply --repo . --stdin --focus`:
   `{"comments":[{"filePath":"src/a.py","newLine":12,"summary":"<the finding>","rationale":"Claude: <agree or not, and why>","author":"Codex"}]}`
   Use `oldLine` for a removed line. One line outside the diff makes hunk refuse the whole batch: leave that finding out, send the rest again, and tell me which ones are only in the chat.
8. Change nothing until I decide. I may answer in hunk: read my notes with `hunk session comment list --repo . --type user --json`.
