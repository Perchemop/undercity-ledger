# Current Model Map — The Undercity Ledger

Which models and tools do which work (guide §2.4.4, §5.2). Free-tier only;
no unapproved providers; no local model hosting unless the owner directs.

| Role | Model/provider | Cost category | Notes |
|------|----------------|---------------|-------|
| Orchestrator (chat, planning) | OpenCode runtime, session default (failover routing; NVIDIA NIM family per machine config) | free tier | planning/research only, no implementation |
| Coder (task execution) | same OpenCode session / assigned subagents | free tier | one bounded slice per task |
| Reviewer | subagent on NVIDIA models (explicit model passed) | free tier | read-only PR review |
| Researcher | OpenCode webfetch/websearch on public URLs | free | summaries + URLs only |
| Docs lookup | context7 MCP (`/godotengine/godot-docs`) | free | engine/library docs; owner directive 27/12/2026: use context7 for all code lookups |
| Cross-session state | trail CLI 0.32.0, learnings committed in-repo | free | owner directive 27/12/2026 |

Recorded 2026-12-27 (owner decision Q5): jcode v1.12.0 (770a7a7be), 91
skills installed, all loaded. Runtime updated 28/12/2026: **OpenCode** —
the owner switched back from jcode because jcode kept stalling and
locking out use (guide §Runtime); the Q5 jcode record is kept as history.
Update this table when routing changes.
Record model/tool cost category in task evidence where relevant (guide
§5.2.6).
