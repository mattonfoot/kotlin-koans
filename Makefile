KOTLIN_VERSION = 2.3.21
KOTLIN_ZIP = kotlin-compiler-${KOTLIN_VERSION}.zip
KOTLIN_URL = https://github.com/JetBrains/kotlin/releases/download/v${KOTLIN_VERSION}/${KOTLIN_ZIP}
KOTLINC = "$(shell which kotlinc 2>/dev/null || printf kotlin/kotlinc/bin/kotlinc)"

JUNIT_VERSION = 1.11.2
JUNIT_JAR = junit-platform-console-standalone-${JUNIT_VERSION}.jar
JUNIT_URL = https://repo1.maven.org/maven2/org/junit/platform/junit-platform-console-standalone/${JUNIT_VERSION}/${JUNIT_JAR}
JUNIT = junit/${JUNIT_JAR}

kotlin/${KOTLIN_ZIP}:
	@mkdir -p kotlin
	@printf "curl -LO ${KOTLIN_URL}\n"
	@cd kotlin && curl -LO ${KOTLIN_URL}

${KOTLINC}: kotlin/${KOTLIN_ZIP}
	@unzip -o -DD kotlin/${KOTLIN_ZIP} -d kotlin 2>&1 >/dev/null

${JUNIT}:
	@mkdir -p junit
	@printf "curl -LO ${JUNIT_URL}\n"
	@cd junit && curl -LO ${JUNIT_URL}

.PHONY: deps
deps: ${KOTLINC} ${JUNIT}

koans:
	@./make-koans.py
