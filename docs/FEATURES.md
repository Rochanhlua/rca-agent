# What RCA Agent does

RCA Agent is a command-line coding agent. You point it at a GitHub issue; it
reads the issue, edits the code, checks the result, and opens a pull request.
It ships as one native binary with no telemetry.

## Typical use

    rca-agent fix https://github.com/OWNER/REPO/issues/123

1. Reads the issue and the relevant files (it never edits a file it has not read).
2. Creates a new branch (`fix/issue-123`). It never edits `main` or `master`.
3. Proposes a patch and shows you the diff. You press `y` to apply or `n` to reject.
4. Runs the project's build or test command when it can detect one.
5. Commits, pushes, and opens a pull request against the repository's default branch.

If verification fails, the agent reads the error and tries again (up to 5
attempts), then rolls the files back to a snapshot if it cannot fix them.

## Starting a new project (from v1.1.0, experimental)

    rca-agent new hello "a Python script in hello.py that prints the first 10 Fibonacci numbers" --verify "python3 hello.py"

The agent creates the folder, runs `git init`, and works on a `feat/initial`
branch. It writes every file with `create_file`, which never overwrites an
existing file, stays inside the project folder, and shows you each new file as a
diff to approve first. Verification runs the commands you pass with `--verify`.

## Why it is useful

- **Small fixes without context switching.** Typos, small bugs and routine
  edits become a reviewed pull request instead of manual work.
- **You stay in control.** Every patch is shown as a diff first, and shell
  commands need your approval unless you pass `--yolo`.
- **Runs where you work.** Windows, macOS, Linux and Android (Termux). It was
  built and tested on a phone, so it works on low-RAM machines.
- **Private by design.** No telemetry and no license server. `--offline` blocks
  all non-loopback network access and `--audit-net` prints every outbound URL.
- **Any model.** Use a cloud provider or a model on your own machine.

## Models

`rca-agent init` detects your RAM and helps you choose.

- Local: Ollama, llama.cpp server, LM Studio (including a LAN server).
- Cloud: OpenAI, Anthropic, Gemini, DeepSeek, Groq, OpenRouter, Mistral,
  Together, Fireworks.

Your API key stays in an environment variable that you name during setup
(for example `GEMINI_API_KEY`). It is never written to the config file.

Suggested local models by RAM: up to 8 GB uses a 3B-4B model, 16 GB a 7B-9B
model, and 24 GB or more a 24B-class model. Small models make more mistakes
with tool formatting, so a larger model usually gives better results.

## Project detection

The agent picks a verify command from files in your project:

| File | Stack | Checks |
| --- | --- | --- |
| Cargo.toml | Rust | cargo check, cargo test |
| package.json | JS / TS | tsc --noEmit, npm run build |
| composer.json | PHP | php -l, php artisan test |
| pyproject.toml, requirements.txt | Python | py_compile, pytest |
| pubspec.yaml | Dart / Flutter | flutter analyze, flutter test |
| go.mod | Go | go build, go test |
| rca.json, main.rca, any .rca file | RCA | rcac check, rcac test |

The agent can edit files in any language. Automatic verification covers the
stacks above; for any other language (Java, C++, Ruby and so on) it skips
verification and says so, and you can set your own commands, for example
`commands = ["mvn test"]` under `[verify]` in `.rca-agent.toml`. You can set
your own commands in `.rca-agent.toml` at the project root.

## Safety

- Read before write: patches must match lines the agent has actually read.
- Diff preview and approval before any file change.
- Unknown or destructive shell commands ask first.
- Atomic snapshot before patching, with rollback if every retry fails.
- Never commits to `main` or `master`.

## Language

Replies can be in English or Mizo (chosen in `init`). Tool commands stay in
English internally.

## Limits

- `fix` needs a GitHub issue URL and a GitHub token (`gh auth login` works).
- A license is required (`rca-agent license id`, then `license activate`).
- Results depend on the model. Review every diff and every pull request.
- Free cloud tiers may let the provider use your prompts. Do not send private
  code to a free tier unless you accept that.
- The Windows installer has not been tested on real hardware yet.
- `rca-agent new` is experimental. Small projects work best, and results depend heavily on the model.
