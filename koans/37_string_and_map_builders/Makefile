
JUNIT ?= $(shell printf ../../junit/*.jar)
KOTLINC = $(shell which kotlinc 2>/dev/null || printf ../../kotlin/kotlinc/bin/kotlinc)
KOANS_UTIL_JAR = ../../util/src/koans-util.jar

# Compile koans.util
${KOANS_UTIL_JAR}:
	@cd ../../util/src && ${KOTLINC} . -d koans-util.jar

# Compile jar with junit, utils, and kotlin runtime
.PHONY: main.jar 
main.jar: ${KOANS_UTIL_JAR}
	@${KOTLINC} src test -include-runtime -classpath ${JUNIT}:${KOANS_UTIL_JAR} -d main.jar

# Execute JUNIT runner on jar
.PHONY: test
test: main.jar
	@java -jar ${JUNIT} \
		-classpath main.jar:${KOANS_UTIL_JAR} \
		--scan-classpath \
		--disable-banner \
		--include-engine=junit-vintage \
		| sed '/Test run finished after/Q'
