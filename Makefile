.PHONY: deps
# Download the Gradle distribution (via the wrapper).
deps:
	@./gradlew --version

.PHONY: test
# Run koans in order; stop at the first failing koan and print its task.md.
# Control task.md colours with TASK_MD_COLOR=auto|always|never.
test:
	@./gradlew test

.PHONY: koans
# Regenerate koans/ (requires python3-yaml).
koans:
	@./gradlew koans
