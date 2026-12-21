# K2, from another angle

Written 2026-12-21. K2 is the test that asserts that no code reaches the
results report. In one day it was fixed three times and none of the three
fixes was about the report. That is the finding; this document is the
reformulation, and it changes nothing by itself.

## 1. What K2 asks, and what it measures

| | |
|---|---|
| The question | Does the reader's page contain code? |
| The measurement | Does the knitted Markdown contain a backtick or `name()`? |
| The gap | The Markdown is not the reader's page. It is a **program with text in it**: chunks to run, raw HTML blocks to consume, `{=html}` fences, guidance comments. Code in it is normal; the renderer removes it. |

So the test asks a question about a page and measures a mixture. Every
assertion written that way is, strictly, an assertion about the mixture.

## 2. What that cost in one day

| Event | Cause | Whose defect |
|---|---|---|
| RV18: a new test expected `"Coverage: "`; the CSV says `"Coverage of the vehicles"` | written from memory | the test |
| RV19: K2 failed on `tinytable_watch_rules()`, `querySelector(…)`, `rgb()` | the test read the renderer's script as prose | the test |
| The fence mask needed a guard, and the guard failed on the type of its zero | `%%` returns a double | the test |

Three repairs, one day, zero findings about the report. **When the same test
needs mending three times, the object under test is wrong**, not the
assertions. That is the signal I kept reading as three small bugs.

## 3. A backtick on the page has three owners

| Cause | Where it is fixed | How you recognise it |
|---|---|---|
| A term, label or note contains `code()`, a backtick or `name()` | `terms.csv` / `labels.csv` | the text is under the reader's eyes, verbatim |
| A printer emits Markdown that Pandoc reads as text | `print_table()`, `emit_table()`, `save_figure()` | the leak appears once per exhibit |
| The renderer emits markup that is not fenced as raw HTML | the `{=html}` block of K15 | the leak appears once per document |

One boolean cannot say which of the three happened, and the three fixes are
in different files with different owners. **K2's subject is not "code"; it is
the vocabulary of the implementation leaking into a reader's page** — and a
leak needs a diagnosis, not a verdict.

## 4. The reformulation: three levels, three places

| Level | Question | Where it is checked | Cost |
|---|---|---|---|
| **Vocabulary** | Do any term, label, note or title contain markup (`\``, `name()`, `<`, `_` pairs)? | the suite, on the CSVs, no knit | milliseconds |
| **Structure** | Is every raw HTML block balanced and closed — ` ```{=html}` opened and closed, nothing outside a fence that claims to be inside? | the suite, on the Markdown | one knit, already paid |
| **Page** | Does the reader's HTML contain `<code>`, `<pre>` or a script? | the **render gate** (`docs/verification-branch.md` §16), where Quarto exists | a render, already paid |

The suite must keep running without Quarto, so the third level is a gate of
the verification runbook, not an expectation of the suite. Today K2 mixes all
three and therefore depends on Quarto's behaviour while pretending not to.

## 5. The catalogue instead of the boolean

A boolean cannot grow; a catalogue can. The ways code reaches a page, each
with its own message:

1. a backtick span in the prose, from a CSV value;
2. `name()` or `pkg::fun` in a CSV value;
3. `<code>`/`<pre>` in the rendered HTML;
4. a table printed with `print()` instead of `knit_print()`, so Pandoc reads
   its script (the K15 bug, one line away from coming back);
5. a raw HTML block not closed, so the following prose is HTML;
6. a guidance comment `<!-- … -->` left open;
7. a Markdown image whose path contains an underscore or a bracket;
8. an `alt` attribute containing a double quote, which ends the attribute.

Items 1 and 2 are level 1, 4 to 6 are level 2, 3 and 8 are level 3, and 7 is
a defect of the figure writer. Each one names the file to open. That is what
K2 wanted to be.

## 6. What this would have saved

- RV19 would not exist: the script of `tinytable` lives inside a
  `{=html}` fence, and level 2 knows that a fence is not prose.
- The K15 bug would still be caught, at level 2, with the message "a table
  reached Pandoc as Markdown".
- A term with a backtick would be caught in milliseconds, on the CSV, by a
  test that does not knit at all — and it is the only one of the three that
  a reader ever really sees.

## 7. What is not known

- Whether Quarto's HTML is stable enough to test at level 3 in CI. The
  render gate answers this for the two languages of the example data.
- Whether a level-1 lint would find anything today. It is one loop over two
  CSVs and it has never been run; that is the cheapest experiment in this
  document.
- Whether "no code" is even the right invariant for tables: a table of
  numbers has no code, but a column name in monospace is a deliberate
  choice someone may want. The catalogue makes the choice explicit; the
  boolean hid it.
