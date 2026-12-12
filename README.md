# csvcols
Checks that every CSV row has the same number of columns as its header row.
## What it does
`csvcols.pl` compares each row with the first row, counts quoted fields with a small state machine so commas inside quotes stay in one field, accepts CRLF line endings, ignores one trailing empty final line, exits 0 for a matching file, and exits 1 when it prints one mismatch line per bad row.
## Quick start
```
perl csvcols.pl sample.csv
```
```
row 3: expected 3 got 2
```
The message means local `sample.csv` has three columns in its header but only two on file row 3; no network or external service is involved.
## Tests
```
perl test_csvcols.pl
```
Core Perl modules only.
## Roadmap
Further work is tracked in [ROADMAP.md](ROADMAP.md), including a custom delimiter flag.
