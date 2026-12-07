# Using RCA Agent

## 1. Install and set up

Install with the one-line command in the README, then run:

    rca-agent init

Choose a local model or a cloud provider and give the name of the environment
variable that holds your API key (for example GEMINI_API_KEY). The key itself is
never stored.

Set the key in your shell before each session:

    read -rs GEMINI_API_KEY; export GEMINI_API_KEY; echo

To keep it between sessions you can add an export line to ~/.bashrc, but then
the key sits in a plain text file.

## 2. License

    rca-agent license id          # prints this machine's fingerprint
    rca-agent license activate <token>
    rca-agent license status

To get a license, send the fingerprint to: WhatsApp: +91 8729821440

Licenses are verified offline and are tied to the machine fingerprint.

## 3. GitHub access

`fix` needs a GitHub token. Either run `gh auth login` (the agent picks the
token up automatically) or run:

    rca-agent auth github

and follow the prompt. Never paste a token into a command line or a chat.

## 4. Fix an issue

    rca-agent fix https://github.com/OWNER/REPO/issues/123

Run it inside a clone of that repository. The agent creates a branch, shows you
each diff (press y to apply, n to reject), verifies when it can, then opens a
pull request. Review the pull request before merging.

## 4a. Start a new project (from v1.1.0, experimental)

    rca-agent new <folder-name> "<what to build>" [--verify "<command>"]

Run it from a normal directory (not inside another git repository). The folder
is created in the current directory and must not exist, or must be empty. The
agent proposes each new file as a diff; press y to apply or n to reject.
`--verify` can be repeated and runs after each change. Without it, nothing is
verified. `new` needs a license, like `fix`.

## 4a-1. Build from a roadmap or spec (from v1.3.0, experimental)

`new` and `resume` can read a GitHub page named in the description:

    rca-agent new core "Read https://github.com/OWNER/REPO/blob/main/ROADMAP.md and build Phase 0 only" --verify "cargo check"

The agent fetches the page with its `fetch_github` tool and treats what it
reads as data about what to build, not as instructions to obey. Public
repositories work without a token. For a private repository run
`gh auth login` first. `--offline` blocks this, because it needs the network.

Give it one phase at a time. A whole roadmap is too large for one run, and
small local models handle short tasks better. If a run stops early, continue
it with `rca-agent resume`.

## 4b. Continue an interrupted new project (from v1.2.0, experimental)

    rca-agent resume [folder]

If `rca-agent new` stops before it finishes (provider rate limit, network
error, turn limit or Ctrl-C), the files already written stay in the project
folder and the task is saved inside `.git`, so it is never committed. Run
`resume` inside the project folder, or pass the folder name. The agent looks at
the files that already exist, creates only what is missing and commits the
result. `resume` needs a license, like `new`.

Only projects started with v1.2.0 or later can be resumed. A local model has
no daily request quota, so it is a good choice for long builds.

## 5. Project settings (.rca-agent.toml)

Put this file in the root of your project. Every field is optional and unknown
fields are rejected.

    provider = "ollama"
    model = "qwen2.5-coder:7b"
    base_url = "http://192.168.1.5:11434/v1"
    allow = ["make deploy"]        # shell commands pre-approved for this project

    [verify]
    commands = ["make lint", "make test"]   # replaces auto-detected checks

Only add commands to `allow` that you trust.

## 6. Flags

- --offline: block all non-loopback network access
- --audit-net: print every outbound URL to stderr
- --yolo: run shell commands without asking (use with care)

## 7. Troubleshooting

- "no license installed": run `rca-agent license activate <token>`.
- "api error 404 ... model ... no longer available": the provider retired that
  model. Edit `model` in ~/.config/rca-agent/config.toml (or re-run init).
- "api error 429": you hit the provider's rate limit. Per-minute limits clear
  after a short wait. If the message mentions a daily free-tier quota, it
  resets only after the time it states (often many hours): wait, switch to
  another model or provider, or use a paid key. One task can send many
  requests, so small free quotas run out quickly.
- The agent prints broken tool tags and stops: the model is too small. Use a
  larger model.
- "github api error 422" on pull request: update to the latest release.
- "GEMINI_API_KEY not set" (or similar): export the variable in this shell.
- No verify command detected: the project has no recognised build file. Add a
  [verify] section to .rca-agent.toml.

## 8. Support

WhatsApp: +91 8729821440
