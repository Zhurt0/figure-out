# Figure Out

How the best charts in economics are made: https://zhurt0.github.io/figure-out/ (English and Chinese)

The American Economic Association's 60 most-viewed Featured Charts of 2021 to 2026, each redrawn in Stata with made-up data.

- `do/<id>.do`: one program per chart. It runs on its own in Stata 15 or later, without packages or internet.
- `aea-featured-graph.zip`: all programs as a skill for AI agents (`SKILL.md`, `figures.json`, `do/`).
- `steps/`: the seven steps from Stata's default to a finished figure.
- `python3 build.py` writes the two pages, `SKILL.md`, `figures.json` and the zip from `content/`, `do/` and `png/`.

The programs are our own work, written after looking at the published figures; they are not the authors' code. The data are made up and show no finding. The original charts belong to the AEA and the authors and are linked, not copied. If your figure follows one of them, cite its paper: every program and every entry in `figures.json` has the full reference. This site is not affiliated with the AEA.

## Licence

Our programs, redrawn pictures and text are released under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (`LICENSE`). Credit: Rentian Zhu, Figure Out, https://zhurt0.github.io/figure-out/. The licence does not cover the original charts and papers, which belong to the AEA and the authors, or the typeface in `vendor/heuristica/`, which has its own licence (OFL).
