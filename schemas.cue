package ved

#TestCase: {
	// Declares the struct under test.
	// For example, if you want to verify a schema, unify it here with a struct of your choosing.
	assert: _

	// Whether the `cue vet` command is expected to succeed (true) or fail (false)
	vets: bool | *true
	// Whether the `cue export` command is expected to succeed (true) or fail (false)
	exports: bool | *true
	// Whether the `diff` command is expected to show a diff (true) or show no diff (false)
	diffs: bool | *false
	// Optional error message which is expected in a command's (vet, export, diff) stderr output.
	error?: string
	// Whether to use `strings.Contains` (false) or `regexp.Find` (true)
	regex?: bool
}

#VetFails: {
	// Shorthand Schema for `assert` values that are expected to fail the `cue vet` command.
	#TestCase
	vets: false
}

#VetFailsWithErrorMsg: {
	#VetFails
	error!: string
	regex:  bool | *false
}

#ExportSucceeds: {
	// Shorthand Schema for `assert` values that are expected to fail the `cue export` command.
	#TestCase
	vets:    true
	exports: true
}

#ExportFails: {
	#TestCase
	vets:    false
	exports: false
}
