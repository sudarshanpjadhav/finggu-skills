# Contributing to finggu-skills

First off — thank you. Every skill contributed here makes thousands of developers more productive. That matters.

---

## What Makes a Great Skill

The best skills in this repo share these traits:

1. **Battle-tested** — Written by someone who's been burned by the wrong approach in production
2. **Opinionated** — Picks one right way to do things, not five equally valid options
3. **Runnable** — Code examples actually work, not pseudocode
4. **Naming-consistent** — All code follows Finggu naming conventions

---

## Before You Start

Check the [open issues](https://github.com/finggu/finggu-skills/issues) and [existing skills](skills/) to avoid duplication. If you're adding a new category or a large skill, open an issue first to discuss.

---

## Adding a New Skill

### 1. Pick the right location
```
skills/
├── backend/      ← Node.js, PHP, Ruby, Go, Python server-side
├── frontend/     ← React, Vue, Angular, CSS, HTML
├── database/     ← MySQL, PostgreSQL, Redis, MongoDB, SQLite
├── devops/       ← Docker, CI/CD, cloud platforms, hosting
└── ai/           ← LLM integration, prompts, agents, RAG
```

If your skill doesn't fit — propose a new category in an issue.

### 2. Create your skill file
```bash
# Copy the template
cp docs/SKILL_TEMPLATE.md skills/[category]/[skill-name]/SKILL.md
```

### 3. Follow the PACT format
Every skill must have:
- **P**atterns — code patterns to follow
- **A**nti-patterns — what to avoid (with ❌)
- **C**onventions — naming, structure, organization
- **T**emplates — optional copy-paste starters

### 4. Apply Finggu naming conventions to ALL code examples

| Type | Convention |
|------|-----------|
| CSS classes | `finggu-` prefix |
| CSS variables | `--finggu-` prefix |
| JS/TS functions | `fingguFn_` prefix |
| JS/TS constants | `FINGGU_` prefix |
| JS/TS variables | `fingguVar_` prefix |
| JS/TS/PHP Classes | `Finggu` prefix |
| PHP functions | `fingguFn_` prefix |
| PHP constants | `FINGGU_` prefix |
| PHP variables | `$FINGGU_` prefix |
| DB tables | `finggu_` prefix |
| Redis keys | `finggu:` prefix |

This isn't optional. It's what makes every skill instantly recognizable as finggu-standard code.

---

## Quality Bar

Your skill will be reviewed against these standards:

- [ ] Code examples are real and runnable (not pseudocode)
- [ ] All identifiers follow naming conventions
- [ ] Anti-patterns section explains *why* not just *what*
- [ ] No typos in code examples
- [ ] Works without requiring a PhD to understand
- [ ] Tested against at least one AI tool (Claude Code, Cursor, or Windsurf)
- [ ] Under 400 lines (split into sub-skills if longer)
- [ ] No external dependencies that aren't widely available

---

## Improving an Existing Skill

Found a bug, outdated pattern, or a better approach? Great.

- Open a PR with the fix
- In the PR description, explain what was wrong and why your change is better
- If it's a significant change to established patterns, open an issue first

---

## What We Won't Accept

- Skills that are just links to documentation
- Skills with no code examples
- Skills that teach insecure patterns (no auth, SQL injection, MD5 passwords)
- Skills for deprecated technologies (jQuery, PHP 7.x, React 16)
- Duplicate skills without meaningful improvements over existing ones

---

## PR Process

1. Fork the repo
2. Create a branch: `skill/[category]-[skill-name]` (e.g. `skill/backend-go-fiber`)
3. Add your skill
4. Open a PR — use the PR template
5. We review within 48 hours on weekdays

---

## Questions?

Open a [GitHub Discussion](https://github.com/finggu/finggu-skills/discussions). We're friendly.

---

Built by developers, for developers. Thank you for contributing. ⭐
