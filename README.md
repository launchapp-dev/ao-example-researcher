# Deep Research Agent

Autonomous deep research pipeline — question decomposition, source gathering, evidence analysis, sufficiency gating, synthesis, and citation-rich report generation.

---

## Workflow Diagram

```
Input: research question
         │
         ▼
┌─────────────────────┐
│  decompose-question  │  decomposer (Sonnet)
│  → data/sub-         │  Breaks question into 4-8 focused
│    questions.json    │  sub-questions with search strategies
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   gather-sources    │  source-gatherer (Haiku)
│  → data/sources     │  Web searches for each sub-question,
│    .json            │  extracts claims + credibility signals
└──────────┬──────────┘
           │
           ▼                  ◄─────────────────────┐
┌─────────────────────┐       │                     │
│  analyze-evidence   │  evidence-analyst (Sonnet)  │
│  → data/evidence-   │  Evaluates source quality,  │
│    analysis.json    │  identifies contradictions  │
└──────────┬──────────┘       │                     │
           │                  │                     │
           ▼                  │ verdict:             │
┌─────────────────────┐       │ insufficient ────────┘
│  judge-sufficiency  │  sufficiency-judge (Opus)   │
│  Decision contract: │  Senior quality gate —      │
│  sufficient /       │  determines if evidence is  │
│  insufficient /     │  ready for synthesis        │
│  partial            │  (max 3 rework attempts)    │
└──────────┬──────────┘                             │
           │ verdict: partial ──────────────────────┘
           │ verdict: sufficient
           ▼
┌─────────────────────┐
│ synthesize-findings │  synthesizer (Sonnet)
│  → data/synthesis   │  Integrates findings into unified
│    .json            │  narrative + citation map
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│    write-report     │  report-writer (Sonnet)
│  → reports/         │  Publication-quality Markdown report
│    report-<ts>.md   │  with executive summary, findings,
│                     │  limitations, full references
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│   format-output     │  command phase (bash)
│  → reports/         │  Copies to latest.md,
│    citation-index   │  generates citation index JSON
│    .json            │
└─────────────────────┘
```

---

## Quick Start

```bash
cd examples/researcher

# Set required API key for web search
export BRAVE_API_KEY=your_brave_api_key

# Start the daemon
ao daemon start

# Run a research question
echo '{"question": "What are the economic implications of universal basic income?"}' > data/input.json
ao queue enqueue \
  --title "researcher" \
  --description "Research UBI economic implications" \
  --workflow-ref deep-research

# Watch it run
ao daemon stream --pretty

# Find your report
cat reports/latest.md
```

**For a quick test without web search API**, use the sample data:
```bash
# The pipeline uses sample-data/sample-question.json if data/input.json doesn't exist
ao queue enqueue --title "researcher" --description "Test run" --workflow-ref quick-research
```

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **decomposer** | `claude-sonnet-4-6` | Question architect — breaks complex questions into 4–8 focused sub-questions with targeted search strategies |
| **source-gatherer** | `claude-haiku-4-5` | Fast researcher — executes web searches, collects sources, extracts key claims and credibility signals |
| **evidence-analyst** | `claude-sonnet-4-6` | Critical thinker — evaluates source credibility, identifies contradictions, assesses evidence strength per sub-question |
| **sufficiency-judge** | `claude-opus-4-6` | Senior quality gate — determines if evidence meets the bar for a rigorous report; routes back for more research if not |
| **synthesizer** | `claude-sonnet-4-6` | Knowledge integrator — synthesizes findings across sub-questions into a coherent narrative with citation map |
| **report-writer** | `claude-sonnet-4-6` | Technical writer — produces the final research report in Markdown with executive summary, findings, limitations, and full references |

**3 models used:** Haiku (high-volume source gathering), Sonnet (decomposition, analysis, synthesis, writing), Opus (critical sufficiency gate).

---

## How the Research Cycle Works

1. **Decompose** — The research question is broken into 4–8 focused sub-questions, each with targeted search strategies and a target source count. Sub-questions cover different dimensions (economic, social, technical, etc.) to ensure comprehensive coverage.

2. **Gather** — The source-gatherer executes web searches for each sub-question, collecting sources with key claims, quotes, and credibility signals. On re-research loops, it focuses on gaps identified by the evidence analyst.

3. **Analyze** — The evidence analyst evaluates every source: credibility distribution, evidence strength per sub-question, contradictions between sources (with attempted resolutions), and confidence scores.

4. **Judge** — The sufficiency-judge (Opus) reviews the evidence analysis and renders one of three verdicts:
   - **sufficient** → proceed to synthesis
   - **partial** → loop back to gather-sources (targeted gap-filling)
   - **insufficient** → loop back to gather-sources (comprehensive re-research)

   Maximum 3 rework attempts. After that, the pipeline proceeds with the best available evidence.

5. **Synthesize** — The synthesizer integrates findings into a unified narrative, formulates a thesis, identifies key findings with confidence scores, and builds a citation map.

6. **Write** — The report-writer produces a 1500–3000 word Markdown report following the configured template: executive summary, methodology, key findings with inline citations, synthesis, limitations, and full bibliography.

7. **Format** — A command phase copies the report to `reports/latest.md` and generates a machine-readable citation index.

---

## AO Features Demonstrated

| Feature | Where |
|---|---|
| **Web search MCP** | `source-gatherer` — real-time source collection via Brave Search |
| **Multi-phase analysis** | 7-phase pipeline where each phase refines and transforms research |
| **Output contracts** | Structured JSON for sub-questions, sources, evidence analysis, synthesis |
| **Decision contracts** | `judge-sufficiency` — `sufficient/insufficient/partial` verdict gates synthesis |
| **Verdict-based routing** | `insufficient` and `partial` verdicts loop back to `gather-sources` |
| **Multi-model routing** | Haiku for gathering, Sonnet for analysis/writing, Opus for quality gate |
| **Rework loops with cap** | `max_rework_attempts: 3` prevents infinite research spirals |
| **Multiple workflows** | `deep-research`, `quick-research`, `extend-research` for different needs |
| **Sequential thinking MCP** | Used by `evidence-analyst` and `sufficiency-judge` for structured reasoning |
| **Command phases** | `format-output` — bash script generates citation index |
| **Post-success merge** | Auto-creates PR and merges on research completion |

---

## Requirements

### API Keys
| Key | Purpose | Where to get |
|---|---|---|
| `BRAVE_API_KEY` | Web search via Brave Search API | [brave.com/search/api](https://brave.com/search/api/) |

### Tools
- [AO daemon](https://launchapp.dev/ao) installed
- Node.js (for citation index generation in format-output phase)

### MCP Servers (auto-installed via npx)
- `@modelcontextprotocol/server-filesystem`
- `@modelcontextprotocol/server-brave-search`
- `@modelcontextprotocol/server-sequential-thinking`

---

## Configuration

Edit `config/research-config.yaml` to adjust:

```yaml
research:
  gathering:
    default_sources_per_sub_question: 5   # increase for deeper research
    total_minimum_sources: 10              # threshold for sufficiency check

  analysis:
    min_confidence_for_sufficient: 0.70   # lower to accept more uncertainty

  report:
    min_word_count: 1500                  # target report length
```

Use presets in `config/research-config.yaml`:
```bash
# Edit the config to switch depth preset
presets:
  deep:   8 sub-questions, 7 sources each, 20 minimum total
  standard: 6 sub-questions, 5 sources each, 12 minimum total
  shallow: 4 sub-questions, 3 sources each, 8 minimum total
```

---

## Output Files

| File | Content |
|---|---|
| `data/sub-questions.json` | Decomposed sub-questions with search strategies |
| `data/sources.json` | All gathered sources with claims and credibility signals |
| `data/evidence-analysis.json` | Per-sub-question evidence strength, contradictions, confidence scores |
| `data/synthesis.json` | Integrated thesis, key findings, narrative arc, citation map |
| `reports/report-<timestamp>.md` | Final research report (Markdown) |
| `reports/latest.md` | Copy of most recent report |
| `reports/citation-index.json` | Machine-readable source index sorted by relevance |

---

## Customizing for Your Domain

**Legal research:** Add sub-question dimension `legal` and search strategies targeting court databases, law reviews, and regulatory filings.

**Scientific research:** Swap `@modelcontextprotocol/server-brave-search` for a PubMed/arXiv MCP, increase `target_source_count` to 8+, require peer-reviewed sources only.

**Market research:** Add a company/competitor dimension, search strategies targeting earnings calls and analyst reports, lower `min_confidence_for_sufficient` to 0.6.

**Continuous monitoring:** Add a schedule in `.ao/workflows/schedules.yaml`:
```yaml
schedules:
  - id: weekly-research
    cron: "0 9 * * 1"    # Monday 9 AM
    workflow_ref: deep-research
    enabled: true
```
