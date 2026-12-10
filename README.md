# cubecobra-tinkering

CubeCobra's public JSON export -> Parquet, in R.

| | |
|---|---|
| script | `scripts/convert_to_parquet.R` |
| workflow | `cubecobra-sync.yml` (manual, and on PRs that touch the script, the tests or the dependencies) |

The script was ported from Python and the Python version is gone. Before it was deleted both ran on the
same export in parallel on GitHub and a checker confirmed they wrote the same data (7 of 7 files: same
rows, columns and values; on the July and on the November 2026 export). The last Python version, the
checker and the parallel workflow are in git history: `git show 3793e71:scripts/convert_to_parquet.py`.

Run it locally (`raw/` and `processed/` are git-ignored):
```sh
scripts/download_raw.sh                      # ~780 MB into raw/
Rscript scripts/convert_to_parquet.R         # -> processed/*.parquet
Rscript -e 'testthat::test_dir("tests/testthat")'
```
R dependencies are declared in `DESCRIPTION` (`pak::local_install_dev_deps()` installs them).

### overlap between (my) cubes
- Just this? Card name in a cube but not in "uniques"
- Weekly reports: Mon 4p, Wed 4p, Sat 8a - MT Edmonton Canada

### check dupes
- Same weekly sched as above
- all: in both mb/main, or >1 copy mb
- uniques addt rule: across all >1 copy
