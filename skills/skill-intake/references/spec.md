# Agent Skills spec — the rules that actually bind

Captured 2026-12-31 from <https://agentskills.io/specification>, the normative spec the
`anthropics/skills` repo points to (its `spec/agent-skills-spec.md` is a one-line redirect
to that URL). Figures below are the spec's own; where it recommends rather than requires,
this file says so.

## Frontmatter fields

Six fields are defined. Anything else is not part of the spec.

| Field | Required | Constraint |
|---|---|---|
| `name` | **yes** | 1-64 chars; `a-z`, `0-9`, `-` only; no leading/trailing hyphen; no `--`; **must match the parent directory name** |
| `description` | **yes** | 1-1024 chars, non-empty; what it does *and* when to use it |
| `license` | no | a licence name, or the name of a bundled licence file |
| `compatibility` | no | 1-500 chars; environment requirements only. Most skills do not need it |
| `metadata` | no | map of string keys to string values; for client-specific extras |
| `allowed-tools` | no | space-separated pre-approved tools, e.g. `Bash(git:*) Read`. **Experimental**, support varies |

**Other top-level fields are not addressed.** The spec defines these six and says `metadata`
is where clients "store additional properties not defined by the Agent Skills spec", but it
never forbids another top-level key and never says a validator should reject one. Real skills
do carry host fields it does not list -- Claude Code's `argument-hint`, for one. So treat an
unrecognised key as worth reporting, not as invalid; `validate-skills.ps1` warns rather than
fails. Verified at agentskills.io/specification on 2026-12-31; the page carries no version or
date, so re-check it rather than trusting this line indefinitely.

Two traps:

- **`version` is not a top-level field.** It is only ever a key inside `metadata`, and the
  spec assigns it no meaning. A top-level `version:` is off-spec.
- The spec says "unicode lowercase alphanumeric" in prose but lists only `a-z` and `0-9`.
  Non-ASCII letters are unspecified — do not use them.

## Description: the field that decides everything

Only `name` and `description` are loaded at startup (~100 tokens per skill), so the
description is the sole basis on which a skill is ever selected.

The spec's own good example:

> "Extracts text and tables from PDF files, fills PDF forms, and merges multiple PDFs. Use
> when working with PDF documents or when the user mentions PDFs, forms, or document
> extraction."

Its bad example: *"Helps with PDFs."*

The rule it states: describe what the skill does **and** when to use it, and include
specific keywords that help an agent match a relevant task.

## Layout

A skill is a directory with, at minimum, `SKILL.md` at its root.

```
skill-name/
  SKILL.md        # required
  scripts/        # executable code
  references/     # documentation loaded on demand
  assets/         # templates, images, data files
```

- Reference other files by **relative paths from the skill root**: `references/REFERENCE.md`,
  `scripts/extract.py`, either as a Markdown link or as plain text.
- **Keep references one level deep.** The spec explicitly warns against deeply nested
  reference chains.

## Size — all recommendations, not limits

| Tier | Budget | When it loads |
|---|---|---|
| Metadata (`name` + `description`) | ~100 tokens | at startup, for every installed skill |
| Instructions (the `SKILL.md` body) | < 5000 tokens recommended | when the skill activates |
| Resources (`scripts/`, `references/`, `assets/`) | no stated limit | only when required |

`SKILL.md` under **500 lines** is the stated recommendation. There is no byte limit, no
total skill size limit, and no hard token ceiling anywhere in the spec.

This three-tier model is what "progressive disclosure" means here, and it is why detail
belongs in `references/` rather than in the body: an oversized body is paid for on every
activation, a reference file only when it is actually opened.

## Progressive disclosure has no special syntax

There is no manifest, no frontmatter file list, and no markup for on-demand files. A
pointer is an ordinary relative link or path in the body. The spec does not define how an
agent decides to activate a skill or how it resolves those paths beyond the relative-path
rule.

## Validation

The spec recommends the `skills-ref` reference library:

```
skills-ref validate ./my-skill
```

It checks frontmatter validity and naming conventions. This repo's own
`scripts/validate-skills.ps1` checks the same structural rules across every skill here
without the extra dependency.
