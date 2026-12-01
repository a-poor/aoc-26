---
name: roc-basics
description: Explain, write, and test Roc code for learners working with functions, types, pattern matching, strings, collections, modules, and effects.
---

# Roc language basics

These examples target Roc 0.1.0. For a language question, start with the expression or function the learner can put in their own code. A top-level `expect` shows both the call and its result. When syntax or an API differs across examples, check `roc version` and the app's platform header. [Roc tutorial](https://www.roc-lang.org/tutorial/) · [Builtin API reference](https://www.roc-lang.org/docs/main/)

## Functions, types, and local variables

A signature names the input and output types. The bars bind the arguments, and the last expression is the return value. Roc infers types when the surrounding code gives it enough information.

```roc
double : I64 -> I64
double = |n| n * 2

expect double(-3) == -6
expect [2, 3].map(double) == [4, 6]
```

Use a record for named fields and a tag union for alternatives. A `match` can unpack a tag's payload and must cover every case.

```roc
Reading : [Measured(I64), Missing]
describe : Reading -> Str
describe = |reading| match reading {
    Measured(n) => n.to_str()
    Missing => "missing"
}

expect describe(Measured(12)) == "12"
expect { name: "room", reading: Missing }.name == "room"
```

An ordinary binding uses `=`. For reassignment inside a function, declare a local with `var` and use the `$` prefix on its name. Local mutation can stay inside a pure function.

```roc
total : List(I64) -> I64
total = |values| {
    var $sum = 0
    for n in values {
        $sum = $sum + n
    }
    $sum
}
expect total([2, -5]) == -3
```

## Strings, numbers, and errors

`text.split_on("\n")` returns a list of strings, including an empty final element if the text ends in a newline. For a format that allows whitespace and blank lines, trim each line and drop empty ones before parsing. Keep those characters when they carry meaning.

```roc
parse_numbers : Str -> Try(List(I64), [BadNumStr])
parse_numbers = |text| {
    text.split_on("\n")
        .map(Str.trim)
        .keep_if(|line| line != "")
        .map_try(I64.from_str)
}

expect parse_numbers("12\r\n-3\n") == Ok([12, -3])
expect parse_numbers("12\nhello") == Err(BadNumStr)
```

`I64.from_str` parses a signed integer. Use `U64.from_str` for an unsigned one. A `Try` carries either `Ok(value)` or `Err(problem)`. Use `match` to handle both cases. Inside a function returning a compatible `Try`, `value = parse_numbers(text)?` unwraps success and returns an error early.

## Mapping, folding, and dictionaries

- `items.map(|item| ...)` returns one result per item, in order. Mapping a parser yields a list of individual parse results.
- `items.map_try(parser)` returns one `Ok` containing the parsed list or the first `Err`.
- `items.fold(initial, |state, item| ...)` walks left to right. The callback returns the next state. An empty list yields `initial`.

A frequency table uses all three dictionary operations a beginner usually needs. Create it with `Dict.empty()`, look up the old count with `.get`, and return the dictionary produced by `.insert`. The fallback `?? 0` supplies zero for a missing key.

```roc
count : List(U64) -> Dict(U64, U64)
count = |numbers| {
    numbers.fold(Dict.empty(), |counts, n| {
        previous = counts.get(n) ?? 0
        counts.insert(n, previous + 1)
    })
}

expect count([7, 2, 7]).get(7) == Ok(2)
expect count([]).get(7) == Err(KeyNotFound)
```

## Running programs and sharing code

For a small executable, save this as `main.roc` and run `roc main.roc`. The built-in platform provides `echo!`. Effectful functions use a `!` suffix and an `=>` arrow in type signatures.

```roc
main! = |_args| {
    echo!("hello\n")
    Ok({})
}
```

Use `roc repl` for expressions, `roc check main.roc` for type checking, `roc test main.roc` for top-level expectations, and `roc fmt main.roc` for formatting.

For a sibling type module, match the filename to its capitalized type name. In `Util.roc`, put public functions inside `Util :: {}.{ ... }`. In the caller, write `import Util` and call `Util.function_name(...)`. [Module reference](https://www.roc-lang.org/docs/main/langref/modules/)

For fixed text, `import "sample.txt" as sample : Str` embeds a file relative to the source at compile time. For a runtime file path, see the [basic-cli app](assets/main.roc) and its [input helper](assets/Util.roc). Together they show command-line arguments, UTF-8 file reading, and a `match` that reports read failures. [basic-cli API](https://roc-lang.github.io/basic-cli/0.28.1/)
