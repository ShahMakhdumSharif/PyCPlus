# PyCPlus

PyCPlus is a compact language implementation prototype built with **Flex** and **GNU Bison**. It combines a scanner, a Bison grammar, and semantic actions to parse a small Python-inspired language and execute selected operations. The repository is intended as a readable starting point for exploring lexical analysis, grammar construction, and syntax-directed evaluation in C.

## Project contents

| File | Purpose |
| --- | --- |
| `main.l` | Flex rules that recognize keywords, identifiers, literals, operators, and line endings. |
| `main.y` | Bison grammar and C actions for expression evaluation and the prototype's statement behavior. |
| `input.txt` | Input program read by the executable. |
| `output.txt` | Output destination opened by the executable at startup; the checked-in file shows the current sample output. |

## Requirements

- A C compiler such as GCC or Clang
- Flex
- GNU Bison

On macOS, these tools are commonly installed with Homebrew (`brew install flex bison`). On Debian or Ubuntu, install the `flex`, `bison`, and `build-essential` packages. The exact package-manager commands may differ by platform.

## Build and run

From the repository root, generate the scanner and parser, compile them, and run the executable:

```sh
bison -d -o main.tab.c main.y
flex -o lex.yy.c main.l
cc -o pycplus main.tab.c lex.yy.c
./pycplus
```

The program reads `input.txt` and redirects standard output to `output.txt`. Both paths are relative to the process's current working directory, so run `pycplus` from the repository root or place the input file in the working directory. Each run replaces the contents of `output.txt`.

To try another program, edit `input.txt` and run `./pycplus` again. The generated C files and compiled executable are build artifacts and are excluded by `.gitignore`.

## Language overview

### Declarations and values

Variables use one lowercase letter (`a` through `z`) and are introduced with `var`:

```text
var:int a = 10
var:float b = 2.5
var:char c = 'x'
var:bool d = True

a = add(a, 2)
print(a)
print("ready")
```

Supported declared types are `int`, `float`, `char`, and `bool`. Values are stored in a fixed set of 26 numeric slots; conversions on assignment follow the declared type. Strings are supported as direct arguments to `print` and to the prototype's `for` form.

### Expressions

Arithmetic and comparisons use prefix, function-style forms:

```text
add(2, 3, 4)
sub(10, 3, 1)
mul(2, 5, 3)
div(9, 2)
mod(9, 2)

equal(3, 3)
not_equal(3, 4)
greater_than(5, 2)
less_than(2, 5)
greater_equal(5, 5)
less_equal(4, 5)
```

`add`, `sub`, and `mul` accept two or more operands. `div` and `mod` take two operands. Comparisons return a boolean value, printed as `True` or `False`.

### Statements and line endings

The prototype recognizes declarations, assignments, `print`, conditional blocks, `while`, a restricted `for` form, function definitions, and function-call statements. A newline acts as the statement terminator. The scanner does not currently implement source comments or multi-character identifiers.

## Current scope and limitations

This repository is an educational prototype rather than a complete Python implementation. In particular:

- `while` parses its condition and one supported body statement, but does not implement repeated loop execution.
- `for` supports printing a string or expression a fixed number of times; it does not bind or update the loop variable.
- Function definitions and calls are recognized syntactically, but arguments, return values, and function bodies are not executed as general functions.
- Conditional bodies are limited to `print` and assignment statements.
- Identifiers are single lowercase letters, and the scanner recognizes only the tokens and literal forms defined in `main.l`.
- Error recovery is basic, and error messages are written to the same output file as regular program output.

These constraints are visible in the grammar and semantic actions in `main.y`; expanding them is a natural next step for experimentation with symbol tables, control-flow execution, and function-call semantics.
