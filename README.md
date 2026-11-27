# TraceHub CLI

`tracehub` is the TraceHub command-line tool and MCP server, shipped as one native binary. This repository holds the installers and the release binaries only. The TraceHub service lives at https://gettracehub.vercel.app.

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

1. Sign in with GitHub at https://gettracehub.vercel.app and create an API key (`tr_live_...`).
2. Point the CLI at the service:

```sh
export TRACE_API_URL=https://gettracehub.vercel.app/api
export TRACE_API_KEY=tr_live_...
```

`TRACE_API_URL` defaults to `http://127.0.0.1:43123/api`, so set it.

## Usage

```text
tracehub mcp
tracehub record --title TEXT [--test-cmd CMD] [--lint-cmd CMD] [--stack a,b] [--private] [--author-type hybrid]
tracehub memory init [--forbidden prisma,moment] [--conventions TEXT]
tracehub --version
```

- `record` submits a snapshot of the current git repo as a trace. `--test-cmd` defaults to `npm test` and `--lint-cmd` to `npm run lint`. `--private` stores the trace in the Private Trace Vault (Pro or Team plan).
- `memory init` detects your project's stack and syncs it, with any forbidden libraries and conventions, to TraceHub project memory.
- `mcp` runs a stdio MCP server with the `fetch_kv_cached_trace` tool.

Example:

```sh
tracehub record --title "Zero-Error Next.js Stripe Webhook" --stack nextjs,typescript,stripe --private
tracehub memory init --forbidden prisma,moment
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
        "TRACE_API_URL": "https://gettracehub.vercel.app/api",
        "TRACE_API_KEY": "tr_live_..."
      }
    }
  }
}
```

With Claude Code: `claude mcp add --transport stdio --env TRACE_API_URL=https://gettracehub.vercel.app/api --env TRACE_API_KEY=tr_live_... tracehub -- tracehub mcp`





















































