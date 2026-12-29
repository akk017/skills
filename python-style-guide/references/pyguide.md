# Google Python Style Guide — Full Reference

Source: https://google.github.io/styleguide/pyguide.html. Section numbers match the official guide. Read the section you need; grep for `### 2.12` etc.

## Contents
- 1 Background
- 2 Language Rules: 2.1 Lint · 2.2 Imports · 2.3 Packages · 2.4 Exceptions · 2.5 Mutable Global State · 2.6 Nested Functions/Classes · 2.7 Comprehensions · 2.8 Default Iterators · 2.9 Generators · 2.10 Lambdas · 2.11 Conditional Expressions · 2.12 Default Args · 2.13 Properties · 2.14 True/False · 2.16 Lexical Scoping · 2.17 Decorators · 2.18 Threading · 2.19 Power Features · 2.20 `__future__` · 2.21 Type Annotations
- 3 Style Rules: 3.1 Semicolons · 3.2 Line Length · 3.3 Parentheses · 3.4 Indentation · 3.5 Blank Lines · 3.6 Whitespace · 3.7 Shebang · 3.8 Comments & Docstrings · 3.10 Strings · 3.11 Resources · 3.12 TODO · 3.13 Import Formatting · 3.14 Statements · 3.15 Getters/Setters · 3.16 Naming · 3.17 Main · 3.18 Function Length · 3.19 Type Annotations
- 4 Parting Words

(No §2.15 or §3.9 exist in the guide.)

---

## 1 Background
List of dos and don'ts for Python at Google. Teams commonly use **Black** or **Pyink** auto-formatters to avoid formatting debates.

## 2 Python Language Rules

### 2.1 Lint
- Run `pylint` using the Google pylintrc. Suppress only inappropriate warnings so real issues aren't hidden.
- Line-level suppression: trailing `# pylint: disable=<symbolic-name>`. Use symbolic names (e.g. `empty-docstring`); Google-specific ones start with `g-`. Add an explanation if the name doesn't make the reason clear. `pylint: disable-msg` is deprecated.
- Discover: `pylint --list-msgs`, `pylint --help-msg=<name>`.
- Unused arguments: delete at top of function with a comment.
  ```python
  def viking_cafe_order(spam: str, beans: str, eggs: str | None = None) -> str:
      del beans, eggs  # Unused by vikings.
      return spam + spam + spam
  ```
  Naming an arg `_`, prefixing `unused_`, or assigning to `_` is no longer encouraged: breaks callers passing by name and doesn't enforce non-use.

### 2.2 Imports
Use `import` only for packages and modules, not individual types/classes/functions.
- `import x` for packages and modules.
- `from x import y` where `x` is the package prefix and `y` the module name.
- `from x import y as z` when: two modules named `y`; `y` conflicts with a top-level name; `y` conflicts with a common public-API parameter name (e.g. `features`); `y` is inconveniently long; `y` is too generic (`from storage.file_system import options as fs_options`).
- `import y as z` only for standard abbreviations (`import numpy as np`).
- No relative imports, even within the same package. Use full package name.
```python
# Yes
from sound.effects import echo
echo.EchoFilter(input, output, delay=0.7, atten=4)
```
**2.2.4.1 Exemptions:** symbols from `typing`, `collections.abc`, `typing_extensions` (for static analysis/type checking), and redirects from `six.moves` may be imported directly.

### 2.3 Packages
Import each module by its full package path.
```python
# Yes
import absl.flags
from doctor.who import jodie
_FOO = absl.flags.DEFINE_string(...)

# Yes (common)
from absl import flags
from doctor.who import jodie
_FOO = flags.DEFINE_string(...)

# No: ambiguous, depends on sys.path
import jodie
```
Don't assume the main binary's directory is on `sys.path`.

### 2.4 Exceptions
Allowed, used carefully.
- Use built-in exception classes when they fit. Raise `ValueError` for programming mistakes like violated preconditions (e.g. invalid argument).
- **Don't use `assert` for conditionals or argument validation.** Code must be correct with asserts removed (they may not run, e.g. `python -O`). Asserts OK for tests and internal correctness checks.
- Libraries/packages may define their own exceptions; must inherit from an existing exception class. Names end in `Error` and shouldn't stutter (`foo.FooError` is bad).
- Never bare `except:`; don't catch `Exception`/`StandardError` unless (a) re-raising, or (b) creating an isolation point (e.g. outermost block of a thread) where exceptions are recorded and suppressed. Bare `except:` catches `SystemExit`, `KeyboardInterrupt`, `NameError` from typos, etc.
- Minimize code in `try`. Larger body → more chance of hiding unrelated errors.
- Use `finally` for cleanup that must run (closing files, etc.).
```python
# Yes
def connect_to_next_port(self, minimum: int) -> int:
    """Connects to the next available port.

    Args:
      minimum: A port value greater or equal to 1024.

    Returns:
      The new minimum port.

    Raises:
      ConnectionError: If no available port is found.
    """
    if minimum < 1024:
        # Note that this raising of ValueError is not mentioned in the doc
        # string's "Raises:" section because it is not appropriate to
        # guarantee this specific behavioral reaction to API misuse.
        raise ValueError(f'Min. port must be at least 1024, not {minimum}.')
    port = self._find_next_open_port(minimum)
    if port is None:
        raise ConnectionError(
            f'Could not connect to service on port {minimum} or higher.')
    # The code does not depend on the result of this assert.
    assert port >= minimum, (
        f'Unexpected port {port} when minimum was {minimum}.')
    return port

# No
def connect_to_next_port(self, minimum: int) -> int:
    assert minimum >= 1024, 'Minimum port must be at least 1024.'
    # The following code depends on the previous assert.
    port = self._find_next_open_port(minimum)
    assert port is not None
    # The type checking of the return statement relies on the assert.
    return port
```

### 2.5 Mutable Global State
Avoid. Breaks encapsulation; can change module behavior at import.
If unavoidable: declare at module level or as class attribute, `_private`; expose via public functions/classmethods; explain design reason in a comment or linked doc.
Constants are encouraged: `_MAX_HOLY_HANDGRENADE_COUNT = 3` (internal), `SIR_LANCELOTS_FAVORITE_COLOR = "blue"` (public).

### 2.6 Nested/Local/Inner Classes and Functions
Fine with caveats. Avoid nested functions/classes except when closing over a local value other than `self`/`cls`. Don't nest just to hide from module users — prefix module-level name with `_` so tests can still access it. Inner classes are fine.

### 2.7 Comprehensions & Generator Expressions
OK for simple cases. Each portion (mapping expr, `for` clause, filter) must fit on one line. **Multiple `for` clauses or filter expressions not permitted.** Optimize for readability.
```python
# Yes
result = [mapping_expr for value in iterable if filter_expr]
result = [
    is_valid(metric={'key': value})
    for value in interesting_iterable
    if a_longer_filter_expression(value)
]
descriptive_name = [
    transform({'key': key, 'value': value}, color='black')
    for key, value in generate_iterable(some_input)
    if complicated_condition_is_met(key, value)
]
unique_names = {user.name for user in users if user is not None}
return {x: complicated_transform(x)
        for x in long_generator_function(parameter)
        if x is not None}
return (x**2 for x in range(10))

# No
result = [(x, y) for x in range(10) for y in range(5) if x * y > 10]
return (
    (x, y, z)
    for x in range(5)
    for y in range(5)
    if x != y
    for z in range(5)
    if y != z
)
```

### 2.8 Default Iterators and Operators
Use default iterators/membership for types that support them. Don't mutate a container while iterating.
```python
# Yes
for key in adict: ...
if obj in alist: ...
for line in afile: ...
for k, v in adict.items(): ...

# No
for key in adict.keys(): ...
for line in afile.readlines(): ...
```

### 2.9 Generators
Fine. Use `Yields:` not `Returns:` in docstring. If the generator manages an expensive resource, force cleanup (e.g. wrap in a context manager, PEP 533).

### 2.10 Lambda Functions
OK for one-liners. Prefer generator expressions over `map()`/`filter()` with lambda. If code spans multiple lines or exceeds ~60–80 chars, use a regular nested function. For common operations use `operator` (`operator.mul` instead of `lambda x, y: x * y`).

### 2.11 Conditional Expressions
OK for simple cases. Each portion (true-expr, if-expr, else-expr) must fit on one line; otherwise use a full `if` statement.
```python
# Yes
one_line = 'yes' if predicate(value) else 'no'
slightly_split = ('yes' if predicate(value)
                  else 'no, nein, nyet')
the_longest_ternary_style_that_can_be_done = (
    'yes, true, affirmative, confirmed, correct'
    if predicate(value)
    else 'no, false, negative, nay')

# No
bad_line_breaking = ('yes' if predicate(value) else
                     'no')
portion_too_long = ('yes'
                    if some_long_module.some_long_predicate_function(
                        really_long_variable_name)
                    else 'no, false, negative, nay')
```

### 2.12 Default Argument Values
OK, but **no mutable objects** as defaults. Defaults evaluated once at module load.
```python
# Yes
def foo(a, b=None):
    if b is None:
        b = []
def foo(a, b: Sequence | None = None):
    if b is None:
        b = []
def foo(a, b: Sequence = ()):  # Empty tuple OK since tuples are immutable.
    ...

# No
def foo(a, b=[]): ...
def foo(a, b=time.time()): ...   # Is `b` supposed to represent when this module was loaded?
def foo(a, b=_FOO.value): ...    # sys.argv has not yet been parsed...
def foo(a, b: Mapping = {}): ... # Could still get passed to unchecked code.
```

### 2.13 Properties
Use for trivial computation/derived values only: cheap, straightforward, unsurprising. Create with `@property`; hand-written descriptors are a power feature. Don't use a property to merely get/set an internal attribute — make it public. Don't use properties for computation subclasses may want to override.

### 2.14 True/False Evaluations
Use implicit false where possible (`0`, `None`, `[]`, `{}`, `''` are false).
- Check `None` with `is None` / `is not None` — e.g. when a `None`-default arg might be set to a falsy value.
- Never compare a boolean to `False` with `==`. Use `if not x:`. To distinguish `False` from `None`: `if not x and x is not None:`.
- Sequences: `if seq:` / `if not seq:`, not `len()`.
- Integers: implicit false risky (could accidentally treat `None` as 0). Explicit compare with `0` OK when known int and not result of `len()`.
- `'0'` (string) is truthy.
- NumPy arrays may raise in boolean context; use `.size`: `if not users.size:`.
```python
# Yes
if not users:
    print('no users')
if i % 10 == 0:
    self.handle_multiple_of_ten()
def f(x=None):
    if x is None:
        x = []

# No
if len(users) == 0:
    print('no users')
if not i % 10:
    self.handle_multiple_of_ten()
def f(x=None):
    x = x or []
```

### 2.16 Lexical Scoping
OK to use. Nested functions can read but not assign enclosing variables (without `nonlocal`). Any assignment makes a name local to the whole block — even uses before the assignment.
```python
i = 4
def foo(x: Iterable[int]):
    def bar():
        print(i, end='')
    # ...
    for i in x:  # Ah, i *is* local to foo, so this is what bar sees
        print(i, end='')
    bar()
# foo([1, 2, 3]) prints "1 2 3 3", not "1 2 3 4".
```

### 2.17 Function and Method Decorators
Use judiciously when there's a clear advantage.
- Same import and naming guidelines as functions. Decorator docstring must state it's a decorator. Write unit tests.
- No external dependencies (files, sockets, DB connections) in the decorator itself — it runs at import time (including `pydoc`). A decorator called with valid params should succeed in all cases.
- Decorators are "top-level code" (§3.17).
- **Never use `staticmethod`** unless forced to by an existing library API. Write a module-level function.
- `classmethod` only for named constructors or class-specific routines modifying necessary global state (e.g. a process-wide cache).

### 2.18 Threading
Don't rely on atomicity of built-in types (dict ops may be non-atomic if `__hash__`/`__eq__` are Python methods; variable assignment atomicity is not guaranteed). Use `queue.Queue` for inter-thread data. Otherwise `threading` module and its locks; prefer `threading.Condition` over lower-level locks.

### 2.19 Power Features
Avoid: custom metaclasses, bytecode access, on-the-fly compilation, dynamic inheritance, object reparenting, import hacks, reflection (some `getattr()` uses), modifying system internals, `__del__` cleanup. Stdlib modules using these internally are fine (`abc.ABCMeta`, `dataclasses`, `enum`).

### 2.20 Modern Python: `from __future__` imports
Encouraged. Keep them even if currently unused (prevents later edits from depending on old semantics). Remove only once sure the code runs only where the feature is default. E.g. `from __future__ import generator_stop` for code possibly run on 3.5.

### 2.21 Type Annotated Code
- Strongly encouraged when updating code. Adding or modifying public APIs requires annotations and enabling type checking (e.g. pytype / pyrefly) in the build.
- Annotations in source; `.pyi` stubs for third-party or extension modules.
- If a tool issue blocks adoption, add a TODO or bug link.
```python
def func(a: int) -> list[int]: ...
a: SomeType = some_func()
```

---

## 3 Python Style Rules

### 3.1 Semicolons
Don't terminate lines with semicolons; don't put two statements on one line.

### 3.2 Line Length
**Maximum 80 characters.** Explicit exceptions:
- Long import statements.
- URLs, pathnames, or long flags in comments.
- Long string module-level constants without whitespace that would be inconvenient to split (URLs, paths).
- Pylint disable comments.
- When Black/Pyink can't fix it and manual breaking isn't sensible.

Don't use backslash continuation, except for `with` statements requiring three or more context managers (pre-parenthesized-with syntax). Use implicit joining inside `()`, `[]`, `{}`; add parentheses if needed.
```python
# Yes
foo_bar(self, width, height, color='black', design=None, x='foo',
        emphasis=None, highlight=0)

if (width == 0 and height == 0 and
    color == 'red' and emphasis == 'strong'):

(bridge_questions.clarification_on
 .average_airspeed_of.unladen_swallow) = 'African or European?'

with (
    very_long_first_expression_function() as spam,
    very_long_second_expression_function() as beans,
    third_thing() as eggs,
):
    place_order(eggs, beans, spam, beans)

# No
if width == 0 and height == 0 and \
    color == 'red' and emphasis == 'strong':

bridge_questions.clarification_on \
    .average_airspeed_of.unladen_swallow = 'African or European?'
```
Long strings: parenthesized implicit concatenation.
```python
x = ('This will build a very long long '
     'long long long long long long string')
```
Break at the highest syntactic level; if breaking twice, same level both times.
```python
# Yes
bridgekeeper.answer(
    name="Arthur", quest=questlib.find(owner="Arthur", perilous=True))
answer = (a_long_line().of_chained_methods()
          .that_eventually_provides().an_answer())
if (
    config is None
    or 'editor.language' not in config
    or config['editor.language'].use_spaces is False
):
    use_tabs()

# No
bridgekeeper.answer(name="Arthur", quest=questlib.find(
    owner="Arthur", perilous=True))
answer = a_long_line().of_chained_methods().that_eventually_provides(
    ).an_answer()
if (config is None or 'editor.language' not in config or config[
    'editor.language'].use_spaces is False):
    use_tabs()
```
Long URL in a comment: own line.
```python
# Yes
# See details at
# http://www.example.com/us/developer/documentation/api/content/v2.0/csv_file_name_extension_full_specification.html

# No
# See details at
# http://www.example.com/us/developer/documentation/api/content/\
# v2.0/csv_file_name_extension_full_specification.html
```

### 3.3 Parentheses
Use sparingly. Fine around tuples and for implicit line continuation. Don't use in return statements or conditionals unless needed for continuation or tuples.
```python
# Yes
if foo:
    bar()
while x:
    x = bar()
if x and y:
    bar()
if not x:
    bar()
return foo
for (x, y) in dict.items(): ...
onesie = (foo,)
return (spam, beans)

# No
if (x):
    bar()
if not(x):
    bar()
return (foo)
```

### 3.4 Indentation
**4 spaces. Never tabs.** Continuation lines: align vertically with opening delimiter, or 4-space hanging indent (nothing on the opening line). Closing bracket at end of expression or on its own line aligned with the line that opened it.
```python
# Yes
foo = long_function_name(var_one, var_two,
                         var_three, var_four)
meal = (spam,
        beans)
foo = {
    'long_dictionary_key': value1 +
                           value2,
    ...
}
foo = long_function_name(
    var_one, var_two, var_three,
    var_four)
meal = (
    spam,
    beans)
foo = {
    'long_dictionary_key':
        long_dictionary_value,
    ...
}

# No
foo = long_function_name(var_one, var_two,
    var_three, var_four)
meal = (spam,
    beans)
foo = long_function_name(
  var_one, var_two, var_three,
  var_four)
foo = {
    'long_dictionary_key':
    long_dictionary_value,
    ...
}
```

#### 3.4.1 Trailing commas
Recommended when closing bracket is on a separate line from the last element, and required for single-element tuples. Formatters treat a trailing comma as a hint to put one item per line.
```python
# Yes
golomb3 = [0, 1, 3]
golomb4 = [
    0,
    1,
    4,
    6,
]

# No
golomb4 = [
    0,
    1,
    4,
    6,]
```

### 3.5 Blank Lines
Two blank lines between top-level definitions. One between method definitions and between class docstring and first method. No blank line after a `def` line. Single blank lines within functions as judged appropriate.

### 3.6 Whitespace
- No whitespace inside parentheses, brackets, braces.
- No whitespace before comma, semicolon, colon; whitespace after them except at end of line.
- No whitespace before open paren/bracket of calls, indexing, slicing.
- No trailing whitespace.
- Surround binary operators (assignment, comparison, boolean) with single spaces. Use judgment for arithmetic.
- No spaces around `=` for keyword args or default values — except when a type annotation is present: `def complex(real, imag: float = 0.0)`.
- Don't align tokens across consecutive lines (maintenance burden).
```python
# Yes
spam(ham[1], {'eggs': 2}, [])
if x == 4:
    print(x, y)
x, y = y, x
spam(1)
dict['key'] = list[index]
x == 1
def complex(real, imag=0.0): return Magic(r=real, i=imag)
def complex(real, imag: float = 0.0): return Magic(r=real, i=imag)
foo = 1000  # comment
long_name = 2  # comment that should not be aligned

# No
spam( ham[ 1 ], { 'eggs': 2 }, [ ] )
if x == 4 :
    print(x , y)
x , y = y , x
spam (1)
dict ['key'] = list [index]
x<1
def complex(real, imag = 0.0): return Magic(r = real, i = imag)
def complex(real, imag: float=0.0): return Magic(r = real, i = imag)
foo       = 1000  # comment
long_name = 2     # comment that should not be aligned
```

### 3.7 Shebang Line
Most `.py` files don't need one. Start the main file of a program with `#!/usr/bin/env python3` (with optional single-letter args per PEP 394) or `#!/usr/bin/python3`. Only needed for files executed directly.

### 3.8 Comments and Docstrings

#### 3.8.1 Docstrings
Always `"""` (PEP 257). Summary: one physical line ≤80 chars, ending in `.`, `?` or `!`. Then blank line, then rest, starting at same cursor position as the first quote.

#### 3.8.2 Modules
Every file has license boilerplate appropriate to the project (Apache 2.0, BSD, LGPL, GPL…). Start with a module docstring:
```python
"""A one-line summary of the module or program, terminated by a period.

Leave one blank line.  The rest of this docstring should contain an
overall description of the module or program.  Optionally, it may also
contain a brief description of exported classes and functions and/or usage
examples.

Typical usage example:

  foo = ClassFoo()
  bar = foo.function_bar()
"""
```
**3.8.2.1 Test modules:** module docstrings not required. Only include if adding info (how to run, unusual setup, external dependencies). Don't write docstrings that repeat the name (`"""Tests for foo.bar."""`).

#### 3.8.3 Functions and Methods
"Function" includes methods, generators, properties. Docstring mandatory for every function that is: part of the public API, nontrivial size, or non-obvious logic.
- Give enough info to call it without reading the code. Describe calling syntax and semantics, not implementation (unless relevant to use). Mention side effects (e.g. mutates argument). Tricky implementation details go in comments near the code.
- Descriptive (`"""Fetches rows from a Bigtable."""`) or imperative (`"""Fetch rows from a Bigtable."""`) — consistent within a file.
- `@property` docstrings: attribute style (`"""The Bigtable path."""`, not `"""Returns the Bigtable path."""`).
- Sections (heading ends with colon; body uses 2- or 4-space hanging indent, consistent per file). Can omit when function is simple and name+one-liner suffice.
  - **Args:** list each parameter by name, then colon + space or newline, then description. Wrapped lines indented. If not annotated, include required type. `*foo`/`**bar` listed as `*foo` and `**bar`.
  - **Returns:** (or **Yields:** for generators) type and semantics of the return value. If function returns `None` only, omit. If docstring starts with "Returns"/"Yields" (e.g. `"""Returns row from Bigtable as a tuple of strings."""`) and the opening sentence suffices, section may be omitted. Tuples: describe as a whole (`A tuple (mat_a, mat_b), where mat_a is ..., and ...`); don't imitate NumPy-style named tuple returns.
  - **Yields:** document the object returned by `next()`, not the generator.
  - **Raises:** all exceptions relevant to the interface, then description, same format as Args. Don't document exceptions raised when the API is misused (would make misuse part of the contract).
```python
def fetch_smalltable_rows(
    table_handle: smalltable.Table,
    keys: Sequence[bytes | str],
    require_all_keys: bool = False,
) -> Mapping[bytes, tuple[str, ...]]:
    """Fetches rows from a Smalltable.

    Retrieves rows pertaining to the given keys from the Table instance
    represented by table_handle.  String keys will be UTF-8 encoded.

    Args:
        table_handle: An open smalltable.Table instance.
        keys: A sequence of strings representing the key of each table
          row to fetch.  String keys will be UTF-8 encoded.
        require_all_keys: If True only rows with values set for all keys will be
          returned.

    Returns:
        A dict mapping keys to the corresponding table row data
        fetched. Each row is represented as a tuple of strings. For
        example:

        {b'Serak': ('Rigel VII', 'Preparer'),
         b'Zim': ('Irk', 'Invader'),
         b'Lrrr': ('Omicron Persei 8', 'Emperor')}

        Returned keys are always bytes.  If a key from the keys argument is
        missing from the dictionary, then that row was not found in the
        table (and require_all_keys must have been False).

    Raises:
        IOError: An error occurred accessing the smalltable.
    """
```
Also allowed — line break after `Args:` entry name:
```python
    Args:
      table_handle:
        An open smalltable.Table instance.
```

**3.8.3.1 Overridden methods:** a method decorated with `@override` (from `typing_extensions` or `typing`) doesn't need a docstring unless it materially refines the base contract. Without `@override`, a docstring is required (`"""See base class."""` acceptable in older code).
```python
# Yes
class Child(Parent):
    @override
    def do_something(self):
        pass

# No
class Child(Parent):
    def do_something(self):
        pass
```

#### 3.8.4 Classes
Docstring below the class definition. Start with one-line summary of what the instance represents. Document public attributes (not properties) in an `Attributes:` section, same format as `Args:`. Subclasses of `Exception` describe what the exception represents, not the context where it's raised. Don't repeat unnecessary info like "class".
```python
class SampleClass:
    """Summary of class here.

    Longer class information...
    Longer class information...

    Attributes:
        likes_spam: A boolean indicating if we like SPAM or not.
        eggs: An integer count of the eggs we have laid.
    """

    def __init__(self, likes_spam: bool = False):
        """Initializes the instance based on spam preference.

        Args:
          likes_spam: Defines if instance exhibits this preference.
        """
        self.likes_spam = likes_spam
        self.eggs = 0

    @property
    def butter_sticks(self) -> int:
        """The number of butter sticks we have."""

# Yes
class CheeseShopAddress:
    """The address of a cheese shop.

    ...
    """

class OutOfCheeseError(Exception):
    """No more cheese is available."""

# No
class CheeseShopAddress:
    """Class that describes the address of a cheese shop.

    ...
    """

class OutOfCheeseError(Exception):
    """Raised when no more cheese is available."""
```

#### 3.8.5 Block and Inline Comments
Comment tricky parts. Complicated operations get a few lines of comments before the operation. Non-obvious ones get end-of-line comments, starting at least 2 spaces from code, `#` followed by a space.
```python
# We use a weighted dictionary search to find out where i is in
# the array.  We extrapolate position based on the largest num
# in the array and the array size and then do binary search to
# get the exact number.

if i & (i-1) == 0:  # True if i is 0 or a power of 2.
```
Never describe the code itself — assume the reader knows Python better than you.
```python
# BAD COMMENT: Now go through the b array and make sure whenever i occurs
# the next element is i+1
```

#### 3.8.6 Punctuation, Spelling, and Grammar
Comments should read like narrative text with proper capitalization and punctuation. Complete sentences preferred; end-of-line comments can be less formal, but be consistent.

### 3.10 Strings
Use f-strings, `%`, or `.format()`, even when params are all strings. A single `+` join is OK but don't format with `+`.
```python
# Yes
x = f'name: {name}; score: {n}'
x = '%s, %s!' % (imperative, expletive)
x = '{}, {}'.format(first, second)
x = 'name: %s; score: %d' % (name, n)
x = a + b

# No
x = first + ', ' + second
x = 'name: ' + name + '; score: ' + str(n)
```
Don't accumulate with `+`/`+=` in loops (quadratic). Use list + `''.join()` or `io.StringIO`.
```python
# Yes
items = ['<table>']
for last_name, first_name in employee_list:
    items.append('<tr><td>%s, %s</td></tr>' % (last_name, first_name))
items.append('</table>')
employee_table = ''.join(items)

# No
employee_table = '<table>'
for last_name, first_name in employee_list:
    employee_table += '<tr><td>%s, %s</td></tr>' % (last_name, first_name)
employee_table += '</table>'
```
Be consistent with quote char within a file. Use the other one to avoid backslash-escaping.
```python
# Yes
Python('Why are you hiding your eyes?')
Gollum("I'm scared of lint errors.")
Narrator('"Good!" thought a happy Python reviewer.')

# No
Python("Why are you hiding your eyes?")
Gollum('The lint. It burns. It burns us.')
Gollum("Always the great lint. Watching. Watching.")
```
Prefer `"""` for multi-line strings. Projects may use `'''` for all non-docstring multi-line strings iff they use `'` for regular strings. Docstrings must use `"""`.
Multi-line strings don't flow with indentation; use concatenated single-line strings or `textwrap.dedent()`.
```python
# No
long_string = """This is pretty ugly.
Don't do this.
"""

# Yes
long_string = """This is fine if your use case can accept
    extraneous leading spaces."""
long_string = ("And this is fine if you cannot accept\n" +
               "extraneous leading spaces.")
long_string = ("And this too is fine if you cannot accept\n"
               "extraneous leading spaces.")
import textwrap
long_string = textwrap.dedent("""\
    This is also fine, because textwrap.dedent()
    will collapse common leading spaces in each line.""")
```
A backslash escaping a newline inside a string literal doesn't violate the continuation ban.

#### 3.10.1 Logging
For functions expecting a pattern string with `%` placeholders as first arg: always pass a string literal (not f-string) as first arg, pattern params as subsequent args. Lets log-collection tools aggregate, and avoids rendering messages no logger outputs.
```python
# Yes
import tensorflow as tf
logger = tf.get_logger()
logger.info('TensorFlow Version is: %s', tf.__version__)

import os
from absl import logging
logging.info('Current $PAGER is: %s', os.getenv('PAGER', default=''))

homedir = os.getenv('HOME')
if homedir is None or not os.access(homedir, os.W_OK):
    logging.error('Cannot write to home directory, $HOME=%r', homedir)

# No
import os
from absl import logging
logging.info('Current $PAGER is:')
logging.info(os.getenv('PAGER', default=''))

homedir = os.getenv('HOME')
if homedir is None or not os.access(homedir, os.W_OK):
    logging.error(f'Cannot write to home directory, $HOME={homedir!r}')
```

#### 3.10.2 Error Messages
Error messages (exception messages, logs shown to users) should:
1. Precisely match the actual error condition.
2. Make interpolated pieces clearly identifiable.
3. Allow simple automated processing (e.g. grepping).
```python
# Yes
if not 0 <= p <= 1:
    raise ValueError(f'Not a probability: {p=}')

try:
    os.rmdir(workdir)
except OSError as error:
    logging.warning('Could not remove directory (reason: %r): %r',
                    error, workdir)

# No
if p < 0 or p > 1:  # PROBLEM: also false for float('nan')!
    raise ValueError(f'Not a probability: {p=}')

try:
    os.rmdir(workdir)
except OSError:
    # PROBLEM: Message makes an assumption that might not be true:
    # Deletion might have failed for some other reason, misleading
    # whoever has to debug this.
    logging.warning('Directory already was deleted: %s', workdir)

try:
    os.rmdir(workdir)
except OSError:
    # PROBLEM: The message is harder to grep for than necessary, and
    # not universally non-confusing for all possible values of `workdir`.
    # Imagine someone calling a library function with such code
    # using a name such as workdir = 'deleted'. The warning would read:
    # "The deleted directory could not be deleted."
    logging.warning('The %s directory could not be deleted.', workdir)
```

### 3.11 Files, Sockets, and Similar Stateful Resources
Explicitly close when done. Don't rely on `__del__`/GC (no guarantee when or if it runs; leaks descriptors; hides bugs). Use `with`:
```python
with open("hello.txt") as hello_file:
    for line in hello_file:
        print(line)

import contextlib
with contextlib.closing(urllib.urlopen("http://www.python.org/")) as front_page:
    for line in front_page:
        print(line)
```
If context-based management is infeasible, document clearly how lifetime is managed.

### 3.12 TODO Comments
For temporary/short-term/good-enough code. Format: `TODO`, colon, link to a resource with context (ideally a bug), hyphen, explanation.
```python
# TODO: crbug.com/192795 - Investigate cpufreq optimizations.
```
Old style `TODO(username):` / `TODO(bug)` is discouraged in new code. Don't refer to an individual or team as context. If the TODO is "do X at a future date", include a specific date ("Fix by November 2009") or event ("Remove this code when all clients can handle XML responses.").
```python
# No
# TODO: Fix this.
# TODO(username): Fix this.
```

### 3.13 Imports Formatting
On separate lines (exception: `typing` and `collections.abc` names).
```python
# Yes
from collections.abc import Mapping, Sequence
import os
import sys
from typing import Any, NewType

# No
import os, sys
```
At top of file, after module comments/docstring, before globals/constants. Grouped most generic → least:
1. `from __future__ import ...`
2. Standard library (`import sys`)
3. Third-party (`import tensorflow as tf`)
4. Code repository sub-packages (`from otherproject.ai import mind`)
5. Deprecated: application-specific imports in the same top-level sub-package (`from myproject.backend.hgwells import time_machine`) — new code should treat as group 4.

Within each group, sort lexicographically ignoring case by full package path (`from path import ...`). Blank line between sections optional.
```python
import collections
import queue
import sys

from absl import app
from absl import flags
import bs4
import cryptography
import tensorflow as tf

from book.genres import scifi
from myproject.backend import huxley
from myproject.backend.hgwells import time_machine
from myproject.backend.state_machine import main_loop
from otherproject.ai import body
from otherproject.ai import mind
from otherproject.ai import soul

# Older style code may have these imports down here instead:
#from myproject.backend.hgwells import time_machine
#from myproject.backend.state_machine import main_loop
```

### 3.14 Statements
Generally one statement per line. Test and result on one line only if the whole fits and there's no `else`. Never for `try/except`.
```python
# Yes
if foo: bar(foo)

# No
if foo: bar(foo)
else:   baz(foo)

try:               bar(foo)
except ValueError: baz(foo)

try:
    bar(foo)
except ValueError: baz(foo)
```

### 3.15 Getters and Setters
Use when they provide meaningful role/behavior for getting/setting (e.g. complex or costly access, invalidating cache). Otherwise make the attribute public (or use a property, §2.13, for simple logic). If a past property-based access was used, don't bind new getter/setter to a property. Name: `get_foo()`, `set_foo()`. If simple variable access was allowed previously, don't make new accessors properties that silently break.

### 3.16 Naming
`module_name`, `package_name`, `ClassName`, `method_name`, `ExceptionName`, `function_name`, `GLOBAL_CONSTANT_NAME`, `global_var_name`, `instance_var_name`, `function_parameter_name`, `local_var_name`, `query_proper_noun_for_thing`, `send_acronym_via_https`.
Names should be descriptive, including functions, classes, variables, attributes, files.

#### 3.16.1 Names to Avoid
- Single-character names, except: counters/iterators (`i`, `j`, `k`, `v`), `e` in `try/except`, `f` as file handle in `with`, private unconstrained `TypeVar`/`ParamSpec` (`_T`, `_U`, `_P`), names matching established notation in a reference paper (§3.16.5).
- Dashes in any package/module name.
- `__double_leading_and_trailing_underscore__` names (reserved by Python).
- Offensive terms.
- Names needlessly including the variable's type (`id_to_name_dict`).
- Unfamiliar abbreviations or deleting letters within a word.

#### 3.16.2 Naming Conventions
- "Internal" = internal to a module, or protected/private in a class.
- Single leading `_` gives some protection for module variables/functions (not included in `from module import *`). Double leading `__` (name mangling) discouraged — hurts readability/testability and isn't really private. Prefer single underscore.
- Put related classes and top-level functions together in a module. No one-class-per-module restriction.
- `CapWords` for class names, `lower_with_under.py` for module names. Older `CapWords.py` modules exist; don't name new modules that way.
- New unit test files follow PEP 8 `lower_with_under` method names, e.g. `test_<method_under_test>_<state>`. For consistency with legacy modules using CapWords, `test<MethodUnderTest>_<state>` acceptable. No single correct way to name tests.

**3.16.2.1 Exemptions:** different conventions may be justified for consistency with an external codebase (e.g. C++ API wrappers).

#### 3.16.3 File Naming
Extension `.py`, no dashes. Allows import and unittest. For an executable accessible without extension, use a symlink or bash wrapper containing `exec "$0.py" "$@"`.

#### 3.16.4 Guidelines derived from Guido's Recommendations
| Type | Public | Internal |
|---|---|---|
| Packages | `lower_with_under` | |
| Modules | `lower_with_under` | `_lower_with_under` |
| Classes | `CapWords` | `_CapWords` |
| Exceptions | `CapWords` | |
| Functions | `lower_with_under()` | `_lower_with_under()` |
| Global/Class Constants | `CAPS_WITH_UNDER` | `_CAPS_WITH_UNDER` |
| Global/Class Variables | `lower_with_under` | `_lower_with_under` |
| Instance Variables | `lower_with_under` | `_lower_with_under` (protected) |
| Method Names | `lower_with_under()` | `_lower_with_under()` (protected) |
| Function/Method Parameters | `lower_with_under` | |
| Local Variables | `lower_with_under` | |

Acronyms inside CapWords stay all caps: `HTTPServerError`.

#### 3.16.5 Mathematical Notation
For math-heavy code, short names that would otherwise violate the guide are preferred when they match established notation in a reference paper or algorithm. Cite the source in a comment/docstring (link preferred). If source inaccessible, document naming conventions clearly. Prefer PEP 8 descriptive names for public APIs (read out of context). Use a narrow `# pylint: disable=invalid-name` to silence warnings; for a few variables, use it as an end-of-line comment on each; for more, at the start of a block.

### 3.17 Main
Even script files should be importable; a mere import shouldn't execute main functionality. Put main logic in `main()`, check `if __name__ == '__main__':`.
```python
# With absl
from absl import app
...
def main(argv: Sequence[str]):
    # process non-flag arguments
    ...

if __name__ == '__main__':
    app.run(main)

# Otherwise
def main():
    ...

if __name__ == '__main__':
    main()
```
All top-level code runs on import (including by pydoc/tests). Don't call functions, create objects, or do other operations at top level that shouldn't run then.

### 3.18 Function Length
Prefer small and focused. No hard limit, but if a function exceeds ~40 lines, think about whether it can be split without harming structure. Long functions are hard to debug and modify; split where reuse or readability benefits.

### 3.19 Type Annotations

#### 3.19.1 General Rules
- Familiarize yourself with PEP 484 / type hints.
- Annotating `self`/`cls` generally not needed; use `Self` if needed for proper type info.
  ```python
  from typing import Self

  class BaseClass:
      @classmethod
      def create(cls) -> Self:
          ...

      def difference(self, other: Self) -> float:
          ...
  ```
- `__init__` return need not be annotated (`None` is the only valid option).
- If another variable/return type should not be expressed, use `Any`.
- Not required to annotate every function. At minimum annotate public APIs. Use judgment balancing safety/clarity vs flexibility. Annotate code prone to type errors, hard to understand, or stable from a types perspective.

#### 3.19.2 Line Breaking
Follow indentation rules. After annotating, many signatures become one-param-per-line. To ensure return type is also on its own line, place a trailing comma after the last param.
```python
def my_method(
    self,
    first_var: int,
    second_var: Foo,
    third_var: Bar | None,
) -> int:
    ...
```
Always prefer breaking between variables, not between names and annotations. If everything fits on one line, go for it.
```python
def my_method(self, first_var: int) -> int:
    ...
```
If the combination of function name, last param, and return type is too long, indent by 4 on a new line. Prefer closing paren aligned with `def`.
```python
# Yes
def my_method(
    self,
    other_arg: MyLongType | None,
) -> tuple[MyLongType1, MyLongType1]:
    ...

# Okay
def my_method(
    self,
    first_var: int,
    second_var: int) -> dict[OtherLongType, MyLongType]:
    ...
```
pylint allows moving the closing paren to a new line aligned with the opening one, but that's less readable.
```python
# No
def my_method(self,
              other_arg: MyLongType | None,
             ) -> dict[OtherLongType, MyLongType]:
    ...
```
Avoid breaking types; if unavoidable, indent by 4:
```python
def my_function(
    long_variable_name:
        long_module_name.LongTypeName,
) -> None:
    ...
```
If a single name and type is too long, consider an alias.

#### 3.19.3 Forward Declarations
For a class name from the same module not yet defined (e.g. class name in its own declaration, or a class defined below), use `from __future__ import annotations` or a string.
```python
# Yes
from __future__ import annotations

class MyClass:
    def __init__(self, stack: Sequence[MyClass], item: OtherClass) -> None:

class OtherClass:
    ...

# Yes
class MyClass:
    def __init__(self, stack: Sequence['MyClass'], item: 'OtherClass') -> None:

class OtherClass:
    ...
```

#### 3.19.4 Default Values
Per PEP 3107/§3.6, spaces around `=` only for args with both annotation and default.
```python
# Yes
def func(a: int = 0) -> int:
    ...
# No
def func(a:int=0) -> int:
    ...
```

#### 3.19.5 NoneType
In the type system, `NoneType` is a first-class type; `None` is an alias. If an arg can be `None`, declare it. Use `|` union syntax (`str | None`) in new Python 3.10+ code; older `Optional`/`Union` acceptable. Use explicit `X | None`, not implicit — earlier PEP 484 versions allowed `a: str = None` to mean `a: str | None = None`; no longer preferred.
```python
# Yes
def modern_or_union(a: str | int | None, b: str | None = None) -> str:
    ...
def union_optional(a: Union[str, int, None], b: Optional[str] = None) -> str:
    ...

# No
def nullable_union(a: Union[None, str]) -> str:
    ...
def implicit_optional(a: str = None) -> str:
    ...
```

#### 3.19.6 Type Aliases
Aliases of complex types: `CapWorded` name, annotated with `TypeAlias` (or `type` statement in 3.12+). `_Private` if module-only.
```python
from typing import TypeAlias

_LossAndGradient: TypeAlias = tuple[tf.Tensor, tf.Tensor]
ComplexTFMap: TypeAlias = Mapping[str, _LossAndGradient]
```

#### 3.19.7 Ignoring Types
Disable type checking on a line with `# type: ignore` (or checker-specific with error code, e.g. `# pytype: disable=attribute-error` / `# pyrefly: ignore[attribute-error]`). Prefer narrow, error-code-specific suppression.

#### 3.19.8 Typing Variables
- **Annotated assignments:** if an internal variable's type is hard or impossible to infer, annotate it: `a: Foo = SomeUndecoratedFunction()`.
- **Type comments:** `a = SomeUndecoratedFunction()  # type: Foo` — legacy; don't add new uses.

#### 3.19.9 Tuples vs Lists
Typed lists contain only a single type. Tuples can be homogeneous or heterogeneous (common for return types).
```python
a: list[int] = [1, 2, 3]
b: tuple[int, ...] = (1, 2, 3)
c: tuple[int, str, float] = (1, "2", 3.5)
```

#### 3.19.10 Type Variables
Use `TypeVar` and `ParamSpec` for generics.
```python
from collections.abc import Callable
from typing import ParamSpec, TypeVar
_P = ParamSpec("_P")
_T = TypeVar("_T")
...
def next(l: list[_T]) -> _T:
    return l.pop()

def print_when_called(f: Callable[_P, _T]) -> Callable[_P, _T]:
    def inner(*args: _P.args, **kwargs: _P.kwargs) -> _T:
        print("Function was called")
        return f(*args, **kwargs)
    return inner
```
A `TypeVar` can be constrained: `AddableType = TypeVar("AddableType", int, float, str)`. Use predefined `AnyStr` for multiple annotations that must all be `bytes` or all `str`.
Names: descriptive unless private, unconstrained, and not externally visible.
```python
# Yes
_T = TypeVar("_T")
_P = ParamSpec("_P")
AddableType = TypeVar("AddableType", int, float, str)
AnyFunction = TypeVar("AnyFunction", bound=Callable)

# No
T = TypeVar("T")
P = ParamSpec("P")
_T = TypeVar("_T", int, float, str)
_F = TypeVar("_F", bound=Callable)
```

#### 3.19.11 String Types
Don't use `typing.Text` in new code. `str` for text, `bytes` for binary. If all string types are always the same, use `AnyStr`.

#### 3.19.12 Imports For Typing
For `typing`/`collections.abc` symbols (incl. types, functions, constants) used for static analysis, always import the symbol itself: `from collections.abc import Mapping, Sequence`, `from typing import Any, Generic, cast, TYPE_CHECKING`. Multiple per line OK. If a name conflicts with an existing one, `import x as y`:
```python
from typing import Any as AnyType
```
Prefer built-in types (`list`, `dict`, `tuple`) over `typing.List` etc. Prefer abstract containers (`collections.abc.Sequence`, `Mapping`) for parameters over concrete types.

#### 3.19.13 Conditional Imports
Use only in exceptional cases where extra imports needed for type checking must be avoided at runtime. Discouraged; prefer refactoring to allow top-level imports.
Type-only imports go in `if TYPE_CHECKING:`. Conditionally imported types must be referenced as strings (forward declarations). Only entities used solely for typing (including aliases) should be defined there; otherwise runtime error since module isn't imported at runtime. Block should be right after all normal imports. No typing imports in the conditional block list.
```python
import typing
if typing.TYPE_CHECKING:
    import sketch
def f(x: "sketch.Sketch"): ...
```

#### 3.19.14 Circular Dependencies
Circular dependencies caused by typing are code smells; refactor. If unavoidable, replace the import with an alias to `Any`, with a meaningful name and the real type name in a comment:
```python
from typing import Any

some_mod = Any  # some_mod.py imports this module.
...

def my_method(self, var: "some_mod.SomeType") -> None:
    ...
```

#### 3.19.15 Generics
Always specify type parameters for generic types; otherwise they default to `Any`.
```python
# Yes
def get_names(employee_ids: Sequence[int]) -> Mapping[int, str]:
    ...

# No
# This is interpreted as get_names(employee_ids: Sequence[Any]) -> Mapping[Any, Any]
def get_names(employee_ids: Sequence) -> Mapping:
    ...
```
If `Any` is truly best, make it explicit — but often a `TypeVar` is better:
```python
# No
def get_names(employee_ids: Sequence[Any]) -> Mapping[Any, str]:
    """Returns a mapping from employee ID to employee name for given IDs."""

# Yes
_T = TypeVar('_T')
def get_names(employee_ids: Sequence[_T]) -> Mapping[_T, str]:
    """Returns a mapping from employee ID to employee name for given IDs."""
```

---

## 4 Parting Words
**BE CONSISTENT.** When editing, look at the surrounding code and match its style where the guide is silent (e.g. `_idx` suffixes). Global style rules exist so people focus on what's being said, not how. But don't use local consistency as an excuse to keep old style when the guide gives clear new direction; codebases converge over time.
