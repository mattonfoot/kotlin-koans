KOTLIN_VERSION = 2.3.21
KOTLIN_ZIP = kotlin-compiler-${KOTLIN_VERSION}.zip
KOTLIN_URL = https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/${KOTLIN_ZIP}
KOTLINC = $(shell which kotlinc 2>/dev/null || printf kotlin/kotlinc/bin/kotlinc)

JUNIT_VERSION = 1.11.2
JUNIT_JAR = junit-platform-console-standalone-${JUNIT_VERSION}.jar
JUNIT_URL = https://repo1.maven.org/maven2/org/junit/platform/junit-platform-console-standalone/${JUNIT_VERSION}/${JUNIT_JAR}
JUNIT_DL = junit/${JUNIT_JAR}
JUNIT ?= ${JUNIT_DL}

kotlin/${KOTLIN_ZIP}:
	@mkdir -p kotlin
	@printf "curl -LO ${KOTLIN_URL}\n"
	@cd kotlin && curl -LO ${KOTLIN_URL}

${KOTLINC}: kotlin/${KOTLIN_ZIP}
	@unzip -o -DD kotlin/${KOTLIN_ZIP} -d kotlin 2>&1 >/dev/null

${JUNIT_DL}:
	@mkdir -p junit
	@printf "curl -LO ${JUNIT_URL}\n"
	@cd junit && curl -LO ${JUNIT_URL}

.PHONY: deps
deps: ${KOTLINC} ${JUNIT_DL}

KOANS_UTIL_JAR = util/src/koans-util.jar
KOANS_DIRS = $(wildcard koans/[0-9][0-9]_*/)

# Compile shared koans util jar once (used by every koan)
${KOANS_UTIL_JAR}: ${KOTLINC}
	@${KOTLINC} util/src -d ${KOANS_UTIL_JAR}

.PHONY: test
# Run koans in order; stop at the first failing koan and print its task.md
# Usage:
#   make test            # run all koans in order
#   make test KOAN=...   # run a single koan dir, e.g. KOAN=koans/00_hello_world
#   make test-from N=12  # start from koan index N (00-42)

test: ${KOANS_UTIL_JAR}
	@set -e; \
	KOANS="$${KOAN:-${KOANS_DIRS}}"; \
	START_FROM="$${N:-}"; \
	START_FROM_PAD="$$START_FROM"; \
	case "$$START_FROM" in \
		'') ;; \
		[0-9]|[0-9][0-9]) START_FROM_PAD=$$(printf '%02d' "$$START_FROM") ;; \
	esac; \
	FOUND_START=0; \
	for d in $$KOANS; do \
		if [ -n "$$START_FROM" ]; then \
			case "$$d" in \
				koans/$${START_FROM_PAD}_*) FOUND_START=1 ;; \
			esac; \
			[ $$FOUND_START -eq 1 ] || continue; \
		fi; \
		printf "\n==> %s\n" "$$d"; \
		if ! ${KOTLINC} "$$d/src" "$$d/test" -include-runtime -classpath ${JUNIT}:${KOANS_UTIL_JAR} -d "$$d/main.jar"; then \
			printf "\nFirst failing koan (compile): %s\n\n" "$$d"; \
			cat "$$d/task.md"; \
			exit 1; \
		fi; \
		if ! java -jar ${JUNIT} execute \
			-classpath "$$d/main.jar:${KOANS_UTIL_JAR}" \
			--scan-classpath \
			--disable-banner \
			--include-engine=junit-vintage; then \
			printf "\nFirst failing koan (tests): %s\n\n" "$$d"; \
			cat "$$d/task.md"; \
			exit 1; \
		fi; \
	done; \
	printf "\nAll koans passed\n"

.PHONY: test-from
test-from:
	@$(MAKE) test N=$(N)

koans:
	@./make-koans.py
