# 🧠 finggu-skills

> **The most comprehensive AI coding skills library for fullstack developers.**  
> Drop-in skills for Claude Code, Cursor, and Windsurf — covering backend, frontend, databases, DevOps, and AI integration.

<div align="center">

[![Stars](https://img.shields.io/github/stars/finggu/finggu-skills?style=for-the-badge&color=FFD700)](https://github.com/finggu/finggu-skills/stargazers)
[![Contributors](https://img.shields.io/github/contributors/finggu/finggu-skills?style=for-the-badge&color=00C9A7)](https://github.com/finggu/finggu-skills/graphs/contributors)
[![License](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen?style=for-the-badge)](CONTRIBUTING.md)

**[Browse Skills](#-skill-categories) · [Quick Start](#-quick-start) · [Contribute](#-contributing) · [Discord](#community)**

</div>

---

## 🤔 What is this?

`finggu-skills` is a curated, community-driven library of **AI coding skills** — structured instruction files that make Claude Code, Cursor, and Windsurf dramatically smarter for real-world fullstack development tasks.

Think of each skill as a **senior developer's brain** for a specific domain — baked into a single Markdown file that your AI coding tool loads automatically.

```
Without a skill:  "Generate a Node.js REST API"
                  → Generic boilerplate. No error handling. No structure.

With a skill:     "Generate a Node.js REST API"
                  → Production-grade. Proper error hierarchy. Rate limiting.
                    Input validation. Logging. OpenAPI docs. The works.
```

---

## ⚡ Quick Start

### Claude Code
```bash
# Clone into your project
git clone https://github.com/finggu/finggu-skills.git .finggu-skills

# Copy the skills you need into .claude/
cp .finggu-skills/skills/backend/node/SKILL.md .claude/node-backend.md
cp .finggu-skills/skills/database/mysql/SKILL.md .claude/mysql.md
```

Or copy the entire `.claude/` bundle (pre-configured for Claude Code):
```bash
cp -r .finggu-skills/.claude/* .claude/
```

### Cursor
```bash
cp -r .finggu-skills/.cursor/rules/* .cursor/rules/
```

### Windsurf / Cascade
```bash
cp -r .finggu-skills/.windsurf/rules/* .windsurf/rules/
```

---

## 📚 Skill Categories

### 🟢 Backend
| Skill | File | What It Does |
|-------|------|--------------|
| Node.js Production API | [`skills/backend/node/SKILL.md`](skills/backend/node/SKILL.md) | Express/Fastify APIs with auth, validation, rate limiting, logging |
| PHP Shared Hosting | [`skills/backend/php/SKILL.md`](skills/backend/php/SKILL.md) | PHP APIs optimized for cPanel, shared hosting, no Composer conflicts |
| REST API Design | [`skills/backend/apis/SKILL.md`](skills/backend/apis/SKILL.md) | Versioning, error standards, pagination, OpenAPI spec generation |

### 🔵 Frontend
| Skill | File | What It Does |
|-------|------|--------------|
| React 19 Components | [`skills/frontend/react/SKILL.md`](skills/frontend/react/SKILL.md) | Production React with hooks, performance, accessibility, testing |
| CSS Architecture | [`skills/frontend/css/SKILL.md`](skills/frontend/css/SKILL.md) | Scalable CSS: BEM, custom properties, responsive, dark mode |
| UI/UX Patterns | [`skills/frontend/ui/SKILL.md`](skills/frontend/ui/SKILL.md) | Forms, modals, data tables, loading states, error boundaries |

### 🟡 Database
| Skill | File | What It Does |
|-------|------|--------------|
| MySQL Mastery | [`skills/database/mysql/SKILL.md`](skills/database/mysql/SKILL.md) | Schema design, indexing, query optimization, migrations |
| PostgreSQL + JSONB | [`skills/database/postgresql/SKILL.md`](skills/database/postgresql/SKILL.md) | Advanced Postgres: JSONB, CTEs, window functions, full-text search |
| Redis Patterns | [`skills/database/redis/SKILL.md`](skills/database/redis/SKILL.md) | Caching, sessions, pub/sub, rate limiting, queue patterns |

### 🔴 DevOps
| Skill | File | What It Does |
|-------|------|--------------|
| CI/CD Pipelines | [`skills/devops/cicd/SKILL.md`](skills/devops/cicd/SKILL.md) | GitHub Actions workflows: test, build, deploy, rollback |
| Docker & Compose | [`skills/devops/docker/SKILL.md`](skills/devops/docker/SKILL.md) | Multi-stage builds, compose stacks, secrets, healthchecks |
| cPanel Deployment | [`skills/devops/cpanel/SKILL.md`](skills/devops/cpanel/SKILL.md) | Deploy Node/PHP apps to shared hosting without root access |

### 🟣 AI Integration
| Skill | File | What It Does |
|-------|------|--------------|
| LLM Integration | [`skills/ai/llms/SKILL.md`](skills/ai/llms/SKILL.md) | Multi-provider AI (OpenAI, Gemini, Groq, Anthropic) with fallback chains |
| Prompt Engineering | [`skills/ai/prompts/SKILL.md`](skills/ai/prompts/SKILL.md) | System prompts, few-shot, chain-of-thought, structured output |
| AI Agents | [`skills/ai/agents/SKILL.md`](skills/ai/agents/SKILL.md) | Multi-agent orchestration, tool use, memory, BullMQ job queues |

---

## 🏆 Why finggu-skills Stands Out

| Feature | finggu-skills | Generic snippets | Other skill repos |
|---------|:---:|:---:|:---:|
| Works with Claude Code | ✅ | ❌ | ✅ |
| Works with Cursor | ✅ | ❌ | ⚠️ partial |
| Works with Windsurf | ✅ | ❌ | ❌ |
| Production-grade patterns | ✅ | ❌ | ⚠️ |
| Security-first by default | ✅ | ❌ | ❌ |
| Real error handling | ✅ | ❌ | ⚠️ |
| Shared hosting support | ✅ | ❌ | ❌ |
| Community contributions | ✅ | ❌ | ✅ |

---

## 🧩 How Skills Work

Each skill is a `SKILL.md` file — a Markdown document that tells your AI coding assistant **exactly how to behave** in that domain.

```
skills/backend/node/
└── SKILL.md          ← Instructions + patterns + code standards
                         loaded automatically by your AI tool
```

Skills follow the **PACT format**:
- **P**atterns — established code patterns to follow
- **A**nti-patterns — what to actively avoid
- **C**onventions — naming, structure, file organization
- **T**emplates — ready-to-use code templates with real logic

---

## 🤝 Contributing

We welcome skills from the community! The best skills come from developers who've been burned by production bugs.

```bash
# 1. Fork the repo
# 2. Create your skill
cp docs/SKILL_TEMPLATE.md skills/your-category/your-skill/SKILL.md
# 3. Fill it out (see CONTRIBUTING.md for guidelines)
# 4. Open a PR — we review within 48 hours
```

📖 Read [CONTRIBUTING.md](CONTRIBUTING.md) for full guidelines.

---

## 📦 Repo Structure

```
finggu-skills/
├── .claude/                    # Pre-bundled skills for Claude Code
├── .cursor/rules/              # Pre-bundled rules for Cursor
├── .windsurf/rules/            # Pre-bundled rules for Windsurf
├── skills/
│   ├── backend/
│   │   ├── node/SKILL.md
│   │   ├── php/SKILL.md
│   │   └── apis/SKILL.md
│   ├── frontend/
│   │   ├── react/SKILL.md
│   │   ├── css/SKILL.md
│   │   └── ui/SKILL.md
│   ├── database/
│   │   ├── mysql/SKILL.md
│   │   ├── postgresql/SKILL.md
│   │   └── redis/SKILL.md
│   ├── devops/
│   │   ├── cicd/SKILL.md
│   │   ├── docker/SKILL.md
│   │   └── cpanel/SKILL.md
│   └── ai/
│       ├── llms/SKILL.md
│       ├── prompts/SKILL.md
│       └── agents/SKILL.md
├── docs/
│   ├── SKILL_TEMPLATE.md       # Template for new skills
│   └── SKILL_SPEC.md           # Skill format specification
├── examples/                   # Example outputs from each skill
├── scripts/
│   └── install.sh              # One-command installer
├── CONTRIBUTING.md
└── LICENSE
```

---

## 🌍 Community

- 🐦 Twitter/X: [@finggu](https://twitter.com/finggu)
- 🌐 Website: [finggu.com](https://finggu.com)
- 💬 Discussions: [GitHub Discussions](https://github.com/finggu/finggu-skills/discussions)

---

## 📄 License

MIT © [Finggu / SmarTech Solutions](https://finggu.com)

---

<div align="center">
  <sub>Built with ❤️ by <a href="https://finggu.com">Finggu</a> · If this saved you time, please ⭐ the repo</sub>
</div>
