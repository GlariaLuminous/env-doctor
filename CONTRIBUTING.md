# Contributing

Thanks for your interest in improving Env Doctor.

## What We Accept

- **New language patterns** for `references/patterns.md` — add rows for missing languages or frameworks
- **Edge case fixes** in `SKILL.md` — scenarios where the audit misses a pattern or misclassifies a variable
- **Better detection regex** — more precise grep expressions for existing language patterns
- **Documentation improvements** — clearer examples, better output formatting

## What We Don't Accept

- Adding dependencies or config files that increase context load
- Changing the five-phase structure (SCAN → HARVEST → CROSS-REFERENCE → REPORT → REMEDIATE)
- Removing the user-approval requirement before file modifications

## Process

1. Fork the repo
2. Create a branch: `git checkout -b fix/your-fix`
3. Make your changes
4. Run validation: `make validate`
5. Open a pull request with a clear title and description

## Guidelines

- Keep SKILL.md lean — the description field sits in every agent's context
- Put detailed reference material in `references/` behind context pointers
- Never expose actual secret values in output examples
- Every pattern in `references/patterns.md` must include: language, example code, and a grep expression
