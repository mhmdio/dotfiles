---
name: boat-test
description: Test this ticket's code, uncommitted changes included, in its own Boat sandbox and report the result.
argument-hint: "[command, default the tests for what changed]"
disable-model-invocation: true
---

Test this worktree in the ticket's Boat sandbox. Command, if given: $ARGUMENTS

1. With no command, pick the narrowest one from the repo's own docs that covers what this branch changed. Say which and why.
2. Say what you will run on a line starting with ⛵.
3. Run `ticket box 'COMMAND'`, in the background if it may take over a minute. It makes the sandbox or reuses it, copies the code over, runs the command from the repo's root, and exits with its exit code. Never use another sandbox, and never copy `.env` files or other secrets into it.
4. The sandbox's shell is bash, so write commands for bash and never install another shell. If the repo needs some other tool or service, install or start it there the same way, and tell me. It stays for the next run.
5. Report on a ⛵ line: passed or failed, how many, and for each failure the cause and whether this branch caused it. Change no code until I decide.

The sandbox stops by itself an hour after the last run, and `wk -d` deletes it.
