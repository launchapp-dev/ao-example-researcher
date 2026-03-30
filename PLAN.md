# Deep Research Agent — Example Plan

## Overview

An autonomous deep research pipeline that takes a complex question, decomposes it into focused sub-questions, systematically gathers sources for each, analyzes evidence, synthesizes findings across sub-questions, and produces a fully-cited research report. A sufficiency gate ensures the pipeline only produces a report when evidence quality meets the bar — otherwise it loops back for more research.

This example showcases AO as a **knowledge synthesis system** — specialized agents form a research team where a complex question flows through decomposition, parallel source gathering, critical analysis, and synthesis before producing a publication-quality report. Decision contracts determine evidence sufficiency, and verdict-based routing ensures under-researched topics get additional investigation rather than producing a weak report.

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **decomposer** | `claude-sonnet-4-6` | Question architect — breaks complex questions into focused, researchable sub-questions with search strategies |
| **source-gatherer** | `claude-haiku-4-5` | Fast researcher — executes web searches, collects sources, extracts key claims with citations |
| **evidence-analyst** | `claude-sonnet-4-6` | Critical thinker — evaluates source credibility, identifies contradictions, assesses evidence strength |
| **sufficiency-judge** | `claude-opus-4-6` | Senior reviewer — determines if gathered evidence is sufficient to answer the original question rigorously |
| **synthesizer** | `claude-sonnet-4-6` | Knowledge integrator — synthesizes findings across sub-questions into coherent narrative with citations |
| **report-writer** | `claude-sonnet-4-6` | Technical writer — produces the final research report with executive summary, methodology, findings, citations |

**Models used:** 3 different models (Haiku, Sonnet, Opus) — Haiku for high-volume source gathering, Sonnet for decomposition/analysis/synthesis/writing, Opus for the critical sufficiency judgment that gates report quality.

---

## Phase Pipeline

```
1. decompose-question     (agent)     — decomposer breaks the research question into sub-questions
                                        Output: data/sub-questions.json
2. gather-sources         (agent)     — source-gatherer searches for each sub-question, collects sources
                                        Output: data/sources.json
3. analyze-evidence       (agent)     — evidence-analyst evaluates credibility, flags contradictions
                                        Output: data/evidence-analysis.json
4. judge-sufficiency      (agent)     — sufficiency-judge decides if evidence is adequate
                                        Decision contract: { verdict: sufficient|insufficient|partial }
   on_verdict:
     sufficient   → synthesize-findings (proceed to synthesis)
     insufficient → gather-sources (loop back for more research)
     partial      → gather-sources (loop back with targeted gaps)
5. synthesize-findings    (agent)     — synthesizer integrates evidence across sub-questions
                                        Output: data/synthesis.json
6. write-report           (agent)     — report-writer produces the final research report
                                        Output: reports/report-<timestamp>.md
7. format-output          (command)   — Copies report to output/, generates citation index
```

### Key Routing

- **Decompose → Gather → Analyze** runs in strict sequence (each phase builds on the previous)
- **Sufficiency judgment** uses a decision contract with 3 verdicts: sufficient, insufficient, partial
- **Insufficient evidence** loops the entire pipeline back to source gathering with expanded search strategies
- **Partial evidence** loops back to source gathering but only for identified gaps (not full re-research)
- **Max 3 rework attempts** prevents infinite research loops — after 3 rounds, proceeds with best available evidence
- This routing ensures report quality: no report is produced until the evidence meets the bar

---

## Workflows

### `deep-research` (default)
Full pipeline: decompose → gather → analyze → judge sufficiency → synthesize → write report → format output.
Designed for complex, multi-faceted research questions that need thorough investigation.

### `quick-research`
Lightweight version: decompose → gather → synthesize → write report (no analysis or sufficiency gate).
Useful for simpler questions or when speed matters more than depth.

### `extend-research`
Starts from existing sources: skip decomposition, re-gather with expanded strategies → analyze → judge → synthesize → write.
Useful when initial research was too narrow or new information has emerged.

---

## Schedule

```yaml
# No default schedule — research is triggered on-demand.
# Users can add schedules for recurring research topics:
#
# weekly-market-scan:
#   cron: "0 9 * * 1"           # Monday 9 AM
#   workflow_ref: deep-research
#   description: "Weekly competitive landscape research report"
```

---

## MCP Servers

- **filesystem** — read/write research data, source files, analysis outputs, final reports
- **sequential-thinking** — used by sufficiency-judge for structured reasoning through evidence gaps and quality assessment; used by evidence-analyst for systematic credibility evaluation
- **web search** — used by source-gatherer to find academic papers, articles, data sources, expert opinions

---

## Supporting Files

```
examples/researcher/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   └── mcp-servers.yaml
├── config/
│   ├── research-config.yaml     # Default search depth, source count targets, credibility thresholds
│   └── report-template.yaml     # Report structure template (sections, citation format)
├── data/                        # Runtime research data (gitignored except .gitkeep)
│   ├── sub-questions.json
│   ├── sources.json
│   ├── evidence-analysis.json
│   └── synthesis.json
├── reports/                     # Generated research reports (gitignored except .gitkeep)
├── scripts/
│   └── format-output.sh         # Copies final report, generates citation index
├── sample-data/
│   ├── sample-question.json     # Example research question for testing
│   └── sample-sources.json      # Pre-gathered sources for testing without web search
├── PLAN.md
├── CLAUDE.md
└── README.md
```

---

## AO Features Demonstrated

1. **Web search MCP** — source-gatherer uses web search to find real sources, articles, papers, data
2. **Multi-phase analysis** — 7-phase pipeline where each phase transforms and refines the research
3. **Output contracts** — structured JSON for sub-questions, sources, evidence analysis, synthesis
4. **Decision contracts** — sufficiency verdict (sufficient/insufficient/partial) gates report production
5. **Verdict-based routing** — insufficient evidence loops back to gathering, preventing weak reports
6. **Multi-model routing** — Haiku for high-volume source gathering, Sonnet for analysis/writing, Opus for sufficiency judgment
7. **Rework loops with max attempts** — up to 3 rounds of additional research before proceeding
8. **Multiple workflows** — deep, quick, and extend workflows for different research needs
9. **Sequential thinking MCP** — structured reasoning for evidence evaluation and sufficiency assessment

---

## Output Contracts

### data/sub-questions.json
```json
{
  "original_question": "What are the economic implications of universal basic income?",
  "decomposition_strategy": "faceted analysis — economic, social, fiscal, behavioral dimensions",
  "sub_questions": [
    {
      "id": "sq-001",
      "question": "What do existing UBI pilot programs show about labor market participation?",
      "dimension": "economic-behavioral",
      "search_strategies": [
        "UBI pilot program results employment",
        "Finland basic income experiment labor",
        "Stockton SEED program outcomes"
      ],
      "target_source_count": 5,
      "priority": "high"
    }
  ]
}
```

### data/sources.json
```json
{
  "gathered_at": "2026-03-30T10:00:00Z",
  "sources": [
    {
      "id": "src-001",
      "sub_question_id": "sq-001",
      "title": "Finland's Basic Income Experiment: Final Results",
      "url": "https://example.com/finland-ubi-results",
      "author": "Kela Research Institute",
      "date": "2024-05-15",
      "type": "research_paper",
      "key_claims": [
        {
          "claim": "UBI recipients showed no statistically significant reduction in employment",
          "evidence_type": "empirical",
          "quote": "Employment days did not differ...",
          "page_or_section": "Results, Section 3.2"
        }
      ],
      "credibility_signals": ["peer-reviewed", "government-funded", "large-sample"],
      "relevance_score": 0.95
    }
  ],
  "coverage": {
    "sub_questions_covered": 5,
    "sub_questions_total": 6,
    "gaps": ["sq-006 — insufficient sources on long-term fiscal modeling"]
  }
}
```

### data/evidence-analysis.json
```json
{
  "analyzed_at": "2026-03-30T10:30:00Z",
  "per_sub_question": [
    {
      "sub_question_id": "sq-001",
      "evidence_strength": "strong",
      "source_count": 7,
      "credibility_distribution": { "high": 4, "medium": 2, "low": 1 },
      "consensus": "Emerging consensus that UBI does not significantly reduce labor participation",
      "contradictions": [
        {
          "claim_a": { "source_id": "src-001", "position": "No employment reduction" },
          "claim_b": { "source_id": "src-004", "position": "Modest reduction in secondary earners" },
          "resolution": "Difference likely explained by study design — Finland measured all work, US study measured hours"
        }
      ],
      "confidence": 0.82,
      "gaps": []
    }
  ],
  "overall_assessment": {
    "strongest_areas": ["sq-001", "sq-003"],
    "weakest_areas": ["sq-006"],
    "recommended_additional_research": ["Long-term fiscal models from CBO or IMF"]
  }
}
```

### data/synthesis.json
```json
{
  "synthesized_at": "2026-03-30T11:00:00Z",
  "thesis": "Universal basic income has nuanced economic implications — pilot data shows minimal labor market disruption but fiscal sustainability remains contested",
  "key_findings": [
    {
      "finding": "Labor market effects are smaller than predicted by classical economic models",
      "supporting_evidence": ["src-001", "src-003", "src-007"],
      "confidence": 0.85,
      "caveats": ["Most pilots were time-limited; long-term effects unknown"]
    }
  ],
  "narrative_arc": [
    "Introduction: The UBI debate centers on economic feasibility",
    "Section 1: Labor market evidence from pilot programs",
    "Section 2: Fiscal cost models and funding mechanisms",
    "Section 3: Behavioral and social multiplier effects",
    "Conclusion: State of evidence and open questions"
  ],
  "citation_map": {
    "src-001": { "used_in_sections": [1], "citation_key": "Kela2024" }
  }
}
```

---

## Decision Contracts

### Evidence Sufficiency Verdict
```yaml
field: sufficiency
logic: |
  Evaluate across all sub-questions:
  - Each sub-question should have >= 3 credible sources
  - No sub-question should have evidence_strength "weak" or "none"
  - Overall contradictions should have attempted resolutions
  - Total source count should be >= 10
options:
  - verdict: sufficient
    description: Evidence quality and coverage meets the bar — proceed to synthesis and report writing
  - verdict: insufficient
    description: Major evidence gaps across multiple sub-questions — loop back for comprehensive re-research
  - verdict: partial
    description: Some sub-questions well-covered but specific gaps identified — targeted additional research needed
required_fields:
  - verdict
  - reasoning
  - gaps (list of specific gaps if insufficient/partial)
  - confidence (0-1)
```

---

## README Outline

1. One-liner: "Autonomous deep research pipeline — question decomposition, source gathering, evidence analysis, sufficiency gating, synthesis, and citation-rich report generation"
2. Workflow diagram (ASCII showing the phase flow with sufficiency loop)
3. Quick start: `cd examples/researcher && ao daemon start`
4. Agent roster table
5. How the research cycle works (decompose → gather → analyze → judge → synthesize → write)
6. Decision contracts and sufficiency routing explained
7. Configuration (search depth, source targets, credibility thresholds)
8. Output formats (sub-questions, sources, analysis, synthesis, final report)
9. AO features demonstrated
10. Customizing for your research domain (swapping search strategies, adjusting thresholds)

---

## Design Decisions

- **Question decomposition first** — complex questions can't be answered by a single search. Breaking into sub-questions produces much better source coverage and prevents tunnel vision.
- **Separate analysis from gathering** — the gatherer optimizes for breadth (find lots of sources fast), while the analyst optimizes for depth (evaluate credibility, spot contradictions). Different skills, different agents.
- **Opus for sufficiency only** — the sufficiency judgment is the quality gate for the entire pipeline. Getting this wrong means either producing a weak report (false sufficient) or wasting time re-researching (false insufficient). Worth the expensive model.
- **Three sufficiency tiers** — binary sufficient/insufficient is too coarse. "Partial" allows targeted gap-filling without re-doing already-strong sub-questions, saving time and compute.
- **Max 3 rework loops** — prevents infinite research spirals on questions where perfect evidence simply doesn't exist. After 3 rounds, the report is written with explicit caveats about evidence gaps.
- **No default schedule** — research is fundamentally on-demand. Unlike threat intel or market analysis, there's no natural cadence. Users can add schedules for recurring research topics.
- **Citation-first design** — every claim traces back to a specific source with quote/section. The citation map in synthesis.json powers the final report's reference section without manual bibliography management.
- **Sample data included** — the example ships with a pre-researched question (UBI economic implications) so users can see the full pipeline output without waiting for web searches.
