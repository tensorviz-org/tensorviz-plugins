# tensorViz for coding agents

**Open a local PyTorch model as an interactive graph from Claude Code, Codex or
Cursor: measured tensor shapes, links to source, and a graph diff of what
changed. No torch.export or ONNX conversion needed.**

![Graph diff in tensorViz comparing a model with HEAD: a ReLU became a GELU, a LayerNorm was added, and a Linear layer grew from 32 to 64 output features](https://raw.githubusercontent.com/tensorviz-org/tensorviz-plugins/main/docs/images/graph-diff.png)

## Quick install

Claude Code:

```sh
claude plugin marketplace add tensorviz-org/tensorviz-plugins
claude plugin install tensorviz@tensorviz-standalone --scope user
```

Codex:

```sh
codex plugin marketplace add tensorviz-org/tensorviz-plugins --sparse .agents/plugins --sparse plugins/tensorviz
codex plugin add tensorviz@tensorviz-standalone
```

Then start a new chat in your model project and ask: “Use tensorViz to open my
PyTorch model and show its graph.” For Cursor, opencode, Windows and requirements,
see the sections below. Prefer your editor? The same graph is in the
[VS Code extension](https://marketplace.visualstudio.com/items?itemName=tensorviz.tensorviz-vscode),
also on [Open VSX](https://open-vsx.org/extension/tensorviz/tensorviz-vscode).

## Contents

- [Requirements](#requirements)
- [Download](#download)
- [Install in Codex](#install-in-codex)
- [Install in Claude Code](#install-in-claude-code)
- [Install in Cursor](#install-in-cursor)
- [Install in opencode](#install-in-opencode)
- [Use tensorViz](#use-tensorviz)
- [External services and local data](#external-services-and-local-data)

tensorViz lets your coding agent show a local PyTorch model as an interactive
graph. See how tensors move between layers, inspect their measured shapes, and
refresh the graph after editing your model.

**Choose your app:** [Codex](#install-in-codex) ·
[Claude Code](#install-in-claude-code) · [Cursor](#install-in-cursor) ·
[opencode](#install-in-opencode)

This release supports **macOS ARM64/x64, Linux glibc x64/ARM64, and native Windows x64/ARM64 in Codex**. The plugin runs locally and does
not require the tensorViz VS Code extension or a separate Node.js installation.

## Requirements

- A platform pinned in the release catalog: **macOS ARM64/x64; Linux x64
  glibc 2.31+ or ARM64 glibc 2.35+; Windows x64/ARM64**. Linux also needs
  `/usr/bin/python3`, `curl`, `sha256sum` and `tar`. Windows uses the separate
  architecture-specific **Codex** entry described in [installation notes](docs/installation.md#windows-codex).
  Windows Claude Code/Cursor and musl are not supported by this catalog.
  Runtime startup and model capture are separate capabilities; availability of
  matching PyTorch wheels/model dependencies is not guaranteed. CUDA remains unverified.
- **CPython 3.12** with compatible PyTorch and your model's dependencies, or
  tensorViz's managed Python setup when no compatible environment is available.
- A local PyTorch model project and **Codex, Claude Code or Cursor** with plugins
  enabled. Your coding client's account and tool permissions still apply;
  tensorViz does not require its own account or provider API key.
- Internet access for the initial runtime download and any approved Python setup.

The launcher selects the **MCP execution host** with `uname`, not the desktop
showing your client. Remote browser links require forwarding from that host; SSH
environment variables do not select a desktop runtime.

## Download

**Codex and Claude Code users can install directly** with the commands below.
A complete catalog ZIP is also available for local marketplace installation.

For a manual download, open the
[Releases page](https://github.com/tensorviz-org/tensorviz-plugins/releases),
choose a version, expand **Assets**, and download the ZIP for your app.
The links below are for **[1.0.5](https://github.com/tensorviz-org/tensorviz-plugins/releases/tag/v1.0.5)**:

| Client | Plugin download | Installation |
| --- | --- | --- |
| Codex | [tensorviz-catalog-1.0.5.zip](https://github.com/tensorviz-org/tensorviz-plugins/releases/download/v1.0.5/tensorviz-catalog-1.0.5.zip) | [Codex instructions](#install-in-codex) |
| Claude Code | [tensorviz-catalog-1.0.5.zip](https://github.com/tensorviz-org/tensorviz-plugins/releases/download/v1.0.5/tensorviz-catalog-1.0.5.zip) | [Claude Code instructions](#install-in-claude-code) |
| Cursor | [tensorviz-cursor-1.0.5.zip](https://github.com/tensorviz-org/tensorviz-plugins/releases/download/v1.0.5/tensorviz-cursor-1.0.5.zip) | [Cursor instructions](#install-in-cursor) |

The catalog ZIP contains the local marketplaces and both client directories.
Extract it into a persistent directory, for example `~/tensorviz-catalog-1.0.5`.
The separate `tensorviz-1.0.5.zip` and Cursor ZIP contain single plugins,
not catalogs; do not pass those to `plugin marketplace add`. See
[local installation](docs/installation.md#install-from-a-local-repository).

The compiled runtime downloads automatically on first connection. You do not
need to download or unpack the separate `tensorviz-runtime-…tar.gz` release asset.
The launcher checks its pinned SHA-256 digest before use and caches the verified
archive for later connections. On native Windows, the plugin's launcher also
downloads the `tensorviz-bootstrap-…exe` asset once and checks its pinned SHA-256
before every start. No source checkout, build tools, Node.js or VS Code
installation is needed to use the compiled plugin. The public distribution
repository and archives contain only the audited launcher and integration;
the core source and its Git history are excluded. Browser-delivered JavaScript remains inspectable, and
binaries can be reverse engineered. A GitHub release does not imply an official
client marketplace listing.

## Install in Codex

1. Install or update the [Codex CLI](https://developers.openai.com/codex/cli/).
   It must be available as `codex` in your terminal, including when you use the
   Codex desktop app.
2. Open a terminal on the machine where Codex executes, including the Linux
   server for an SSH session. Run these commands one at a time:

   ```sh
   codex plugin marketplace add tensorviz-org/tensorviz-plugins --sparse .agents/plugins --sparse plugins/tensorviz
   codex plugin add tensorviz@tensorviz-standalone
   ```

   The first command adds tensorViz's plugin catalog; the second installs tensorViz.
   The two `--sparse` paths make Codex fetch only the catalog file and this
   plugin instead of the whole repository and its history. If your Codex CLI
   rejects `--sparse`, update it, or leave both options out.

3. Check the installation:

   ```sh
   codex plugin list --marketplace tensorviz-standalone
   ```

   Confirm that tensorViz is installed and enabled.
4. Open your model project in Codex and start a **new chat**. If the plugin does
   not appear, restart Codex and check its plugin settings.
5. Use the [example prompt below](#use-tensorviz) and complete any permission or
   environment setup prompts.

Installation is for your Codex user profile, so you can use the plugin across
projects. Keep only one tensorViz connection enabled in that profile. If you
previously installed the extension companion or a manual tensorViz MCP server,
disable that connection before using this plugin. See the
[official Codex marketplace guide](https://developers.openai.com/plugins/build/plugins).

## Install in Claude Code

Install or update [Claude Code](https://code.claude.com/docs/en/setup) first.
Open a terminal on the MCP execution host, then run:

```sh
claude plugin marketplace add tensorviz-org/tensorviz-plugins
claude plugin install tensorviz@tensorviz-standalone --scope user
```

The first command adds tensorViz's plugin catalog; the second installs it for
your user account, so it is available across projects.

Alternatively, inside an interactive Claude Code session, run:

```text
/plugin marketplace add tensorviz-org/tensorviz-plugins
/plugin install tensorviz@tensorviz-standalone
```

Choose **user** scope if prompted to make the plugin available across projects.
Start a **new Claude Code session** in your model project, then use the
[example prompt below](#use-tensorviz). Use `/plugin` to check that tensorViz is
installed and enabled. Disable any older tensorViz plugin or manual MCP connection
so only one host is active. These instructions cover Claude Code; they do not
establish Claude Cowork support. See
[Claude Code's plugin guide](https://code.claude.com/docs/en/discover-plugins).

## Install in Cursor

Use the **Cursor ZIP** linked above. Its launcher configuration is different
from the Codex/Claude package. Install or update [Cursor](https://cursor.com/downloads)
first.

1. Download `tensorviz-cursor-1.0.5.zip` to your Downloads folder.
2. Keep the ZIP file in Downloads. Open the macOS **Terminal** app and, for a
   fresh installation, run:

   ```sh
   mkdir -p "$HOME/.cursor/plugins/local/tensorviz"
   unzip "$HOME/Downloads/tensorviz-cursor-1.0.5.zip" \
     -d "$HOME/.cursor/plugins/local/tensorviz"
   ```

   The extracted folder should directly contain `plugin.json`,
   `.cursor-plugin/plugin.json`, `scripts/`, and `skills/`. If you already have
   tensorViz installed, follow the [update instructions](docs/installation.md#update-or-remove)
   instead of extracting over its existing files.
   These commands create Cursor's local plugin folder and unpack tensorViz into
   it. If you downloaded a different version, replace `1.0.5` in the command
   with that version.
3. Restart Cursor or press **Command + Shift + P** and run
   **Developer: Reload Window** from the Command Palette.
4. Open **Customize** and check for tensorViz's `model-workflow` skill and MCP
   server. Local plugin imports must be allowed by your account or organization;
   a marketplace installation with the same name takes precedence over a local copy.
5. Open your model project, start a **new Agent chat**, and use the
   [example prompt below](#use-tensorviz).

Cursor's [local plugin guide](https://cursor.com/docs/plugins#test-plugins-locally)
describes this import flow. Graph display can use a local browser when the client
cannot display the Model graph panel. Check [support](SUPPORT.md) for this
release's compatibility limits.

## Install in opencode

opencode has no plugin format, so the Claude Code/Codex plugin in this
repository includes a setup script for it. The script works on macOS and Linux
and needs Node.js to run; the server it registers does not. Clone this
repository, register the plugin for your model project, then download and verify
the runtime before the first connection:

```sh
git clone https://github.com/tensorviz-org/tensorviz-plugins.git
node tensorviz-plugins/plugins/tensorviz/scripts/install-opencode.cjs --project /path/to/your/model --write
sh tensorviz-plugins/plugins/tensorviz/scripts/launch.sh --prepare-runtime
```

The script adds a local `tensorviz` MCP server to the project's opencode config
and links the `model-workflow` skill under `.opencode/skills/`. Omit `--write` to
preview the changes, pass `--global` instead of `--project` for your user
config, and add `--remove` to delete only tensorViz entries. The prepare command
matters because opencode gives a local server 30 seconds to start, which a first
download on a slow network can exceed. Restart opencode, check with
`opencode mcp list`, and use the [example prompt below](#use-tensorviz).

The config points into the clone, so keep it in place. After
`git -C tensorviz-plugins pull`, run the prepare command again. This setup was
checked with opencode 1.15 on macOS, up to `opencode mcp list` showing the
server connected; agent sessions in opencode have not been verified.

## Included integration

The plugin ships the `model-workflow` skill and a local MCP server with **31
tools**: 27 agent tools and four tools reserved for the Model graph app. See the
[tool inventory and integration boundaries](BUILD.md#tools-and-integration-boundaries).
There are no separate bundled slash commands. Claude Cowork and other clients
have not been verified for this release.

## Use tensorViz

After installation, start a new chat in the folder containing your model and ask:

> Use tensorViz to open my PyTorch model, capture its saved example input, and
> explain the tensor shapes. Show the graph, then refresh it after my saved edit.

For a project with multiple models, include the file, class, and known input:

> Use tensorViz to open `models/mlp.py`, class `MLP`, with a CPU float32 input of
> shape `[1, 16]`. Show the graph and explain the input and output shape of each layer.

Replace that example file, class, and shape with your model's actual values.

On first use:

1. Review tensorViz's permission prompt. Capture executes your local model code;
   the disclosed permission also covers supported environment setup and dependency
   repair across projects. Your client's own tool permissions still apply.
2. Select a compatible **Python 3.12** environment if asked. If none is available,
   supported managed setup can provision Python and dependencies under your
   tensorViz permission. Model-specific packages and assets may still need setup.
3. Confirm any missing constructor arguments or example inputs. An existing
   `tensorviz.toml` recipe is reused; otherwise setup can save a recipe for later.
4. Wait for capture to finish. Ask for the **Model graph** panel when supported,
   or open the local browser link returned by tensorViz. A source preview alone
   does not contain measured tensor shapes.

**You'll know it worked when** the agent reports a successful capture and shows
your model graph with measured input and output shapes on its layers.

Then try:

- “Explain the layer I selected and its input/output tensor shapes.”
- “I saved a change to the model. Refresh the graph using the same example inputs.”
- “Use the capture evidence to help me debug this tensor shape mismatch.”

A capture describes the chosen input and execution, not every possible path.
Keep private graph links out of public issues and messages.

See [troubleshooting, updates, and removal](docs/installation.md),
[runtime installation details](BUILD.md), [privacy](PRIVACY.md), [terms](TERMS.md),
[security](SECURITY.md) and [support](SUPPORT.md). The integration's license does not establish licensing
for third-party components inside the compiled runtime.

## External services and local data

The launcher downloads the compiled runtime from GitHub Releases. Approved Python
setup can contact Python/package providers to install the selected environment and
dependencies. Imported model code may contact its own services. The bundled tldraw
production-trial renderer can send license-usage information to tldraw; this does
not include canvas content. Graph evidence returned through MCP enters the coding
client and may enter its model-provider conversation. TensorViz does not operate a
cloud ingestion service. Recipes, captures, runtime caches and permission records
remain on the user's machine until removed. See [privacy](PRIVACY.md) for details.

