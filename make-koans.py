#!/usr/bin/env python3
import os
import shutil
import yaml

KOANS_DIR = 'koans'

MAKEFILE = """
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
	@java -jar ${JUNIT} \\
		-classpath main.jar:${KOANS_UTIL_JAR} \\
		--scan-classpath \\
		--disable-banner \\
		--include-engine=junit-vintage \\
		| sed '/Test run finished after/Q'
"""

def normalize_name(name):
    return (
        name
        .replace(' ', '_')
        .replace(',', '')
        .replace('!', '')
        .lower()
    )

def make_koans():
    index = 0
    os.mkdir(KOANS_DIR)
    with open('course-info.yaml', 'r') as course_f:
        config = yaml.safe_load(course_f)
        for section in config['content']:
            with open(os.path.join(section, 'lesson-info.yaml'), 'r') as lesson_f:
                config = yaml.safe_load(lesson_f)
                for koan in config['content']:
                    old_dir = os.path.join(section, koan)
                    new_dir = os.path.join(KOANS_DIR, "{:02d}_{}".format(
                        index, normalize_name(koan)))

                    shutil.copytree(
                        old_dir,
                        new_dir,
                        ignore=shutil.ignore_patterns('task-remote-info.yaml')
                    )

                    with open(os.path.join(new_dir, 'Makefile'), 'w') as makefile:
                        makefile.write(MAKEFILE)
                    insert_placeholders(new_dir)
                    index += 1

def insert_placeholders(koan_dir):
    task_info_path = os.path.join(koan_dir, 'task-info.yaml')
    os.mkdir(os.path.join(koan_dir, 'soln'))
    with open(task_info_path, 'r') as f:
        config = yaml.safe_load(f)
        for kt_file_config in config['files']:
            path = kt_file_config['name']
            placeholders = kt_file_config.get('placeholders')

            if path.startswith('src/'):
                shutil.copy(
                    os.path.join(koan_dir, path),
                    os.path.join(koan_dir, 'soln', os.path.basename(path))
                )

            if placeholders:
                with open(os.path.join(koan_dir, path), 'r') as kt_file:
                    s = kt_file.read()

                delta = 0
                for p in placeholders:
                    offset = p['offset'] + delta
                    s = (
                        s[0:offset]
                        + p['placeholder_text']
                        + s[offset+p['length']:]
                    )
                    delta += len(p['placeholder_text']) - p['length']

                with open(os.path.join(koan_dir, path), 'w') as kt_file:
                    kt_file.write(s)
    os.unlink(task_info_path)

if __name__ == '__main__':
    make_koans()
