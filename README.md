# Self-Hosted Assistant — Starter Skills

A small, free set of **agent skills** for anyone running their own private AI
assistant (self-hosted on a homelab, a VPS, or wired into Claude Code). These
are the kind of quietly-useful building blocks that make a personal assistant
feel like *yours*: back itself up, capture your ideas, search your notes, and
review its own activity.

Every skill here is a single `SKILL.md` (plus a tiny script where needed),
MIT-licensed, and written to be **adapted, not just copied** — placeholders are
marked `<LIKE_THIS>`.

> 💡 These four are the free starter set. They're pulled from a larger,
> battle-tested build — a fully self-hosted Telegram AI assistant with MCP
> integrations, cron automations, multi-model delegation, and an ops runbook of
> every failure mode I hit and fixed. If you want the whole thing end-to-end,
> see **[the full guide + kit »](https://quietdaemon.gumroad.com)** — now available.

> Part of **quietdaemon** — tools for assistants that run quietly on your own box.

## The skills

| Skill | What it does |
|---|---|
| [`agent-backup`](skills/agent-backup/) | Snapshot your agent's config (skills, persona, settings) to a private git remote on a schedule — secrets excluded by an allowlist `.gitignore`. Rebuild a dead box in minutes. |
| [`idea-inbox`](skills/idea-inbox/) | `/idea ...` → instantly append a timestamped note to a backlog file and commit it. Capture-first, zero friction, never lose a thought. |
| [`vault-query`](skills/vault-query/) | Let your assistant search a local Markdown/Obsidian "second brain" via an MCP filesystem server — with the freshness + search-scope gotchas already solved. |
| [`nightly-reflection`](skills/nightly-reflection/) | Read and summarize the nightly self-review logs a reflection cron writes, so your assistant can learn from its own patterns over time. |

## Security fix: `agent-backup` 1.0.1 (2026-12-10)

Version 1.0.0 did not back up its own `.gitignore`. If you restored from one of those
backups and put your `.env` back, the next backup could commit it. Version 1.0.1 backs
up the rules file and refuses to run when `.env` is not ignored.

If you use 1.0.0, copy the new `backup.sh` and add `!/.gitignore` to your rules. If you
have ever restored from a backup, follow [Restoring](skills/agent-backup/SKILL.md#restoring)
to check whether a key was committed.

## How to use a skill

1. Copy the skill's folder into your agent's skills directory
   (`~/.claude/skills/` for Claude Code, or your self-hosted agent's skills dir).
2. Open its `SKILL.md`, replace every `<PLACEHOLDER>`, and wire up any script
   path / git remote it references.
3. Reload your agent so it discovers the skill.

Each `SKILL.md` has its own setup notes and a **Pitfalls** section — read those;
they're the parts that took real debugging to learn.

## License

MIT © 2026 Kyle Welch — see [LICENSE](LICENSE). Use them, change them, ship them.
