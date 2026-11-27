# Security policy

## Report a vulnerability

Report security problems privately, not in a public issue: use **Report a
vulnerability** on this repository's
[Security tab](https://github.com/tensorviz-org/tensorviz-plugins/security/advisories/new).
Include the plugin version, your OS and coding client, and the steps to
reproduce. Leave out credentials, private model code and private graph links.

Fixes ship in a new release with a newly pinned runtime. Update to the latest
release before reporting.

## What the plugin runs on your machine

- **Runtime download.** On first connection, the launcher downloads the compiled
  tensorViz runtime from this repository's GitHub Releases over HTTPS. Before
  extracting it, the launcher checks the archive's size and SHA-256 digest
  against `runtime-lock.json` and runs nothing if they differ. The cached
  archive is checked again on every launch.
- **Local host.** Each connection extracts the runtime into a private temporary
  directory and removes it when the connection ends. The host talks to your
  coding client over stdio as a local MCP server.
- **Your model code.** Capturing a graph executes your model's Python code
  locally, after you approve tensorViz's permission prompt. Approved environment
  setup can create Python environments and install packages.
- **Source.** This repository contains the launcher, plugin manifests and skill.
  The compiled runtime's source code is not public.

See [privacy](PRIVACY.md) for the network services involved and the data that
stays on your machine.
