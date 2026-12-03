---
name: model-workflow
description: Get measured facts about a local PyTorch nn.Module from a TensorViz capture - tensor shapes entering and leaving any submodule, per-module parameter counts, and where a shape mismatch starts - without writing forward hooks or reading every file. Use when debugging shape errors, answering architecture questions, or checking what a model change did. Skip it for text, docstring or config edits that don't affect tensors, conceptual questions, and code with no local model.
---

# TensorViz model workflow

TensorViz runs one forward pass and records every submodule call: its input and
output tensors (ids and shapes) and its parameter count. Use it **instead of** writing
your own hook script or reading every file to trace shapes, not on top of that. Trust
the facts it reports; don't re-derive them by hand or re-run Python to double-check
them.

## When it pays off

- "What shape goes into X?", "How many parameters does Y have?" for a model spread
  over several files or with configs that derive sizes.
- A shape error whose cause isn't obvious from the traceback.
- Checking an edit to model code: what it changed in parameters, shapes and calls,
  measured against the model before the edit (see below).

Skip it when the traceback or a quick read already gives the answer, for edits that
don't touch tensor code, and for conceptual questions. Don't capture only to show a
graph the user didn't ask for.

## Fast path (usually one TensorViz call)

`open_graph` checks the environment itself, so you don't need `list_models` or
`get_execution_environment` first.

1. **Find the target.** If `tensorviz.toml` exists, pick the profile for the model in
   question. Its `model = "pkg.module:Class"` gives `file` (`pkg/module.py`) and `cls`.
   A `factory` profile builds the model with a function, but `cls` is still the class
   from `model`, never the factory function: for `model = "models.vit:VisionTransformer"`
   with `factory = { file = "recipes.py", callable = "make_vit" }`, pass
   `file: "models/vit.py"`, `cls: "VisionTransformer"` and the profile name.
2. **Capture and read in one call.** Call `open_graph` with `workspaceRoot`, `file`,
   `cls`, `profile`, `interpreter` set to `<workspaceRoot>/.venv/bin/python` when that
   exists (or the Python the project clearly uses), and `focus`: every module you need,
   as exact paths such as `["blocks.2", "head"]`, or a qualified type such as
   `"pkg.layers.Block"` for all of its instances. When the capture is ready
   (`status: "ready"`), `modelContext.modules` lists each module's calls in run order,
   each with `parameterCount` and its input and output tensors (`id` and `shape`). A
   module that runs several times, or is registered under several `paths`, shows every
   call. A container that never runs itself, such as an `nn.ModuleList`, is followed by
   its direct children. `unmatchedFocus` names values that matched nothing. The
   response also has `summary`: `modelId`, `revision`, capture facts, `flow` (how the
   top-level blocks connect and which tensors pass between them) and `highlights`
   (dtype changes, large tensors, device moves, modules never called, parameters never
   read). Without `focus`, `summary` also lists the top-level modules.

   If the status isn't `ready`, follow `nextAction`: call `open_graph` with exactly its
   `arguments` (they carry the `requestId`), filling only its `requiredArguments`.
   Calls with that `requestId` keep your `focus`; add `focus` again only when
   `nextAction` starts a new request. Don't start a new request for the same model.
   - `poll`: repeat only while the status stays `opening`.
   - `select_environment`: when the model's folder has one environment, the
     arguments already include its `candidateId`.
   - `use_installed_versions`: the project pins versions (for example an old
     `torch==2.0.0`) that differ from what is installed. Call it once; it installs
     nothing and capture-library checks still apply.
   If your client shows MCP progress, pass `waitMs: 600000` so a long capture
   returns finished in one call instead of several polls.
3. **More modules later.** Call `get_model_context` with `modelId` and `revision` from
   `models[0]` and a list of paths as `focus`, so one call covers all of them. Raise
   `maxBytes` (up to 100000) when `omitted` is not zero. Without `focus`, repeated
   layers appear once as a group like `blocks.{0-23}` and a large model's result covers
   only its first few modules, so always pass `focus` on large models. For structure
   one level down, call `get_graph` with `parent` (a node id from `flow`) or `depth`: it
   returns compact nodes and the connections between them.

**Data flow.** A consumer's input tensor has the same `id` as the output of the module
that produced it. Match ids to see which module's output feeds which input instead of
tracing the code by hand. Tensors computed between modules (for example by `torch.cat`
or `.mean()`) get new ids.

**A failing forward pass is still useful.** `open_graph` then returns `status:
"failed"` with the model's error and the `focus` facts of a partial capture of every
call up to the failure; `get_model_context` reads more of it. Compare the recorded
shapes to find where sizes diverge. Fix the model; don't install packages or change
inputs to hide the error.

## Check what an edit changed

When you change tensor code (layers, sizes, forward logic, configs that set them),
capture before the edit if you haven't yet, then after saving call `open_graph`
again with the same arguments. Its `summary.change` compares the new capture with
the one before:

- `lines`: the total parameter count and the model output first, then each module
  that changed (added or removed, call count, parameter count, operations, tensor
  shapes). Repeated layers share one line, such as `blocks.{3-5}.norm: added`.
- `changedFiles`, and `setupChanged` when the profile or inputs differ as well.

Check the lines against the change you meant to make before you finish, for example
"parameters +272 only in blocks.1, output unchanged". An unexpected line is a bug to
fix: a module now called twice, an added layer that is "not called", a changed output
shape or dtype. Without `change` there was no earlier capture of this model in this
session. `compare_captures` (ids from `list_captures`) has the full per-module
comparison. `open_graph_diff` shows source changes on the graph when the user wants
to see them; it measures nothing.

## When the capture can't run

If `open_graph` still reports a setup or environment problem after one sensible fix
(for example missing packages, an incompatible Python, or no saved inputs you can
find in the repository), stop using TensorViz for this task. Say in one sentence what
blocked it, then continue with your normal tools. Don't loop through retries.

Without a saved profile, `open_graph` returns `needs_setup` with the constructor and
input fields it needs. If the project has an example-input function, reference it as
`inputs: { factory: { file, callable, kwargs } }`, after reading it; don't invent
inputs. The function may return real model state, such as a cache object for a
streaming step, created on the profile's device.

## Rules that always apply

- Permission: TensorViz asks once for persistent permission. Never approve a
  permission prompt, edit permission records or send an approval on the user's
  behalf. Honor a declined or revoked permission. If the user explicitly asks to
  enable TensorViz after declining, use the `request_permission` action once.
- Use the exact workspace and model file from the task. Don't search arbitrary
  directories for Python interpreters.
- Showing the graph: only when the user wants to see it. Use `open_graph_panel` in
  clients that support MCP Apps, otherwise `open_graph_view` (open its private URL once,
  and keep the URL out of logs and messages; then call it once with `handoffId` and
  `waitMs: 30000` instead of polling). To show or select modules, pass `modulePaths`
  (for example `["encoder", "decoder.layers.0"]`) to `focus_view`, `inspect_nodes` or
  `get_graph`; don't page through `get_graph` looking for node ids.
- Ordinary source edits go through the agent's normal edit workflow.

Finish with the answer or fix, and mention the TensorViz facts you relied on.
