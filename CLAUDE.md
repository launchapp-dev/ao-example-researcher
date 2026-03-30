# Deep Research Agent — Project Context

## What This Project Does

This is an autonomous deep research pipeline built with AO. It takes a complex research question and produces a fully-cited research report through a multi-agent pipeline with a quality gate.

**Entry point:** Put your question in `data/input.json` and run `ao queue enqueue --workflow-ref deep-research`.

## Directory Layout

```
researcher/
├── .ao/workflows/
│   ├── agents.yaml          # 6 agents: decomposer, source-gatherer, evidence-analyst,
│   │                        #   sufficiency-judge, synthesizer, report-writer
│   ├── phases.yaml          # 7 phases: decompose → gather → analyze → judge → synthesize → write → format
│   ├── workflows.yaml       # 3 workflows: deep-research, quick-research, extend-research
│   ├── mcp-servers.yaml     # filesystem, web-search (Brave), sequential-thinking
│   └── schedules.yaml       # (commented out examples — add to enable recurring research)
├── config/
│   ├── research-config.yaml # Search depth, source count targets, quality thresholds
│   └── report-template.yaml # Required report sections and citation format
├── data/                    # Runtime research data (gitignored except .gitkeep)
│   ├── input.json           # YOUR RESEARCH QUESTION goes here
│   ├── sub-questions.json   # Decomposer output
│   ├── sources.json         # Source-gatherer output
│   ├── evidence-analysis.json # Evidence-analyst output
│   └── synthesis.json       # Synthesizer output
├── reports/                 # Generated reports (gitignored except .gitkeep)
│   ├── report-<timestamp>.md
│   ├── latest.md
│   └── citation-index.json
├── sample-data/
│   ├── sample-question.json # UBI research question (used if data/input.json absent)
│   └── sample-sources.json  # Pre-gathered sources for testing
└── scripts/
    └── format-output.sh     # Generates citation index, called by format-output phase
```

## Key Files to Know

- `data/input.json` — where to put the research question (see sample-data/ for format)
- `data/evidence-analysis.json` — the sufficiency-judge reads this to decide if more research is needed
- `reports/latest.md` — always points to the most recent report

## Critical Design: The Sufficiency Loop

The `judge-sufficiency` phase is the quality gate. It reads `data/evidence-analysis.json` and emits one of:
- `sufficient` → pipeline proceeds to synthesis
- `partial` → pipeline loops back to `gather-sources` (fills specific gaps)
- `insufficient` → pipeline loops back to `gather-sources` (comprehensive re-search)

Max 3 rework loops (`max_rework_attempts: 3`). After 3 rounds, the pipeline proceeds regardless.

When `gather-sources` runs in a re-research loop, it reads `data/evidence-analysis.json` and focuses on identified gaps rather than re-searching already-covered sub-questions.

## Agent Models

| Agent | Model | Why |
|---|---|---|
| decomposer | claude-sonnet-4-6 | Structured reasoning for question decomposition |
| source-gatherer | claude-haiku-4-5 | Fast + cheap for high-volume search execution |
| evidence-analyst | claude-sonnet-4-6 | Critical analysis of contradictions |
| sufficiency-judge | claude-opus-4-6 | Most capable model for the quality gate |
| synthesizer | claude-sonnet-4-6 | Nuanced synthesis and narrative |
| report-writer | claude-sonnet-4-6 | Strong writing for the final report |

## Output Contracts

All intermediate data follows strict JSON schemas defined in the PLAN.md. The `report-writer` expects `data/synthesis.json` to have: `thesis`, `key_findings[]`, `narrative_arc[]`, and `citation_map{}`.

## Adding Your Research Question

Create `data/input.json`:
```json
{
  "question": "Your research question here",
  "context": "Optional context about scope, audience, or focus areas",
  "scope": {
    "geographic_focus": "global",
    "time_horizon": "2025-2030",
    "depth": "standard"
  }
}
```

Then: `ao queue enqueue --title "researcher" --description "Your description" --workflow-ref deep-research`
