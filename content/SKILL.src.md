---
name: aea-featured-graph
description: Draw a publication-quality economics figure in Stata in the design of one of 60 charts featured by the American Economic Association. Use when an economist asks for an event study, trend, regression discontinuity, binned scatter, coefficient plot, bar chart, distribution, synthetic control or similar figure for a paper, wants a better version of a figure they have, or asks which figure fits their question.
---

# AEA featured graph

Help the researcher pick one of 60 published designs, put their data into its Stata code, and hand over a do-file that they can run themselves.

The 60 are the charts in the American Economic Association's yearly top ten lists, {years}. The code here is our own, drawn after the published figures; it is not the authors' code, and this skill is not made or endorsed by the AEA. All data inside the do-files are made up.

Beside this file: `figures.json` (one entry per figure: id, type, title, what it answers, why it works, what to change, full citation, links) and `do/<id>.do`. If you have only this file, both are at {site}

## 1. Ask

Skip what the request already answers; if it names a figure id, go to step 3. Otherwise find out, or ask in one message: the question the figure must answer; the outcome and its unit; who is compared with whom; the date or cutoff, if there is one; what one row of the data is; where the figure goes (paper, slides, column width). For a cutoff also: which side is treated, whether a unit exactly at the cutoff is, and whether the running variable has only whole numbers (then draw one dot per value). If the researcher shows a figure they like, match it to the closest design. If they bring a figure or do-file of their own to improve, look at it first, name what hides the message, keep their estimates and sample as they are, and change only the drawing; show the old and the new picture side by side.

## 2. Choose

{table}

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
