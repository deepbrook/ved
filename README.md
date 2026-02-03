# VED - Vet, Export, Diff

A simple set of CUE Workflow commands enabling you to write and execute tests just a tad faster.

## Getting started

First, create your tests in a package of your choosing - `ved` was written following @mogsie's
post on [CUElang discussions](https://github.com/cue-lang/cue/discussions/2902), and as such
expects a `tests` package by default. You may, however, name it any way you like.


```
> cat tests.cue
package tests

import "github.com/deepbrook/ved"


#SchemaTest: {
    G=greeting: string
    msg: "\(G) there!"
}

tests: MY_FIRST_TEST: ved.#ExportSucceeds & {
    assert: #SchemaTest & {
         greeting: "hello"
    }
}

```

Mogsie's approach uses "golden" files; files whose contents is considered correct and expected behaviour.

If you haven't created these files, `ved` can do this for you:

```
> cue cmd update github.com/deepbrook/ved@v0.1
```

Note that this assumes you're in the same dir as `tests.cue` and the package is named `tests` - if it isn't,
you can pass `-t package=$PATH_TO_PACKAGE` to the workflow commands.

This generates a golden file (by running `cue export`) for all tests whose `exports` field has a value of `true`.

It'll be named `MY_FIRST_TEST.golden.yaml` and live in the same directory as your `tests` package (default `.`)

```
> cat MY_FIRST_TEST.golden.yaml
greeting: hello
msg: hello there!
```

Let's run our test harness:

```
> cue cmd run github.com/deepbrook/ved@v0.1
```

No errors, no failures - all good!

Now, let's see what happens when we change our schema:

```
#SchemaTest: {
    greeting: string
    msg: "General Kenobi!"
}
```

Results in:

```
❯ cue cmd run github.com/deepbrook/ved@v0.1
command.run.results.MY_FIRST_TEST.success:

FAILED:	cue vet should have passed but didn't!

msg: conflicting values "General Kenobi!" and "hello there!":
    ./test_export_succeeds.golden.yaml:2:6
    ./tests.cue:7:10
    ./tests.cue:11:13

```

