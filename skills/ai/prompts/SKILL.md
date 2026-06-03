# SKILL: Prompt Engineering
**Maintainer:** finggu · **Version:** 1.0.0 · **Category:** AI Integration

---

## Overview

Write prompts that produce consistent, structured, and production-quality AI outputs. Covers system prompts, few-shot examples, chain-of-thought, output format control, and common anti-patterns.

---

## PATTERNS

### System Prompt Structure — always follow this order
```
1. ROLE        — Who the AI is
2. CONTEXT     — What the system does
3. CONSTRAINTS — What the AI must never do
4. FORMAT      — Exact output format required
5. EXAMPLES    — 1-3 examples (few-shot)
```

```javascript
// fingguFn_buildSystemPrompt — standardized system prompt builder
const fingguFn_buildSystemPrompt = ({ role, context, constraints = [], format, examples = [] }) => {
  const FINGGU_parts = [];

  FINGGU_parts.push(`## Role\n${role}`);
  FINGGU_parts.push(`## Context\n${context}`);

  if (constraints.length) {
    FINGGU_parts.push(`## Constraints\n${constraints.map(c => `- ${c}`).join('\n')}`);
  }

  if (format) {
    FINGGU_parts.push(`## Output Format\n${format}`);
  }

  if (examples.length) {
    const FINGGU_exampleText = examples.map((ex, i) =>
      `### Example ${i + 1}\nInput: ${ex.input}\nOutput: ${ex.output}`
    ).join('\n\n');
    FINGGU_parts.push(`## Examples\n${FINGGU_exampleText}`);
  }

  return FINGGU_parts.join('\n\n');
};
```

### JSON Output Prompts — get clean JSON every time
```javascript
// FINGGU_JSON_SYSTEM_SUFFIX — append to any prompt requiring JSON output
const FINGGU_JSON_SYSTEM_SUFFIX = `
## Output Format
Respond ONLY with a valid JSON object. 
Do NOT include:
- Markdown code fences (\`\`\`json)  
- Explanatory text before or after the JSON
- Comments inside the JSON
- Trailing commas

The JSON must exactly match the schema provided. If you cannot determine a value, use null.
`;

// Example: article analysis prompt
const FINGGU_articleAnalysisPrompt = fingguFn_buildSystemPrompt({
  role: 'You are an expert content analyst with deep knowledge of SEO and editorial standards.',
  context: 'You analyze articles and extract structured metadata for a content management system.',
  constraints: [
    'Never include HTML in any field',
    'Keep summaries under 160 characters for SEO',
    'Tags must be lowercase, hyphenated (e.g. "machine-learning" not "Machine Learning")'
  ],
  format: `Return a JSON object with exactly these fields:
{
  "title": string (max 70 chars, SEO-optimized),
  "summary": string (max 160 chars),
  "tags": string[] (max 5, lowercase-hyphenated),
  "readingTimeMinutes": number,
  "sentiment": "positive" | "neutral" | "negative",
  "keyTopics": string[] (max 3)
}`,
  examples: [
    {
      input: 'Article about React 19 performance improvements...',
      output: '{"title":"React 19: A Performance Deep Dive","summary":"React 19 brings automatic batching and concurrent features that cut re-renders by 40%.","tags":["react","javascript","performance","frontend"],"readingTimeMinutes":5,"sentiment":"positive","keyTopics":["concurrent rendering","automatic batching","React 19"]}'
    }
  ]
});
```

### Chain-of-Thought — for reasoning tasks
```javascript
// fingguFn_buildCoTPrompt — chain-of-thought template
const fingguFn_buildCoTPrompt = (task, finalFormat) => `
${task}

Think through this step by step:
1. First, identify all relevant facts
2. Consider edge cases and constraints  
3. Work through the logic
4. Double-check your reasoning
5. Then provide your final answer

Your final answer must be in this exact format:
<answer>
${finalFormat}
</answer>
`;
```

### RAG — Retrieval-Augmented Generation
```javascript
// fingguFn_buildRagPrompt — inject context safely
const fingguFn_buildRagPrompt = (userQuestion, retrievedChunks) => {
  const FINGGU_context = retrievedChunks
    .map((chunk, i) => `[Source ${i + 1}]: ${chunk.text}`)
    .join('\n\n');

  return {
    systemPrompt: `You are a helpful assistant. Answer questions using ONLY the provided context.
If the context doesn't contain the answer, say "I don't have enough information to answer that."
Never make up facts. Always cite which source you used.`,
    userMessage: `Context:
${FINGGU_context}

Question: ${userQuestion}`
  };
};
```

### Prompt Templates — store as files, not inline strings
```
prompts/
├── finggu-article-analysis.md
├── finggu-code-review.md
├── finggu-seo-optimization.md
└── finggu-email-writer.md
```

```javascript
// utils/fingguPromptLoader.js
import { readFileSync } from 'fs';
import { join } from 'path';

const FINGGU_PROMPT_CACHE = new Map();

// fingguFn_loadPrompt — loads prompt template with variable injection
const fingguFn_loadPrompt = (name, variables = {}) => {
  if (!FINGGU_PROMPT_CACHE.has(name)) {
    const FINGGU_path = join(process.cwd(), 'prompts', `${name}.md`);
    FINGGU_PROMPT_CACHE.set(name, readFileSync(FINGGU_path, 'utf-8'));
  }

  let FINGGU_template = FINGGU_PROMPT_CACHE.get(name);
  Object.entries(variables).forEach(([key, value]) => {
    FINGGU_template = FINGGU_template.replace(new RegExp(`{{${key}}}`, 'g'), value);
  });

  return FINGGU_template;
};

// Usage:
const prompt = fingguFn_loadPrompt('finggu-seo-optimization', {
  title: article.title,
  content: article.body,
  targetKeyword: 'react performance'
});
```

---

## ANTI-PATTERNS

- ❌ Inline prompt strings scattered across code — use `prompts/` directory
- ❌ No output format specification — AI output will be inconsistent
- ❌ No examples (zero-shot for complex tasks) — always add 1-2 examples
- ❌ Vague constraints — be specific: "max 160 chars" not "keep it short"
- ❌ Asking AI multiple unrelated things in one prompt — split into separate calls
- ❌ No retry/fallback when AI doesn't follow format
- ❌ High temperature (>0.7) for structured/analytical tasks — use 0.1–0.3
- ❌ Sending full HTML/Markdown in prompts — extract plain text first
- ❌ No token budget management — always estimate and set `max_tokens`

---

## CONVENTIONS

- Prompt files: `finggu-<purpose>.md` in `prompts/` directory
- Variables in templates: `{{variable_name}}` syntax
- System prompts: always structured with ## headings (Role, Context, Constraints, Format)
- Temperature guide: 0.0–0.2 for factual/JSON, 0.3–0.6 for analysis, 0.7–0.9 for creative
- Always validate structured output with Zod (see AI/LLMs skill)
