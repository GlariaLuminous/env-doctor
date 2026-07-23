.PHONY: install install-local validate test check demo all

# Install to global OpenCode skills directory
install:
	@echo "Installing env-doctor to ~/.config/opencode/skills/env-doctor/"
	@mkdir -p ~/.config/opencode/skills/env-doctor
	@cp -r SKILL.md references LICENSE README.md ~/.config/opencode/skills/env-doctor/
	@echo "Done. Restart OpenCode to use env-doctor."

# Install to project-local .opencode directory
install-local:
	@echo "Installing env-doctor to .opencode/skills/env-doctor/"
	@mkdir -p .opencode/skills/env-doctor
	@cp -r SKILL.md references/ .opencode/skills/env-doctor/
	@echo "Done."

# Validate SKILL.md frontmatter
validate:
	@echo "Validating SKILL.md..."
	@grep -q "^---" SKILL.md || (echo "ERROR: SKILL.md missing frontmatter" && exit 1)
	@grep -q "^name:" SKILL.md || (echo "ERROR: SKILL.md missing 'name' field" && exit 1)
	@grep -q "^description:" SKILL.md || (echo "ERROR: SKILL.md missing 'description' field" && exit 1)
	@echo "SKILL.md is valid."

# Run pattern test suite
test:
	@echo "Running pattern test suite..."
	@bash tests/test-patterns.bash

# Check everything: validate + test
check: validate test
	@echo "All checks passed."

# Run full demo against example project
demo:
	@echo "Running Env Doctor demo..."
	@bash scripts/demo.sh

# Show stats
stats:
	@echo "--- Env Doctor Stats ---"
	@echo "SKILL.md:      $$(wc -l < SKILL.md) lines"
	@echo "Patterns:      $$(wc -l < references/patterns.md) lines"
	@echo "Tests:         $$(wc -l < tests/test-patterns.bash) lines"
	@echo "Languages:     20+"
	@echo "Categories:    6 (hardcoded, missing, undocumented, stale, healthy, has-default)"

all: validate test stats
