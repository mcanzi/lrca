# Linguistic research with coding agents

Slides and a scrolling page for a two hour workshop by Dr Massimiliano Canzi on the [linguistics-agents](https://github.com/mcanzi/linguistics-agents) skill for Claude Code, Codex and Posit Assistant. The workshop opens with how language models and coding agents work. A study of German speech introduces reproducibility and analytic choices. We then follow a pupillometry experiment on listening in quiet and in noise, from an empty folder to a generalised additive mixed model. The workshop shows how the agent checks the data without seeing single trials, how the researcher makes and records each decision, and how the study is reproduced and prepared for review.

The workshop has three numbered parts, which refer to each other by number.

1. [Introduction](https://mcanzi.de/lrca/01_introduction.html), slides on coding agents, reproducibility, the skill and data privacy
2. [Working with the skill](https://mcanzi.de/lrca/02_working_with_the_skill.html), a scrolling page with three simulated sessions
3. [Workshop materials](https://mcanzi.de/lrca/03_workshop_materials.html), a reference deck

Part 1 follows a coding agent as it calculates mean vowel duration in R. A comparison of 46 analyses of the same recordings illustrates how the acoustic measure and measurement window affect the results.

Part 2 opens with the same title slide as the decks and goes straight into the conversation. Its 25 steps follow three simulated sessions with an invented harness, Woof, and an invented model, Sausage Dog: setting up the project and planning the cleaning, modelling the time course, and checking and sharing the study. The transcript looks like a coding agent in a terminal, scrolls with the commentary and plays like a live session: the researcher's messages type themselves, the agent thinks for a moment, and its answers, code, tables and the fitted curves are written out. Each session opens with the welcome block of Woof. The first right arrow wakes its mascot, the dachshund on the QR code, and the second makes it leap with the scroll into the first welcome block; in the next sessions it floats down from above or jumps up into place while the transcript shows the end of the last session. The transcript zooms in on the passage of each step. The right arrow key completes a message that is still being written and moves on with the next press. The pause button or `W` shows everything at once. You can scroll the transcript independently to read the surrounding messages. On phones the conversation appears above the commentary.

In the simulated sessions the agent runs R on summaries only: the researcher allows counts, ranges and model estimates, never single samples. The researcher has the presenter's name. The opening prompt illustrates the `/linguistics-agents` command.

## Teaching plan

| Minutes | Topic |
|---|---|
| 0 to 20 | Follow the agent running R and count how many tokens each call uses. Discuss SWE-bench scores, time horizons, developer productivity and invented packages. |
| 20 to 30 | Compare the estimates of the teams and discuss reproducibility and Git. Each click types a command in the terminal, and the pause button or `W` stops its cursor. |
| 30 to 45 | Introduce the two skills, project setup and decision records. |
| 45 to 55 | Review what the provider can see, what the hook blocks and how to work with restricted data. |
| 55 to 75 | Open part 2. Steps 1 to 12. Open the new project folder at step 4. Discuss the blocked command, the summary-only rule and the cleaning options. |
| 75 to 95 | Steps 13 to 20. Explain the change of plan to a GAMM, autocorrelation, the false-positive check and the fitted curves. |
| 95 to 110 | Steps 21 to 25. Compare the saved tables, review the archive and the statement on AI use. |
| 110 to 120 | Questions |

Scroll or use the left and right arrow keys to move through the commentary. The number at the bottom left shows the step. At step 4, click a folder to see its files. After the last step, the page ends with a references slide and a slide with the QR code of part 3, laid out like the decks. On that slide the right arrow writes "Thank you!" above the label beside the QR code and sends dachshunds leaping across the screen; each further press sends more, and with reduced motion the note only appears. Press F for full screen, which hides the browser's toolbar and address bar, as in the decks.

The closing QR code opens part 3. It starts with Posit Assistant and GWDG's free models, for participants without a subscription, and continues with Claude Code and Codex, memory settings, a request for a restricted study, commands, example studies, project files and troubleshooting. Use the Contents link at the bottom of each slide to return to the list of topics.

## Structure

- The number at the start of a file name gives the part on the title slide. `source/01_introduction.qmd` and `source/03_workshop_materials.qmd` are [Quarto](https://quarto.org) revealjs presentations. They share the setup in `source/_deck.qmd`. The references common to the slides and the page are in `source/_variables.yml`.
- `source/02_working_with_the_skill.qmd` is the page. The local copy of [Closeread](https://github.com/qmd-lab/closeread) 1.0.1 in `source/_extensions/` sends a `closeread-step` event when the active step changes. `source/chat.lua` marks the speakers and messages. `source/chat.js` positions the transcript, plays the messages with the functions of the theme, moves the camera over the transcript and handles navigation.
- `source/data/` holds the data that the plots and tables read.
- `source/slides_setup.R` has the part label, the addresses and QR codes of the parts and the layers shared by the two timelines. The functions for animated graphs, diagrams and the terminal come from the theme in `source/theme.R`. `source/workshop.scss` styles the token graph and the measurement window.
- All three parts use the shared theme from [mcanzi/theme](https://github.com/mcanzi/theme). The lightbulb or `T` switches between dark and light mode. `source/experiment.scss` sets the layout of the page and styles the transcript. The page uses the six text sizes of the decks as multiples of its own body size, `--page-text`.
- `docs/` holds both rendered decks and the scrolling page; its `index.html` sends mcanzi.de/lrca/ to the workshop on the [teaching page](https://mcanzi.de/teaching/).

## Requirements

[Quarto](https://quarto.org) (bundled with RStudio) and the R packages `tidyverse`, `knitr`, `htmltools`, `qrcode`, `ragg`, `svglite` and `systemfonts`.

## Running

Run `quarto render` in `source` to render both decks and the page into `docs`. From the repository root, serve them with `python3 -m http.server --directory docs`.

## Data

- `metr_time_horizons.csv` has the 50% time horizons with their confidence intervals and release dates, taken from METR's published [benchmark results](https://metr.org/assets/benchmark_results_1_1.yaml), retrieved on 16 December 2026 (METR-Horizon-v1.0 for GPT-2, davinci-002 and gpt-3.5-turbo-instruct, v1.1 for the other models).
- `swe_bench_full.csv` has the 24 scores on the full SWE-bench set of 2,294 issues, with dates and whether the SWE-bench team checked them. They are the "Test" results in the [leaderboard data](https://github.com/SWE-bench/swe-bench.github.io/blob/HEAD/data/leaderboards.json), licensed under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/), retrieved on 19 December 2026.
- `team_estimates.csv` has the 192 standardised estimates of the 33 teams in the meta-analysis by Coretta et al. (2022), with the acoustic measure and whether the team reported a reliable effect. It is a selection of columns from `msa_models.rds` in [many_analyses](https://github.com/many-speech-analyses/many_analyses), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with estimates rounded to four decimals.
- `gamm_curves.csv`, `gamm_difference.csv` and `gamm_tests.csv` are the output of the workshop study, modelled in R from `pupil_noise` in [simling](https://github.com/mcanzi/simling) 0.2.0, simulated pupil data. No real participants are involved.

## Licence

Workshop materials © Massimiliano Canzi, licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (see `LICENSE.md`). Code is licensed under the MIT License (see `LICENSE-CODE.md`). The fonts used in the slide theme (Charis, with fewer characters and renamed Theme Serif, Fira Sans, Fira Mono, Reenie Beanie) are licensed under the SIL Open Font License 1.1 (see `source/fonts/OFL-*.txt`). The contour lines behind the slides are drawn from the Terrain Tiles on AWS: SRTM data courtesy of the U.S. Geological Survey, and produced using Copernicus data and information funded by the European Union - EU-DEM layers. Closeread has its own licence in `source/_extensions/qmd-lab/closeread/LICENSE`. The data sets in `source/data` taken from others keep the licences and sources given under Data.
