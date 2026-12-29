---
name: python-style-guide
description: Google Python Style Guide (https://google.github.io/styleguide/pyguide.html) — language rules (imports, exceptions, defaults, comprehensions, decorators, typing) and style rules (80-col lines, 4-space indent, naming, Google docstrings with Args/Returns/Raises/Yields, import ordering, strings, logging, main guard). Use whenever writing, refactoring, or reviewing Python code that should follow Google style, when the user mentions "Google style", "pyguide", pylint/Google pylintrc, Google-style docstrings, or asks if Python code is idiomatic/clean/style-compliant — even if they don't name the guide.
---

# Google Python Style Guide

Apply when writing or reviewing Python. Core rules below cover ~90% of cases. For exact wording, edge cases, or more examples, read `references/pyguide.md` (section numbers match the official guide, e.g. §3.8.3).

**Overriding principle (§4): be consistent.** When editing existing code, match surrounding style where the guide is silent. Don't use consistency to justify outdated patterns in new code.

## Language rules (§2)

- **Lint**: run `pylint` with Google pylintrc. Suppress narrowly: `# pylint: disable=invalid-name` (symbolic name, not `disable-msg`), with reason if not obvious. Unused args: `del beans, eggs  # Unused.` at top of function.
- **Imports**: `import x` for packages/modules; `from x import y` where `y` is a module. Don't import individual classes/functions (exception: `typing`, `collections.abc`, `typing_extensions` symbols). Use full package paths; no relative imports. `import y as z` only for standard abbreviations (`np`, `pd`, `tf`); `from x import y as z` for conflicts, long or generic names.
- **Exceptions**: use built-ins where they fit (`ValueError` for bad args). Never `assert` for validation — code must stay correct with asserts stripped. Custom exceptions inherit from an existing class, end in `Error`, no repetition of module name (avoid `foo.FooError`). No bare `except:` / `except Exception` unless re-raising or at an isolation point. Minimal `try` body. `finally` for cleanup.
- **Global state**: avoid mutable globals; if needed, `_private` + accessor functions. Constants fine: `_MAX_COUNT = 3`.
- **Nested functions**: only when closing over locals (other than `self`/`cls`). Don't nest just to hide — use `_name` at module level.
- **Comprehensions**: simple only. No multiple `for` clauses, no multiple filters. Otherwise loop.
- **Iterators**: `for k in d`, `for line in f`, `if x in seq` — not `.keys()`, `.readlines()`. Don't mutate container while iterating.
- **Generators**: docstring uses `Yields:`, not `Returns:`.
- **Lambdas**: one-liners only (<~60–80 chars). Prefer `operator.mul` over `lambda x, y: x * y`; prefer generator expressions over `map`/`filter` + lambda.
- **Conditional expressions**: OK if each part fits on one line.
- **Default args**: never mutable or load-time-evaluated (`b=[]`, `b={}`, `b=time.time()`). Use `b: list[int] | None = None` then `if b is None: b = []`. Tuples OK.
- **Properties**: `@property` only for cheap, trivial, unsurprising computation. Plain attribute → make it public instead.
- **Truthiness**: `if not seq:` not `if len(seq) == 0:`. `is None` / `is not None` for None checks. Never `== False`. Ints: compare explicitly (`if i % 10 == 0:`). NumPy arrays: `.size`.
- **Decorators**: judicious; docstring says it's a decorator; no I/O/external deps at decoration time. **No `staticmethod`** (use module function). `classmethod` only for named constructors or class-wide state.
- **Threading**: don't rely on atomicity of builtins. Use `queue.Queue`; else `threading` locks, prefer `threading.Condition`.
- **Power features**: avoid metaclasses, bytecode hacks, dynamic inheritance, reflection tricks, `__del__` cleanup. Stdlib users (`dataclasses`, `enum`, `abc`) fine.
- **Type annotations**: required for new/changed public APIs; strongly encouraged elsewhere.

## Style rules (§3)

- **No semicolons.** One statement per line; `if x: y` on one line only with no `else`. Never one-line `try/except`.
- **Line length 80.** Exceptions: long imports, URLs/paths in comments, pylint disable comments, when Black/Pyink can't fix. Wrap via implicit joining in `()[]{}` — **no backslash continuation** (except `with` statements needing 3+ context managers pre-3.10). Break at the highest syntactic level.
- **Parentheses** sparingly: not `if (x):` or `return (foo)`; fine for tuples and continuation.
- **Indent 4 spaces, never tabs.** Wrapped lines: align with opening delimiter or 4-space hanging indent (never 2).
- **Trailing comma** when closing bracket is on its own line, and for 1-tuples.
- **Blank lines**: 2 between top-level defs; 1 between methods and after class docstring; none right after `def` line.
- **Whitespace**: none inside brackets, none before `, ; :`, one after. No spaces around `=` for kwargs/defaults — *except* annotated defaults: `def f(a: int = 0)`. No alignment of tokens across lines.
- **Shebang**: `#!/usr/bin/env python3` only on directly executed files.
- **Strings**: f-strings, `%`, or `.format()` — not `+` for formatting. Accumulate with list + `''.join()`, not `+=` in loops. Pick one quote char per file; `"""` for docstrings always. Multi-line: implicit concatenation or `textwrap.dedent()`.
- **Logging**: literal pattern + args, never f-strings: `logging.info('Loaded %d rows from %s', n, path)`.
- **Error messages**: match the real condition, mark interpolated values clearly (e.g. `%r`), easy to grep.
- **Resources**: close files/sockets via `with` (or `contextlib.closing`).
- **TODO**: `# TODO: crbug.com/12345 - Explanation.` — link to bug/context, not a person.
- **Import order** (one per line, except `typing`/`collections.abc` names): 1) `__future__` 2) stdlib 3) third-party 4) repo subpackages. Sort each group lexicographically ignoring case by full module path. Imports at top, after module docstring.
- **Getters/setters**: only when access is costly/complex; then `get_foo()`/`set_foo()`. Otherwise public attribute or property.
- **Function length**: no hard limit; consider splitting past ~40 lines.
- **Main**: logic in `main()`, guarded by `if __name__ == '__main__':`. No side effects at import time.

### Naming (§3.16)

| Type | Public | Internal |
|---|---|---|
| Packages / Modules | `lower_with_under` | `_lower_with_under` (modules) |
| Classes / Exceptions | `CapWords` | `_CapWords` |
| Functions / Methods | `lower_with_under()` | `_lower_with_under()` |
| Constants | `CAPS_WITH_UNDER` | `_CAPS_WITH_UNDER` |
| Variables / Params / Locals | `lower_with_under` | `_lower_with_under` |

Avoid: single-char names (except loop counters, `e` in except, `f` in `with`, `_T` type vars, cited math notation), dashes in filenames, own dunder names, type-in-name (`id_to_name_dict`), unclear abbreviations, `__double_leading` (name mangling). Acronyms stay caps in CapWords: `HTTPServerError`. Tests: `test_<method>_<state>`.

### Docstrings (§3.8)

`"""` always. Summary line ≤80 chars, ends with period; blank line; then body. Required for public APIs, non-trivial or non-obvious functions. Describe behavior for callers, not implementation. Descriptive (`"""Fetches rows."""`) or imperative — consistent per file. Properties use attribute style: `"""The Bigtable path."""`. `@override` methods may omit docstring.

Module: license boilerplate, then docstring with one-line summary + description (+ optional usage). Test modules/`TestCase` methods don't need docstrings unless they add info.

```python
def fetch_rows(
    table: smalltable.Table,
    keys: Sequence[bytes | str],
    require_all_keys: bool = False,
) -> Mapping[bytes, tuple[str, ...]]:
    """Fetches rows from a Smalltable.

    Retrieves rows pertaining to the given keys from the Table instance.

    Args:
        table: An open smalltable.Table instance.
        keys: A sequence of strings representing the key of each table
            row to fetch. String keys will be UTF-8 encoded.
        require_all_keys: If True, only rows with values set for all keys
            will be returned.

    Returns:
        A dict mapping keys to the corresponding table row data fetched.

    Raises:
        IOError: An error occurred accessing the smalltable.
    """
```

Classes: one-line summary of what the instance represents, then `Attributes:` for public attributes (same format as `Args:`). Don't say "This class...". Don't list exceptions in `Raises:` that only happen on API misuse.

Comments: explain *why* for tricky code, not what. Inline comments ≥2 spaces after code, `# ` then text. Full sentences, proper punctuation.

### Type annotations (§3.19)

- Annotate public APIs and complex/stable code. No annotation needed on `self`/`cls` (use `Self` when it adds info) or `__init__ -> None`.
- `X | None` explicitly — never implicit Optional (`a: str = None` is wrong).
- Always parameterize generics: `Sequence[int]`, not `Sequence`. Prefer abstract types in params (`collections.abc.Sequence`, `Mapping`) and builtins (`list[int]`, `tuple[int, ...]`) over `typing.List`/`Tuple`. `str` not `typing.Text`.
- Signature too long → one parameter per line, trailing comma, closing `)` aligned with `def`.
- Forward refs: `from __future__ import annotations` or quoted names.
- Aliases: `CapWords`, annotated `TypeAlias`; `_` prefix if private.
- `TypeVar`/`ParamSpec`: descriptive names unless private + unconstrained (`_T`, `_P`).
- Type-only imports under `if TYPE_CHECKING:`; circular deps are a smell — refactor.
- Ignore narrowly: `# type: ignore[code]`. Use annotated assignments, not `# type:` comments.

## Reviewing code

When reviewing, cite the section (e.g. "§2.12 mutable default"), show the fix, and prioritize correctness-affecting rules (mutable defaults, bare except, assert validation, import-time side effects, logging f-strings) over cosmetics. Formatting nits that Black/Pyink would fix: mention once, suggest running the formatter.
