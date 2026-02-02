package ved

import (
	"tool/exec"
	"encoding/json"
	"strings"
)

package: *".:tests" | string @tag(package)

command: run: {
	$short: "Execute the test harness."

	test_cases: exec.Run & {
		cmd: ["cue", "export", package, "-e", "{for name, c in tests {\"\\(name)\": {for setting, value in c if setting != \"assert\" {\"\\(setting)\": value }}}}"]
		stdout: string
	}

	results: {
		for test_name, test_config in json.Unmarshal(test_cases.stdout) {

			VET="\(test_name)_vet": {
				exec.Run & {
					cmd: ["cue", "vet", package, "-d", "tests.\(test_name).assert", "\(strings.Split(package, ":")[0])/\(test_name).golden.yaml"]
					stdout:      string | *"<None>"
					stderr:      string | *"<None>"
					mustSucceed: false
					success:     test_config.vets | error("""
					\n\nFAILED:	cue vet should have \([if test_config.vets {"passed"}, "failed"][0]) but didn't!

					\([if test_config.vets {stderr}, stdout][0])
					-- CUE Stacktrace --
					""")
				}
			}

			EXPORT="\(test_name)_export": {
				$after: [VET]
				exec.Run & {
					cmd: ["cue", "export", package, "-e", "tests.\(test_name).assert", "--out", "yaml"]
					stdout:      string
					stderr:      string
					mustSucceed: false
					success:     test_config.exports | error("""
					\n\nFAILED: cue export should have \([if test_config.exports {"passed"}, "failed"][0]) but didn't!

					\([if test_config.exports {stderr}, stdout][0])
					-- CUE Stacktrace --
					""")
				}
			}

			"\(test_name)_diff": {
				$after: [EXPORT]
				exec.Run & {
					cmd: ["diff", "-", "\(strings.Split(package, ":")[0])/\(test_name).golden.yaml"]
					stdin:       EXPORT.stdout
					stdout:      string
					stderr:      string
					mustSucceed: false
					success:     test_config.exports | error("""
					\n\nFAILED: diff should have \([if !test_config.diffs {"passed"}, "failed"][0]) but didn't!

					\([if test_config.diffs {stdout}, stderr][0])
					-- CUE Stacktrace --
					""")
				}
			}
		}
	}
}

command: update: {
	$short: "Update golden files for the package's test cases."

	test_cases: exec.Run & {
		cmd: ["cue", "export", package, "-e", "{for name, c in tests {\"\\(name)\": {for setting, value in c if setting != \"assert\" {\"\\(setting)\": value }}}}"]
		stdout: string
	}

	results: {
		for test_name, test_config in json.Unmarshal(test_cases.stdout)
		if test_config.vets && test_config.exports {
			"\(test_name)_export": exec.Run & {
				cmd: ["cue", "export", package, "-e", "tests.\(test_name).assert", "--force", "-o", "\(strings.Split(package, ":")[0])/\(test_name).golden.yaml"]
				stdout: string
			}
		}
	}
}
