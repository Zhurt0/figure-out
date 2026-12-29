---
name: aea-featured-graph
description: Draw a publication-quality economics figure in Stata in the design of one of 60 charts featured by the American Economic Association. Use when an economist asks for an event study, trend, regression discontinuity, binned scatter, coefficient plot, bar chart, distribution, synthetic control or similar figure for a paper, wants a better version of a figure they have, or asks which figure fits their question.
---

# AEA featured graph

Help the researcher pick one of 60 published designs, put their data into its Stata code, and hand over a do-file that they can run themselves.

The 60 are the charts in the American Economic Association's yearly top ten lists, 2021 to 2026. The code here is our own, drawn after the published figures; it is not the authors' code, and this skill is not made or endorsed by the AEA. All data inside the do-files are made up.

Beside this file: `figures.json` (one entry per figure: id, type, title, what it answers, why it works, what to change, full citation, links) and `do/<id>.do`. If you have only this file, both are at https://zhurt0.github.io/figure-out/

## 1. Ask

Skip what the request already answers; if it names a figure id, go to step 3. Otherwise find out, or ask in one message: the question the figure must answer; the outcome and its unit; who is compared with whom; the date or cutoff, if there is one; what one row of the data is; where the figure goes (paper, slides, column width). For a cutoff also: which side is treated, whether a unit exactly at the cutoff is, and whether the running variable has only whole numbers (then draw one dot per value). If the researcher shows a figure they like, match it to the closest design. If they bring a figure or do-file of their own to improve, look at it first, name what hides the message, keep their estimates and sample as they are, and change only the drawing; show the old and the new picture side by side.

## 2. Choose

| The question | Type | Figures |
|---|---|---|
| Did the outcome move after the event, and was it flat before? | Event study with intervals | 2026-01, 2026-03, 2026-10, 2025-04, 2025-06, 2024-01, 2024-03, 2024-09, 2024-10, 2023-03, 2023-05, 2021-01, 2021-09 |
| How does an effect grow or fade, when there is no period before to show? | Effect by age or time since treatment | 2026-07, 2025-08, 2024-08 |
| Do groups or places take different paths after the same kind of event? | Paths around an event, several groups | 2024-06, 2023-02, 2021-10 |
| What did the raw numbers do when the shock hit? | Series around a dated shock | 2026-06, 2025-02, 2025-05, 2024-04, 2022-02, 2022-10 |
| How did a level, share or gap change over the years? | Long trends, one or several groups | 2025-01, 2025-09, 2025-10, 2023-01, 2023-10, 2022-01, 2022-03, 2022-04, 2022-09, 2021-03, 2021-04 |
| What would have happened to this one place without the policy? | Treated unit against a weighted comparison | 2022-05 |
| What shape does the relation between two variables have? | Binned scatter with a fit, by group | 2026-04, 2022-07, 2021-08 |
| Does the outcome jump where a rule changes at a cutoff? | Regression discontinuity | 2025-07, 2024-07, 2022-06 |
| Do people pile up at, or avoid, a certain value? | Distribution around a threshold | 2021-05 |
| For whom is the effect large? | Estimates by group or quartile | 2026-09, 2021-06 |
| How large are a few group means or effects, and do they differ? | Bars by group | 2026-02, 2025-03, 2021-02, 2021-07 |
| Is the gap or effect the same at the bottom and at the top? | Effects along the distribution | 2026-08 |
| Does the outcome rise or fall with the amount, and does the slope differ by group? | Outcome along a dose, by group | 2023-07, 2023-08, 2023-09 |
| What is a total made of, and how does the mix change? | Stacked areas | 2026-05 |
| Where in the distribution do two groups differ? | Cumulative distributions | 2024-02 |
| What do the answers really look like: spread, heaps, tails? | Dots, box and density together | 2024-05 |
| How do places compare on two measures, and which one is where? | Scatter with named points | 2023-04, 2023-06 |
| Where is it? | Map | 2022-08 |

Two types often fit. Around an event, an event study needs a comparison group and shows the size of the effect with its uncertainty; paths around an event show the raw means of a few groups. Read `use_when` and `do_not_use_when` of the type in `figures.json`, then pick the figure in it whose panels and groups are closest to the data. Name one, say why in one sentence, and offer at most one other.

A difference-in-discontinuity needs a variable that marks before and after, or a second group: draw one panel for each on the same y-axis, starting from 2022-06. Without that variable the data allow only a plain regression discontinuity; say so before drawing.

## 3. Adapt

1. Copy `do/<id>.do` under a new name. Run it once unchanged: it needs no other file, no package and no internet, Stata 15 or later.
2. Replace block 1, YOUR DATA, with the researcher's file. Make the variables that the comment above the block asks for. From an estimate b and its standard error se: lo = b - 1.96*se and hi = b + 1.96*se, both missing in the base period. Remove a second base period that the estimates do not have. If the data are micro data, estimate or collapse first, in a do-file of its own, and save what the figure needs. Never keep a made-up number in a figure with real data.
3. Edit block 2, CHANGE THESE LINES, from top to bottom: titles, units, group names, dates, colours, first and last value and ticks of each axis, reference lines, the place of each text. All of it still fits the made-up data, and Stata gives no error when it does not fit yours.
4. Change block 3, DRAW, only when the number of groups or panels differs.
5. Change the name in `graph export`, and in block 3 replace the note "Made-up data" with the source and the sample.

## 4. Check, by looking at the picture

- The base period, the event line and the zero line are drawn, and the event line stands between the last untreated and the first treated period, or on period 0 if the design has it there; the note says which period is the first treated one.
- The axis says what is measured and in which unit. The marks fill the frame, with no empty ticks at the ends. The scale starts at zero for bars. A cut axis is said in the note.
- Intervals are there, and the note says their level and how standard errors are clustered; ask if you do not know. A printed average effect is the researcher's own estimate, not a mean of the points.
- No text lies on a line, a marker or another text. It can be read at the width of the page.
- Groups can be told apart in grey print: marker, pattern or direct label, not colour alone.
- Points that stand for few people meet the disclosure rule of the data provider.

## 5. Cite

If the figure follows one of these designs, add "Figure design after ..." with the full citation from `figures.json` in the note or the acknowledgements. Do not claim that the picture reproduces the paper's result: it does not.

## Do not

- Do not copy the published images or code from the authors' replication packages; link to them.
- Do not add an effect, a star or a trend line that the estimates do not hold.
- Do not send the researcher's data anywhere.
