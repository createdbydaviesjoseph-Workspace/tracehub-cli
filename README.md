# TraceHub CLI

`tracehub` is the TraceHub command-line tool and MCP server, shipped as one native binary. This repository holds the installers and the release binaries only. The TraceHub service lives at https://gettracehub.dev.

Current release: **v2.3.0**.

## Install

macOS and Linux (x86_64), or macOS on Apple Silicon:

```sh
curl -fsSL https://raw.githubusercontent.com/createdbydaviesjoseph-Workspace/tracehub-cli/main/install.sh | sh
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/createdbydaviesjoseph-Workspace/tracehub-cli/main/install.ps1 | iex
```

The installer downloads the binary for your platform from the latest release, checks its SHA-256 file, and installs it to `/usr/local/bin` (or `~/.local/bin` when that is not writable; on Windows, `%LOCALAPPDATA%\Programs\TraceHub`). Set `TRACE_INSTALL_DIR` to pick another folder. Linux ARM64 has no prebuilt binary yet.

Manual install: download the file for your platform and its `.sha256` from [Releases](https://github.com/createdbydaviesjoseph-Workspace/tracehub-cli/releases/latest), check it with `sha256sum -c`, and put it on your `PATH`.

## Set up

1. Sign in with GitHub at https://gettracehub.dev and create an API key (`tr_live_...`).
2. Set the key. The CLI already talks to production unless you override the host:

```sh
export TRACE_API_KEY=tr_live_...
# optional; defaults to https://gettracehub.dev/api
# export TRACE_API_URL=https://gettracehub.dev/api
```

Set `TRACE_LOCAL_VAULT_PATH` to an offline JSON vault if you want `record` and `sync-rules` to stay on disk.

## Usage

```text
tracehub mcp
tracehub record --title TEXT [--test-cmd CMD] [--lint-cmd CMD] [--stack a,b] [--private] [--author-type hybrid] [--runner local-verified]
tracehub sync-rules
tracehub report-outcome --trace UUID [--success true|false] [--note TEXT]
tracehub audit
tracehub verify-local [--lint-cmd CMD] [--test-cmd CMD]
tracehub memory init [--forbidden prisma,moment] [--conventions TEXT]
tracehub --version
```

- `record` submits a snapshot of the current git repo as a trace. `--test-cmd` defaults to `npm test` and `--lint-cmd` to `npm run lint`. `--private` stores the trace in the Private Trace Vault (Pro or Team plan). `--runner local-verified` runs those commands on this machine and submits a signed exit-code 0 log.
- `sync-rules` writes the top stack-matched verified skills into `.cursorrules` and writes `tracehub.lock` from those registry rows.
- `report-outcome` records a real-world success or failure for a trace.
- `audit` re-checks each entry in `tracehub.lock` against the registry. Run `sync-rules` first if the lock file is missing.
- `verify-local` replays lint and test commands on this machine before you trust a trace.
- `memory init` detects your project's stack and syncs it, with any forbidden libraries and conventions, to TraceHub project memory.
- `mcp` runs a stdio MCP server (version 2.3.0) with `fetch_kv_cached_trace`, `fetch_stack_blueprint`, and `report_trace_outcome`. `fetch_stack_blueprint` loads a composition bundle and writes `tracehub.lock`. `report_trace_outcome` records a production success or failure for a trace (`trace_id` and `success` required, optional `note`).

Example:

```sh
tracehub record --title "Zero-Error Next.js Stripe Webhook" --stack nextjs,typescript,stripe --private
tracehub memory init --forbidden prisma,moment
tracehub sync-rules
tracehub verify-local
tracehub report-outcome --trace 11111111-1111-1111-1111-111111111111 --success true
tracehub audit
```

## Use it as an MCP server

Add it to any MCP client that runs stdio servers (Claude Code, Cursor, and others):

```json
{
  "mcpServers": {
    "tracehub": {
      "command": "tracehub",
      "args": ["mcp"],
      "env": {
        "TRACE_API_URL": "https://gettracehub.dev/api",
        "TRACE_API_KEY": "tr_live_..."
      }
    }
  }
}
```

With Claude Code: `claude mcp add --transport stdio --env TRACE_API_URL=https://gettracehub.dev/api --env TRACE_API_KEY=tr_live_... tracehub -- tracehub mcp`
