---
name: knowledge-research
description: Search the project's local MD knowledge base (common references, MD_research literature, PDFs) and cite file/page evidence. Use for molecular dynamics, force fields, LAMMPS/PLUMED, and project-specific algorithms.
---

# Local Knowledge Research

Repository: `/data/users/lmj/md_research`. Use local sources for project conventions and theory; use web primary sources for independent/current checks. Neither source type replaces scientific verification.

1. **Inventory, then narrow.** List `knowledge/references/common/`; read relevant engineering guidance. For MD work inventory `MD_research/` and relevant `ref/`. Do not ingest the full corpus or scan every large PDF on every turn. Sources may contain expert designs, proposals and errors; “latest local document” is not automatically the truth.
2. **Discover current tool schema.** In the current session freesearch exposes `search`, `ask`, `exec`; PDF reading is `exec` with `doc.read(source,{start,length})`. Older documentation may show `read_doc`; use it only if actually exposed. Never claim tool use from a remembered name.
3. **Retrieve original passages.** Prefer `doc.read` for an absolute local path under configured `SEARCH_MCP_DOCUMENT_ROOT` (`knowledge/references/` here), paginate through relevant page context, and record file/page/equation and a short original quote. The text helper is `bash tools/search_knowledge.sh 'pattern' narrow/directory`: rg for text; PDF text only when `pdftotext` is on PATH. Load `env.sh` before judging installed tools. A “PDF contents were not searched” message is a limitation, not evidence of no matches.
4. **MinerU extraction route.** For PDF-to-Markdown or OCR requests, load `skills/tools/pdf-converter/SKILL.md` and `env.sh`; the project provides `mineru-open-api`. Both extraction modes upload documents to MinerU's online API. Use an explicit output filename containing the page range. `flash-extract` supports quick reading; `extract` requires an API token for precision output. In the 2026-12-01 probe, flash preserved Chinese text/code/tables and some LaTeX but corrupted a random-force equation and replaced plots with placeholders. See `reports/pdf_mineru_setup/solution-report.md`; this is an additional extraction route, not a whole-corpus search index or formula certification.
5. **Check formulas.** Text extraction can omit symbols, change order or flatten fractions/superscripts. Verify critical equations against the PDF page image or an independent original representation. If render/OCR or an equivalent original is unavailable, record the exact page/formula as unverified and do not reconstruct it as a fact. LaTeX output or successful PDF text reading does not establish OCR/formula accuracy.
6. **Judge retrieval.** Separate filename hit, relevant passage, verified equation and reproducible implementation evidence. Record query, route, filters, failed commands and coverage. Multi-engine web fusion is not a local vector index. Do not claim BGE/FAISS/BM25/reranking without inspecting an actual index/pipeline and measuring a labeled query set.
7. **Use the evidence.** Save source statement, interpretation, applicability and requirement/module implication in the task literature review. Resolve conflict with equations, provenance and original sources rather than automatically trusting an internal report or a search ranking.

Example of the current document call (inside freesearch `exec`):

```js
await doc.read("/data/users/lmj/md_research/knowledge/references/MD_research/selected.pdf", {start: 0, length: 3000})
```

This is API syntax, not a claim that `selected.pdf` exists. If PDF access fails, record the failed call and try available text/render routes; unreadable material remains a gap.
