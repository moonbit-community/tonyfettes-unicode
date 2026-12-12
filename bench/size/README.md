# Linked code size

Run from the repository root with MoonBit, Git, cp, tar and gzip on PATH.

```sh
moon run --target native bench/size
moon run --target native bench/size -- --base HEAD^
moon run --target native bench/size -- --group normalization --base HEAD
```

The native runner measures release builds for wasm-gc, wasm and js. It prints
Markdown and saves the latest run in `_build/size/report.{md,json}`, or
`_build/size/compare.{md,json}` with `--base`. A filtered run replaces the
corresponding report. Choose one group with `--group`:

| Group | What each separate module exports |
| --- | --- |
| ucd | Punctuation by predicate or general category, Latin script membership, alphabetic membership, uppercase or lowercase |
| normalization | NFC, NFD, NFKC or NFKD |
| casefold | Default, canonical or NFKC case folding |
| segmentation | First grapheme, word, sentence or line segment, copied to a string |
| bidi | Bidi detection or paragraph processing followed by visual reordering |
| punycode | Encode or decode, returning the input on error |
| idna | To ASCII or Unicode, returning the input on error |

## Reading the numbers

Each probe exports one function taking a runtime argument. The runner builds
the probes together but links each separately. Raw counts the entire linked
`.wasm` or `.js` file, including reachable tables and runtime support. gzip
counts the bytes emitted by `gzip -9 -n -c` without a filename or timestamp.
There is no additional minification or stripping.

Each run includes three small functions without Unicode imports. They compare
a character with `'!'`, check whether a string is empty, or return a string
unchanged. Subtracting the raw size of the matching signature gives an
estimate of the cost above that baseline. Package names and compiler metadata
can affect the last few bytes. Avoid summing probes, since applications may
share code and tables across APIs.

The head includes local edits and new source files. With `--base REV`, the
runner exports the Git revision into a separate temporary directory and
builds both sides with the same probe definitions and toolchain. Positive
deltas mean growth from base to head. For revisions using this repository's
module layout, a missing module or function in the committed public interface
is reported as N/A. Incompatible signatures and build failures stop the run.

The JSON records the Git revisions, working tree status, toolchain, gzip
version and probe version under `about`. For example,
`cases["wasm-gc"]["normalization/nfc"].head` contains `raw`, `gzip` and
`above_baseline` in bytes. The sibling `base` is null for unavailable or
unrequested measurements. Compare absolute values across runs with matching
toolchains, compression tools and probe versions. Bump `probe_version` when
changing how existing probes are built or measured.

## Dashboard

The Code size tab on the benchmark site shows the selected API's absolute
size over time. The first point is the parent of the first measured commit.
Each subsequent point is a measured commit on main. Hover over a point or
focus it with the keyboard for the commit, date, compiler and exact bytes.
A gap can indicate a missing API or a change to the tools or probes.

Compare builds defaults to the latest measured commit and the first parent
rebuilt in the same run. Pick another build to inspect its changes, or
compare two recorded heads. The page flags comparisons across different
environments. Changes only hides equal sizes and sorts by absolute byte
difference. Choose a row to plot that API. The table below the chart and
comparison lists each measured commit against its own parent.

The benchmark workflow runs the size comparison alongside the timing
comparison, then publishes both reports in the Actions summary. On the
`bench-data` branch, `size/runs/<commit>.json` holds the original report.
`size/history.json` holds one entry per measured commit, including commit
metadata from the timing run and `[parent, head]` byte pairs for each backend,
API and metric. A missing parent measurement stays null. Rerunning the same
commit replaces its entry. Republishing the site without comparing preserves
both histories. Earlier timing runs have no size data.

For a local preview after the first publication, run from the repository root:

```sh
git fetch origin bench-data
mkdir -p _build/size/site
cp -R bench/xlang/site/. _build/size/site/
git archive origin/bench-data size history.json runs | tar -xf - -C _build/size/site
python3 -m http.server -d _build/size/site
```
