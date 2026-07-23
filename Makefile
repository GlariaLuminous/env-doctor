.PHONY: install install-local validate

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
