.PHONY: deps
# Download the Gradle distribution (via the wrapper).
deps:
	@./gradlew --version

.PHONY: test
# Run koans in order; stop at the first failing koan and print its task.md.
# Control task.md colours with TASK_MD_COLOR=auto|always|never.
# Suppress Gradle's incubating "Problems report" HTML link by default.
test:
	@./gradlew test --no-problems-report --warning-mode=none --console=plain

.PHONY: koans
# Regenerate koans/ (requires python3-yaml).
koans:
	@./gradlew koans
