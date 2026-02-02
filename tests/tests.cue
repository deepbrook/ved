package tests

import "github.com/deepbrook/ved"

#SchemaTest: {
	greeting: string
	msg:      "General Kenobi!"
}

tests: test_export_succeeds: ved.#ExportSucceeds & {
	assert: #SchemaTest & {
		greeting: "hello"
	}
}
