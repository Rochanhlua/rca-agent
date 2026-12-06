# RCA Agent

Autonomous root-cause-analysis and coding agent. Single native binary, zero telemetry.

> Binary-only distribution. No source code is published in this repository.

## Install

Linux, macOS and Termux:

    curl -fsSL https://raw.githubusercontent.com/Rochanhlua/rca-agent/main/install.sh | sh

Windows (PowerShell, no administrator rights needed; not yet tested on real hardware, please report problems):

    irm https://raw.githubusercontent.com/Rochanhlua/rca-agent/main/install.ps1 | iex

The installers pick the latest release, verify its SHA256 checksum and install
into a user directory (`~/.local/bin`, `$PREFIX/bin` on Termux, or
`%LOCALAPPDATA%\Programs\rca-agent`). Add that directory to your PATH if asked.

You can also download a binary and `SHA256SUMS.txt` from the Releases page.
`rca-agent-offline-bundle.zip` contains every platform for offline or LAN
distribution.

See [what it can do](docs/FEATURES.md) and the [usage guide](docs/USAGE.md).

## Quick start

    rca-agent init
    rca-agent license id
    rca-agent license activate <token>
    rca-agent fix <github-issue-url>
    rca-agent new <folder-name> "<what to build>"    # from v1.1.0, experimental
    rca-agent resume [folder]    # from v1.2.0, experimental: continue an interrupted new

`init` detects your RAM and lets you choose a local model (Ollama, llama.cpp,
LM Studio) or a cloud provider (OpenAI, Anthropic, Gemini, DeepSeek, Groq,
OpenRouter, Mistral, Together, Fireworks). For cloud providers, put the API key
in the environment variable you name during setup. The key is never stored.

## License

A license is required. Run `rca-agent license id` to print this machine's
fingerprint, send it to the contact below, then install the token you receive with
`rca-agent license activate <token>`. Licenses are verified offline; the agent
never contacts a license server.

## Privacy and safety

- No telemetry.
- `--offline` blocks all non-loopback network access.
- `--audit-net` logs every outbound URL to stderr.
- Commands are shown for approval unless you pass `--yolo`.
- The agent never edits `main` or `master` directly; `fix` works on a new
  branch and opens a pull request.

## Roadmap

Available now (v1.1.0):

- `rca-agent init` setup wizard with hardware-matched local models or a cloud provider
- `rca-agent fix <issue-url>`: issue to verified pull request
- Diff preview and approval before any change, rollback if verification keeps failing
- Offline license, `--offline` and `--audit-net`
- `rca-agent new` (experimental): build a small project from a description in a
  new folder. Files are created with `create_file`, which never overwrites a
  file, stays inside the project folder and asks for your approval. Results
  depend heavily on the model.

Still to do:

- Test the Windows installer on real hardware.

Plans can change. Please report problems and requests through the contact below.

## Supported platforms

- Windows 10/11 (x64)
- macOS (Apple Silicon and Intel)
- Linux (static musl, x64)
- Android (Termux, aarch64)

## License terms

Use of the software is governed by the [LICENSE](LICENSE).

## Contact

WhatsApp: +91 8729821440
