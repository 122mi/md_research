# Selected Module Flow

Show the complete ordered execution path for the agreed task. The flow is composed from selected modules; it does not need to reproduce the entire catalog.

| Order | Catalog ID | Module / API | Inputs / outputs | State mutations | Preconditions and errors | Refresh / downstream effects | Source file | Test ID |
|---:|---:|---|---|---|---|---|---|---|

Map each execution row to retained/modified/replaced/added/split/reordered behavior and explain the concrete change. Link preprocessing fields and source/test evidence, including force-time levels and MTS cadence. Do not infer nested r-RESPA from respa1/2 names.

## Loop and control flow

Document initialization, loop entry, per-step control, loop exit, and failure behavior. Mark force, stress, neighbor, box, constraint, and image-state refresh points only where they apply to selected modules.

## Flow diagram

Add a Mermaid diagram or concise pseudocode matching the table. Label any unresolved choice; do not show an unresolved operation as implemented behavior.

## Candidate flow variants and operator splitting (when applicable)

| Variant / operator | Definition or named flow in the source | Changed/inserted/removed/split/reordered modules | State/interface impact | Force/stress/neighbor/constraint calls | RNG draws | Cost/complexity notes |
|---|---|---|---|---:|---:|---|

For named variants such as `ABAB` or `OBAB`, state the source document's meaning and show the concrete module sequence. Explain why the selected variant matches the BD model and where constraints, pressure/box updates, COM handling, PBC wrapping, neighbor rebuilds, and image updates occur. Record rejected variants and reasons. If the sequence is also a mathematical operator splitting, define the operators separately; do not label it higher order or reversible without evidence.
