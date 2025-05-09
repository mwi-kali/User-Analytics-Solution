# User Analytics Solution

The notebooks draw a synthetic month of telecom xDR sessions for 10,000 subscribers, sort the subscribers into engagement and experience segments, score each one's satisfaction, rank churn risk against a rule that calls the least satisfied first and explain the scores of three example subscribers. The generator chose why subscribers leave, so the true causes are known and every finding can be checked against those causes.

![Python](https://img.shields.io/badge/python-3.12%20%7C%203.13-blue)

## The question

The project asks what one month of session records says about each subscriber, and whom a retention team should call before a subscriber leaves. How uneven is use, and does poor service follow the handset or the home cell? How many engagement and experience segments does the month support, and does a score built on the segments rank the worst served subscribers as worst? Does calling the least satisfied first reach the subscribers who leave in the next 30 days, and does a model reach more leavers? What stands behind the score of one subscriber, and what happens to the risk tiers when every cell gets more congested? Two causes of leaving in the generator, a price sensitivity and a competitor's promotion, never appear in the sessions, so no ranking here can explain every departure.

## The data

The first notebook draws the month with seed 42 and writes it to `data/raw/`, which git ignores. The month holds 133,509 sessions from 10,000 subscribers over November 2024, with 30 columns per session, along with whether each subscriber left in the 30 days that followed (13.44% did). The same notebook also writes a second month with every cell 0.2 more congested, and the last notebook treats it as a worse month. The analysis started in 2020 as coursework on a month of real xDR records with no public licence. That is why the project now runs on synthetic data, and nothing in it belongs to a real subscriber. [DATA_SOURCES.md](DATA_SOURCES.md) gives how the month is drawn, the meaning of each column, the data audit, the open datasets that were checked and the gaps.

## Results

Three rankings run on the same five cross validation folds of 7,500 training subscribers, and each is refitted on all 7,500 and scored once on a stratified held out quarter of 2,500, of whom 13.44% left. Recall and precision in the top 10% describe a call list made of the riskiest tenth. All figures here come from the Satisfaction and Churn Risk notebook, run with seed 42.

| Ranking | CV average precision (mean ± sd) | Held out ROC AUC | Held out average precision | Recall in the top 10% | Precision in the top 10% |
|---|---|---|---|---|---|
| Satisfaction rule (baseline) | 0.3072 ± 0.0190 | 0.7283 | 0.2665 | 0.2411 | 0.324 |
| Logistic regression (champion) | 0.3841 ± 0.0363 | 0.7568 | 0.3485 | 0.3274 | 0.440 |
| Gradient boosted trees | 0.3902 ± 0.0324 | 0.7443 | 0.3691 | 0.3333 | 0.448 |

The intervals come from the same 500 bootstrap resamples of the held out subscribers for both rankings in each pair, so the noise the two share cancels.

| Comparison | Gap in average precision (95% paired interval) | Share of resamples ahead | Gap in recall in the top 10% (95% paired interval) |
|---|---|---|---|
| Logistic regression minus rule | 0.0820 (0.0574 to 0.1104) | 1.000 | 0.0863 (0.0563 to 0.1234) |
| Trees minus rule | 0.1026 (0.0655 to 0.1392) | 1.000 | 0.0922 (0.0527 to 0.1444) |
| Trees minus logistic regression | 0.0206 (-0.0118 to 0.0510) | 0.888 | 0.0059 (-0.0266 to 0.0437) |

Both models reach more leavers than the rule, with paired intervals well clear of zero. Calling at random gives an average precision of 0.134, the churn rate, so the champion's 0.3485 is about two and a half times random. The two models cannot be told apart at the planned list size. The trees lead on held out average precision with an interval that crosses zero, and in recall in the top 10% the lead shrinks to 0.6 points. Logistic regression is the champion because a rule fixed in advance ships the simplest model whose mean CV average precision is within one standard deviation of the best, and the trees lead by 0.006 against a standard deviation of 0.032. On seeds 1 to 4 the same rule keeps logistic regression every time. The trees have the higher held out average precision on four of the five splits, by 0.013 to 0.035, and the seed 42 split is the least favorable of the five for the champion, whose held out average precision runs from 0.349 to 0.425. Past a list of about a fifth of the month logistic regression ranks better, and at 30% it reaches 62.5% of leavers against 58.6% for the trees.

On data like this month, the champion's probabilities hold up as probabilities. Its risk tiers are cut at the 90th and 70th percentiles of its risk on the training subscribers, 0.312 and 0.157. On the held out quarter the high tier (252 subscribers) lost 43.7% against a mean prediction of 0.447, the medium tier (480) lost 19.8% against 0.218 and the low tier (1,768) lost 7.4% against 0.068.

The segments come from the Engagement and Experience Segments notebook and cover all 10,000 subscribers. Each axis runs k means with three clusters on log scaled, standardized measures, and satisfaction is the mean of the engagement and experience scores.

| Engagement | Subscribers | Median sessions | Median minutes | Median MB |
|---|---|---|---|---|
| Low | 2,255 | 4 | 82.8 | 488.6 |
| Medium | 4,723 | 9 | 344.9 | 2,708.8 |
| High | 3,022 | 22 | 1,192.1 | 10,642.3 |

| Experience | Subscribers | Median round trip (ms) | Median throughput (kbps) | Median retransmitted (%) |
|---|---|---|---|---|
| Poor | 2,794 | 117.78 | 5,858.18 | 1.74 |
| Fair | 3,960 | 72.05 | 7,121.39 | 0.71 |
| Good | 3,246 | 46.51 | 11,480.52 | 0.45 |

| Left in the next 30 days (%) | Poor experience | Fair experience | Good experience |
|---|---|---|---|
| Low engagement | 34.6 | 22.0 | 9.0 |
| Medium engagement | 26.9 | 10.9 | 4.8 |
| High engagement | 14.8 | 6.2 | 2.1 |

Two clusters separate better than three on both axes (silhouette 0.477 against 0.427 for engagement and 0.431 against 0.333 for experience). Three are kept anyway, because those are the groups a team acts on. Both scores form a single hump, so the segments are cut points on a continuum, and a refit on a random half of the subscribers keeps 96.9% of subscribers in the same engagement segment and 96.8% in the same experience segment. The worst fifth of cells holds 67.9% of the poor segment, and only 4.7% of subscribers on entry handsets reach the good segment. The two scores correlate at 0.084, and across the whole month the least satisfied tenth left at 35.2% against 1.6% for the most satisfied tenth.

Two choices made in the 2020 analysis do not hold up. The 2020 experience score measured distance from the worst cluster's center, which ranks 100 of the 2,794 poor subscribers above the median fair subscriber, and those 100 have a median round trip time of 138.6 ms against 117.2 ms for the rest of the poor segment. The line score used here ranks none of the poor segment there. The 2020 cap at the 95th percentile would have sent 500 subscribers who used 30.4% of the traffic to the median of 3,059 MB, although only 3.0% of that group left against 12.3% around the median.

## The notebooks

Read the notebooks in this order. The first one writes the month to `data/raw/`. Every later notebook reads those files and rebuilds each feature, segment and model it needs with seed 42, so once the month exists any later notebook also runs on its own.

| Notebook | Question it answers | Run time |
|---|---|---|
| [Generating the Synthetic Month](notebooks/User_Analytics_Solution_Generating_the_Synthetic_Month.ipynb) | How is the month drawn, does it match its design, and who leaves in the 30 days after it? | about 15 seconds |
| [Exploratory Data Analysis](notebooks/User_Analytics_Solution_Exploratory_Data_Analysis_%28EDA%29.ipynb) | Is the month complete, what is missing and for whom, how uneven is use, does poor service follow the handset or the cell, and which raw measures move with leaving? | under 10 seconds |
| [Engagement and Experience Segments](notebooks/User_Analytics_Solution_Engagement_and_Experience_Segments.ipynb) | How many segments does each axis support, are the segments stable and are the segments natural groups, and does the score rank the worst served as worst? | under 10 seconds |
| [Satisfaction and Churn Risk](notebooks/User_Analytics_Solution_Satisfaction_and_Churn_Risk.ipynb) | Does calling the least satisfied first reach the leavers, does a model reach more leavers, how settled is the champion, and whom does the call list reach and miss? | about two minutes |
| [Scoring the Examples](notebooks/User_Analytics_Solution_Scoring_the_Examples.ipynb) | What stands behind the scores of a heavy streamer on a good network (0.026), a light user on a congested cell (0.499) and a streamer on a congested cell (0.471), and what happens to the risk tiers on a more congested month? | about a minute |

## Quickstart

```bash
make setup       # uv sync --locked into .venv
make notebooks   # write the synthetic month, then rerun the other notebooks in place and keep the outputs
make check       # ruff, then execute every notebook without saving, the generator first
```

On a fresh copy `data/raw/` is empty, so run `make notebooks` or the generator notebook before opening any other notebook. `uv run jupyter lab` opens the notebooks when jupyterlab is installed in `.venv`. The project does not list jupyterlab as a dependency, so on a fresh setup `uv run --with jupyterlab jupyter lab` adds it for that session only. `make help` lists every target.

## Project structure

```text
User-Analytics-Solution/
├── data/
│   └── raw/                    written by the generator notebook, ignored by git
│       ├── xdr_sessions.csv.gz         the training month, 133,509 sessions
│       ├── outcomes.csv                who left, 10,000 subscribers
│       ├── congested_month.csv.gz      the same month with every cell 0.2 more congested
│       └── congested_outcomes.csv      who left after the congested month
├── notebooks/
│   ├── User_Analytics_Solution_Generating_the_Synthetic_Month.ipynb
│   ├── User_Analytics_Solution_Exploratory_Data_Analysis_(EDA).ipynb
│   ├── User_Analytics_Solution_Engagement_and_Experience_Segments.ipynb
│   ├── User_Analytics_Solution_Satisfaction_and_Churn_Risk.ipynb
│   └── User_Analytics_Solution_Scoring_the_Examples.ipynb
├── .gitattributes
├── .gitignore
├── .pre-commit-config.yaml
├── DATA_SOURCES.md
├── Makefile
├── README.md
├── pyproject.toml
└── uv.lock
```

## Tech stack

| Part | Choice |
|---|---|
| Language | Python 3.12 and 3.13 |
| Environment | uv with `uv.lock`, `package = false` |
| Data | pandas, NumPy |
| Segments, models and metrics | scikit-learn (k means, logistic regression, histogram gradient boosting), threadpoolctl |
| Plots | seaborn on matplotlib |
| Notebook execution | Jupyter through nbclient and ipykernel |
| Lint and format | ruff, pre-commit |

## Limitations and next steps

Everything rests on one synthetic month whose causes of leaving were chosen in code, one split of 2,500 held out subscribers and three hand written example summaries. The segments and the models find what the generator put there and say nothing about how strong those signals are on a real network. None of the models was tuned, so the comparison covers two particular configurations.

The call list misses most leavers. Of the 336 held out leavers the riskiest tenth reached 110 and missed 226, and the missed ones look much like the stayers, with a median of 9 sessions against 10 and a satisfaction percentile of 37.2 against 54.2. The generator's price sensitivity and competitor promotions explain part of that, and on a real network those causes would show in tariff history, complaints and competitor activity, data this project does not have.

The list over represents cheaper phones. Entry handsets are 30.6% of the held out subscribers, 45.8% of the leavers and 62.3% of the high tier, so a campaign drawn from it should be checked by handset before any offer goes out.

Logistic regression gives video share one weight for every subscriber, while the generator makes heavy video use risky only on a poor network. Video share adds 1.12 to the log odds of the streamer on a congested cell, more than its round trip time, and 0.86 to the heavy streamer on a good network. That may explain the trees' small edge at the top of the list, though nobody has tested it.

The tier cut points are fixed on the training month. On the congested month the high tier grows from 10.0% to 28.9% of subscribers and its churn rate falls from 43.7% to 29.7%, and the model predicts a mean of 24.1% while 13.44% leave, the same subscribers as in the training month. The generator standardizes congestion before it draws who leaves, so a uniform shift changes nobody's odds, and whether a worse month on a real network should lose more subscribers is still open. When the drift check calls for action, the fix is to retrain on the new month and cut the tiers again.

The outcome is binary and one month ahead. A model ranks risk without showing whether a call would keep anyone, and only an experiment can show that.

The first next step is to map a real operator's xDR export to the 30 session columns, rerun every notebook and see whether the models still beat the rule. Adding an interaction between video share and experience to logistic regression would test whether it closes the gap with the trees. Views of experience by cell and by hour would tell a network team where and when service falls short, and time to leaving would serve a retention team better than a single month's outcome.
