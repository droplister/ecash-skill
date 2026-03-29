# eCash Development Skill for Claude Code

A Claude Code skill that enables AI-assisted development on [eCash](https://ecash.com) -- a Bitcoin hard fork with BIP300/301 (Drivechains) active.

## What This Does

eCash is new (launching July 2026) but built entirely from known parts. This skill bridges the gap -- it gives Claude the domain knowledge, codebase maps, and gotchas needed to work on eCash software productively.

Without this skill, Claude gives generic Bitcoin advice that's often wrong for eCash (e.g., "yes, modify L1" when the correct answer is "never touch L1, build a sidechain").

## Install

Copy the `ecash/` directory to your Claude Code skills folder:

```bash
# Personal (all projects)
cp -r ecash/ ~/.claude/skills/ecash/

# Or project-specific
cp -r ecash/ .claude/skills/ecash/
```

Claude will auto-load it when working on eCash, drivechain, sidechain, or BIP300/301 code. Or invoke manually with `/ecash`.

## What's Inside

| File | Lines | Purpose |
|------|-------|---------|
| `SKILL.md` | 69 | Entry point: bridging from known concepts, behavioral approach, stack diagram |
| `concepts.md` | 90 | BIP300/301 protocol, voting mechanics, spec vs code values |
| `codebase.md` | 169 | 3-layer sidechain pattern, persona table, backend↔frontend pairing |
| `grpc.md` | 84 | 4 gRPC services, 24 RPCs, data flows, enforcer CLI |
| `building.md` | 103 | Quick start, sidechain template, Rust + Flutter code patterns |
| `troubleshooting.md` | 89 | Decision tree, common errors, regtest setup, testing |
| `gotchas.md` | 71 | 10 myths Paul Sztorc corrects + 16 dev mistakes from 182K Telegram messages |
| `scripts/` | 6 files | Stack health check, gRPC type lookup, sidechain scaffold, deposit test, L1 diff, repo status |

## How It Was Built

- Read 20+ Sztorc blog posts, 4 PDFs, all ecash.com pages, BIP300/301 from GitHub source
- Mined 182K Telegram messages (7.5 years of Drivechain Talk) + 3.2K Dragons Den messages
- Cloned and explored 6 key repos with parallel code analysis agents
- Fact-checked every claim against source code and recency-weighted chat history
- Eval'd with 23 test prompts across easy, hard, and script-surfacing categories
- Corrected 3 myths from secondary sources (multisig, 6-month, invalidateblock)
- Found and fixed spec-vs-implementation divergence (BIP300 says 26,300/13,150, code uses 10/5 for testing)

## Key Repos (github.com/LayerTwo-Labs)

| Repo | Language | Purpose |
|------|----------|---------|
| `bip300301_enforcer` | Rust | BIP300/301 enforcement middleware |
| `drivechain-frontends` | Dart/Flutter + Go | All desktop GUIs + sidechain orchestrator |
| `plain` | Rust | Blank sidechain template (fork this) |
| `thunder-rust` | Rust | Most mature sidechain (scaling) |
| `cusf_sidechain_proto` | Protobuf | gRPC interface definitions |
| `bitcoin-patched` | C++ | L1 (Bitcoin Core v29.2 with 11 files changed) |

## License

MIT
