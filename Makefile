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

PYTHON ?= python3
TASK_MD_COLOR ?= auto
# Run behavior
# - Default: run only koans that changed since their last successful run.
# - Force full run: make test RUN_ALL=1
RUN_ALL ?= 0

KOANS_UTIL_JAR = util/src/koans-util.jar
KOANS_DIRS = $(wildcard koans/[0-9][0-9]_*/)

# Compile shared koans util jar once (used by every koan)
${KOANS_UTIL_JAR}: ${KOTLINC}
	@${KOTLINC} util/src -d ${KOANS_UTIL_JAR}

.PHONY: test
# Run all koans in order. Only print the first failure (compile or test) at the end,
# along with that koan's task.md so you know what to fix next.
# Usage:
#   make test            # run all koans in order
#   make test KOAN=...   # run a single koan dir, e.g. KOAN=koans/00_hello_world
#   make test-from N=12  # start from koan index N (00-42)

test: ${KOANS_UTIL_JAR} ${JUNIT_DL}
	@set -e; \
	KOANS="$${KOAN:-${KOANS_DIRS}}"; \
	FORCE_ONE=0; \
	if [ -n "$${KOAN:-}" ]; then FORCE_ONE=1; fi; \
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
		STAMP="$$d/.test-ok"; \
		if [ $$FORCE_ONE -eq 0 ] && [ "${RUN_ALL}" != "1" ] && [ -f "$$STAMP" ]; then \
			if [ "${KOANS_UTIL_JAR}" -nt "$$STAMP" ]; then :; \
			elif [ -e "${JUNIT}" ] && [ "${JUNIT}" -nt "$$STAMP" ]; then :; \
			elif find "$$d/src" "$$d/test" -name '*.kt' -newer "$$STAMP" -print -quit 2>/dev/null | grep -q .; then :; \
			else \
				printf "==> %s (cached)\n" "$$d"; \
				continue; \
			fi; \
		fi; \
		printf "\n==> %s\n" "$$d"; \
		TMP_COMPILE=$$(mktemp -t koan-compile.XXXXXX); \
		if ! ${KOTLINC} "$$d/src" "$$d/test" -include-runtime -classpath ${JUNIT}:${KOANS_UTIL_JAR} -d "$$d/main.jar" >"$$TMP_COMPILE" 2>&1; then \
			rm -f "$$STAMP" 2>/dev/null || true; \
			if [ "${TASK_MD_COLOR}" = "always" ] || { [ "${TASK_MD_COLOR}" = "auto" ] && [ -t 1 ] && [ -z "$${NO_COLOR}" ] && [ "$${TERM}" != "dumb" ]; }; then \
				BOLD=$$(printf '\033[1m'); RED=$$(printf '\033[31m'); RESET=$$(printf '\033[0m'); \
				printf "\n$${BOLD}$${RED}First failing koan (compile): %s$${RESET}\n\n" "$$d"; \
			else \
				printf "\nFirst failing koan (compile): %s\n\n" "$$d"; \
			fi; \
			cat "$$TMP_COMPILE"; \
			rm -f "$$TMP_COMPILE"; \
			printf "\n"; \
			${PYTHON} ./format-task-md.py --color ${TASK_MD_COLOR} "$$d/task.md"; \
			exit 1; \
		fi; \
		rm -f "$$TMP_COMPILE"; \
		TMP_OUT=$$(mktemp -t koan-junit.XXXXXX); \
		if java -jar ${JUNIT} execute \
			-classpath "$$d/main.jar:${KOANS_UTIL_JAR}" \
			--scan-classpath \
			--disable-banner \
			--include-engine=junit-vintage >"$$TMP_OUT" 2>&1; then \
			rm -f "$$TMP_OUT"; \
			touch "$$STAMP"; \
		else \
			rm -f "$$STAMP" 2>/dev/null || true; \
			if [ "${TASK_MD_COLOR}" = "always" ] || { [ "${TASK_MD_COLOR}" = "auto" ] && [ -t 1 ] && [ -z "$${NO_COLOR}" ] && [ "$${TERM}" != "dumb" ]; }; then \
				BOLD=$$(printf '\033[1m'); RED=$$(printf '\033[31m'); RESET=$$(printf '\033[0m'); \
				printf "\n$${BOLD}$${RED}First failing koan (tests): %s$${RESET}\n\n" "$$d"; \
			else \
				printf "\nFirst failing koan (tests): %s\n\n" "$$d"; \
			fi; \
			${PYTHON} ./format-junit-output.py --first-failure --color ${TASK_MD_COLOR} "$$TMP_OUT"; \
			rm -f "$$TMP_OUT"; \
			printf "\n"; \
			${PYTHON} ./format-task-md.py --color ${TASK_MD_COLOR} "$$d/task.md"; \
			exit 1; \
		fi; \
	done; \
	printf "\nAll koans passed\n"

.PHONY: test-from
test-from:
	@$(MAKE) test N=$(N)


koans:
	@./make-koans.py
