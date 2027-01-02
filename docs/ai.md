# My AI setup

Which agents I use, where their work runs, and how they get access.
For the daily steps, read [A day in the terminal](daily.md).

```mermaid
flowchart LR
  Me --> Rex["Rex<br/>on my Mac"] --> Agents["Claude<br/>and Codex"] --> Boat["Boat<br/>builds, tests"]
```

Most days the agents run on my Mac and send builds and tests to Boat. An agent can also run inside a sandbox, and then OneCLI gives it Linear.

| Part | Job |
|---|---|
| **Claude, Codex, Copilot** | think and write |
| **[Rex](https://www.superlogical.com/rex)** | keeps every agent in a tab I can reopen |
| **[Boat](https://boat.dev)** | runs the code, away from my Mac |
| **[OneCLI](https://onecli.sh)** | gives agents in a sandbox Linear, without the key |

## 1. Models and providers

| Provider | Model | Role | Start |
|---|---|---|---|
| **Claude** (Anthropic) | Opus 5.6 | writes the code | `cc` |
| **Codex** (OpenAI) | GPT-6.3 Astra, extra-high effort | reviews it | `cxr` |
| **Copilot** (GitHub) | its default | spare | `copilot` |

All three are subscriptions I sign in to, so I need no API keys for them. Models as of January 2027.

**Why two?** A model is bad at seeing its own mistakes. Claude writes, a different company's model reviews, and I decide.

**One set of rules.** All three read the same [`AGENTS.md`](../home/config/agents/AGENTS.md).

## 2. Boat: where the code runs

Each sandbox is a full Linux machine in the cloud. Builds, tests, Docker and code I don't trust go there. Only macOS and Xcode projects build on my Mac.

Each ticket gets its own sandbox. From its worktree:

```sh
ticket box 'make test'   # my code, uncommitted changes included
```

For a single run that cleans up after itself:

```sh
boat run --push . -- npm test
```

I keep three environments apart:

| Environment | Logins inside |
|---|---|
| **Work** | GitHub, Claude, Codex |
| **Personal** | GitHub, Claude, Codex |
| **Untrusted** (default) | none |

```sh
boat list     # what is running
boat limits   # hours left
```

## 3. OneCLI: access without keys

This is for agents that run inside a sandbox. My keys stay in a vault: the agent calls the normal address, and OneCLI adds the key on the way out.

```mermaid
flowchart LR
  A["Agent<br/>no key"] --> B["OneCLI<br/>checks the rules"] --> C["Linear<br/>gets the key"]
```

Inside the sandbox:

```sh
onecli services           # what this agent can use, never a key
onecli exec -- curl URL   # one call, with the key added
```

- **Each vault has its own apps.** Work has Linear. Untrusted has nothing.
- **Risky calls wait for me.** Deleting a Linear issue needs my approval.
- **I can cut an agent off** by ending its session.

## Who holds which login

| Where | GitHub, Claude and Codex | Linear and the rest |
|---|---|---|
| **My Mac** | my own logins | my own logins |
| **Work sandbox** | Boat | OneCLI, when an agent runs there |
| **Personal sandbox** | Boat | nothing yet |
| **Untrusted sandbox** | none | none |

GitHub goes through Boat because agents call it all the time, and each OneCLI call uses a credit.

## How I can tell

Agents say so before they use one of these:

| Mark | Means |
|---|---|
| ⛵ | working in a Boat sandbox |
| 🔑 | calling a service through OneCLI |
| 📔 | reading library docs in Context7 |

> [!TIP]
> `help` lists every command, and **▸ inside claude** has the ones for tickets.
