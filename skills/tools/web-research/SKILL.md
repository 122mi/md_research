---
name: web-research
description: Find current documentation, releases, papers, and error fixes with the freesearch MCP, verify pages, and cite dated sources. Use for up-to-date facts not covered by the local knowledge base.
---

# Web Research with MCP

Discover the tool schema in the current session; project documentation may describe an older server. Prefer primary papers, official manuals, actual upstream source and dated releases over summaries.

## Current routing

- `freesearch.ask`: small factual lookups. Verify any material claim in original evidence.
- `freesearch.search`: discovery across live web/academic scopes, cache or source catalog. Use the actually exposed filter names (`domains`, `scope`, `sources`, `max_age_hours`, etc.), not obsolete `include_domains` arguments.
- `freesearch.exec`: call `web.fetch`, `web.fetchBatch`, `web.research`, `web.compare`, `doc.read`, `scholar.graph/fulltext/integrity`, or catalog APIs as actually exposed. These helpers are not separate MCP tools in this session.
- Fallback `websearch.web_search` and `websearch.fetch_page` when primary discovery errors or returns poor/no recall. A technically successful response with irrelevant/empty results is insufficient.

Example (inside freesearch `exec`):

```js
await web.fetch("https://docs.lammps.org/fix_brownian.html", {maxAgeHours: 0})
```

## Evidence procedure

1. Phrase queries around the exact model/property/API gap; use synonyms and multiple routes when necessary. Filter authoritative domains when useful, but broaden if filtering hurts recall.
2. Search results/snippets are discovery only. Fetch the original page or paper body before using numbers, compatibility or derivations; cite stable URL/DOI and relevant section/page/equation or source commit/file/line. Check retrieved date separately from uncertain publication metadata.
3. For current information use supported freshness/cache controls; do not assume a cache TTL from historical README claims. Record actual response provenance, engine failures and missing coverage.
4. Read mathematical content carefully. Reader-mode HTML and PDF text may strip display equations; a page fetch with surrounding prose is not equation verification. Use original math markup/PDF image/independent primary representation, or keep the equation unresolved.
5. For scholarly work confirm title/authors/identifier and original assumptions; use citations/integrity tools when material. Separate source statement, interpretation and candidate implication.
6. Log failures and bounded retries; switch route rather than repeatedly exhausting a rate-limited engine. Preserve exact query/call/result in task evidence. If no original can be obtained, state the limit and continue unrelated work without inventing a conclusion.

Local PDF reading through `doc.read` is valid freesearch use; see `knowledge-research` for `SEARCH_MCP_DOCUMENT_ROOT`. External discovery does not decide the physical goal or certify a code module. Ordinary edits answerable from project sources do not require web search.
