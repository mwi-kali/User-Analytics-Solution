# Data sources

## Synthetic xDR month

| | |
|---|---|
| Files | `data/raw/xdr_sessions.csv.gz` (133,509 rows, 30 columns, 13.87 MB) and `data/raw/outcomes.csv` (10,000 rows, 2 columns, 0.12 MB), not committed |
| Congested copy | `data/raw/congested_month.csv.gz` (133,509 rows, 30 columns, 13.78 MB) and `data/raw/congested_outcomes.csv` (10,000 rows, 2 columns, 0.12 MB), the same subscribers with every cell 0.2 more congested, not committed |
| Source | drawn by [the generator notebook](notebooks/User_Analytics_Solution_Generating_the_Synthetic_Month.ipynb) |
| Seed | 42, one NumPy random generator seeded once |
| Window | 10,000 subscribers in 150 cells over 30 days from November 1, 2024 |
| Real subscribers | none |
| Terms | The project's own code draws every row, so no outside terms apply |

Every subscriber, handset, cell, session and outcome comes from distributions chosen in code, and none of those distributions is fitted to an operator's data. The files stay out of git because the generator notebook rewrites the same files in about 15 seconds. Each file goes through a temporary folder, and the compressed files get a fixed gzip timestamp of 0, so a rerun writes the same bytes.

## Why the data is synthetic

The 2020 version of this project used a month of aggregated xDR records that a training program handed out. The file has no public licence, and the saved outputs of the 2020 notebooks showed subscriber identifiers (MSISDN, IMSI and IMEI). Those notebooks are no longer part of the project, and nothing published here reads or shows that data.

On March 1, 2025 public sources were searched for an openly licensed dataset with sessions or usage per subscriber that could replace it.

| Candidate | What it has | License | Why it was not used |
|---|---|---|---|
| [Telecom Italia Big Data Challenge, Milan](https://www.nature.com/articles/sdata201555) | SMS, call and internet activity per grid square of 235 m per 10 minutes | ODbL | Aggregated by place, with no subscriber, session, app or network measurement |
| [Speedtest by Ookla open data](https://registry.opendata.aws/speedtest-global-performance/) | Speed test throughput and latency per map tile per quarter | `CC BY-NC-SA 4.0` | Aggregated by place, and limited to non commercial use with share alike terms |
| [UCC 5G dataset](https://github.com/uccmisl/5Gdataset) | Throughput, signal and cell measurements from drive tests with one phone | `GPL-3.0` | Drive tests, with no subscribers |
| [An Open Dataset of Operational Mobile Networks (Politecnico di Torino)](https://smartdata.polito.it/publications/an-open-dataset-of-operational-mobile-networks) | Measurements from fixed test nodes | Not stated on the publication page | Test nodes with no subscribers, and no licence that could be confirmed |
| [UCI Iranian Churn (dataset 563)](https://archive.ics.uci.edu/dataset/563/iranian+churn+dataset) | Usage totals, call failures, complaints and churn for 3,150 customers | CC BY 4.0 (as recorded on March 1, 2025) | Totals per customer only, with no sessions, apps, handsets, throughput or round trip time |

Copies of the coursework file have been uploaded again on public dataset sites. An upload by someone else does not give the file a licence, so those copies were not used either. This analysis needs sessions per subscriber with traffic by app and the network's round trip time, throughput and retransmissions. None of the open sets holds that, so the project draws its own month.

## How the month is drawn

Every setting below is an assumption chosen to make the month look plausible, and none is calibrated to an operator's data. The generator draws subscribers first, then sessions, then outcomes, all from the one seeded random generator, so the same settings always produce the same month.

Each subscriber gets a handset maker from fixed shares (Samsung 24%, Apple 22%, Huawei 15%, Tecno 13%, Infinix 9%, Xiaomi 9%, Nokia 4% and other makers 4%) and a tier of flagship, mid range or entry from that maker's own mix. Apple has no entry handsets, and Tecno, Infinix, Nokia and the other makers have no flagships. 0.6% of subscribers have a handset the records never name. Each of the 150 cells gets a congestion level from Beta(2, 5), capped at 0.95, and 15% of cells run a competitor's promotion. A subscriber's home cell is drawn at random, independent of the handset. Every subscriber also gets an engagement level from a lognormal with mean 1 and sigma 0.8, a price sensitivity from a standard normal and a taste for the seven apps from a Dirichlet draw that favors YouTube and social media and gives email the least.

A subscriber has one session plus a Poisson number more, with a mean of 12 times the engagement level. Session length is lognormal with a median of 25 minutes, stretched by engagement to the power 0.3 and kept between 10 seconds and one day. Start times fall on a random day and an hour weighted toward the evening, so the hours starting at 7 and 8 in the evening carry nine times the weight of each hour between midnight and 5 in the morning.

Download throughput starts at 14,000 kbps, is scaled by the handset tier (1 for a flagship, 0.7 for mid range and 0.45 for entry) and by one minus 0.8 times congestion, and gets lognormal noise. Round trip time is 28 ms plus 220 times congestion to the power 1.6, plus 8 ms for a mid range handset or 20 ms for an entry one, again with noise. The bytes downloaded are throughput times duration times an active share drawn from Beta(1.3, 9), capped at 5 GB per session, then split across the apps around the subscriber's taste. Uploads are a fixed ratio of each app's download with noise, highest for email and lowest for Netflix. The retransmitted share of the traffic rises with the square of congestion and does not depend on the handset.

Round trip time is blank for 12% of sessions at random. The retransmission figure is blank for 25% of sessions plus another 30 points for sessions under two minutes, the way probes miss measurements on short sessions. Throughput and traffic are never blank.

Whether a subscriber leaves in the 30 days after the month comes from a logistic formula with an intercept of minus 2.7. It adds standardized terms for a poor network (cell congestion plus a risk for cheaper handsets), for low use, for heavy video use on a poor network, for price sensitivity and for a promotion in the home cell.

## Columns

Every session row has these 30 columns in this order. The outcome files have `subscriber_id` and `churned_next_30_days`. The blank shares come from the first table of the exploratory notebook.

| Column | Meaning | Blank | Use in the notebooks |
|---|---|---|---|
| `session_id` | `S0000001` and up, in order of start time | 0 | the duplicate check only |
| `subscriber_id` | `SUB000001` and up | 0 | joins the sessions to the outcomes |
| `start`, `end` | when the session started and ended | 0 | the timing checks in the exploratory notebook |
| `duration_ms` | the session's length in milliseconds | 0 | summed into `duration_min` |
| `handset_manufacturer`, `handset_type` | for example `Samsung` and `Samsung mid-range` | 0.6% | the last word of `handset_type` gives the handset tier, and a blank gives the tier unknown |
| `cell_id` | the subscriber's home cell, `CELL000` to `CELL149` | 0 | the cell analyses only, never a model feature |
| `avg_rtt_dl_ms`, `avg_rtt_ul_ms` | mean round trip time in milliseconds, downlink and uplink | 11.9% | the downlink mean over the month becomes `avg_rtt_ms`, and the uplink is unused |
| `avg_tp_dl_kbps`, `avg_tp_ul_kbps` | mean throughput in kilobits per second, downlink and uplink | 0 | the downlink mean over the month becomes `avg_throughput_kbps`, and the uplink is unused |
| `tcp_retrans_dl_bytes`, `tcp_retrans_ul_bytes` | bytes the network had to send again, downlink and uplink | 25.2% | downlink retransmitted bytes over downloaded bytes, in sessions that measured it, become `tcp_retrans_pct`, and the uplink is unused |
| `<app>_dl_bytes`, `<app>_ul_bytes` | bytes downloaded and uploaded for each of the seven apps (`social_media`, `google`, `email`, `youtube`, `netflix`, `gaming`, `other`) | 0 | summed up and down into megabytes per app, and YouTube and Netflix over all apps give `video_share` |
| `total_dl_bytes`, `total_ul_bytes` | the sums of the app columns | 0 | summed into `total_mb` |
| `churned_next_30_days` | 1 if the subscriber left in the 30 days after the month, otherwise 0 | 0 | the target of the churn rankings, never seen by the segments |

The sessions become one row per subscriber. The segments use six of those columns, `sessions`, `duration_min` and `total_mb` for engagement and `avg_rtt_ms`, `avg_throughput_kbps` and `tcp_retrans_pct` for experience. The churn models use those six plus `video_share` and `tier_code`, which codes entry as 0, mid range and unknown as 1 and flagship as 2. A subscriber with no round trip time or retransmission figure in any session gets the median of the handset tier, which reaches 23 subscribers for round trip time and 85 for retransmission.

## The outcome and its hidden causes

The outcome is drawn after the month and only from subscriber traits, so no session column records it, and the churn models see only the features built from the sessions. The generator notebook compares the subscribers who left with those who stayed on every hidden trait.

| Mean trait | Left | Stayed |
|---|---|---|
| Home cell congestion | 0.396 | 0.279 |
| Share on an entry handset | 0.479 | 0.289 |
| Engagement level | 0.706 | 1.077 |
| Video preference | 0.443 | 0.396 |
| Price sensitivity | 0.514 | -0.080 |
| Share in a promotion cell | 0.202 | 0.128 |

Price sensitivity separates the two groups most, and neither price sensitivity nor the promotions appear in the session file. Part of every departure is therefore out of reach for any model built on the sessions.

The formula standardizes congestion plus handset risk across subscribers before it uses it. Adding 0.2 to every cell leaves each subscriber's standardized value unchanged, since no cell reaches the cap (the most congested reaches 0.88), so the congested month's outcome file is identical to the training month's, with 13.44% leaving.

## Data audit

These figures describe the training month and come from the generator and exploratory notebooks.

| Check | Value |
|---|---|
| Sessions | 133,509 |
| Subscribers | 10,000, all with at least one session and all in the outcome file |
| Window | `2024-11-01 00:03:55` to `2024-12-01 20:13:07` |
| Sessions started per day | 4,338 to 4,589 |
| Sessions per subscriber | median 10, 90th percentile 27, most 444 |
| Traffic | 60,151.1 GB |
| Blank retransmission figures | 25.22% of sessions, 54.79% of sessions under two minutes |
| Blank round trip times | 11.92% of sessions |
| Unnamed handsets | 0.57% of subscribers |
| Blank throughput or traffic | 0 |
| Duplicate session IDs | 0 |
| Subscribers who left in the next 30 days | 13.44% |
| Longest run of digits in any ID | 7 (a phone number, IMSI or IMEI has 10 or more) |

The window ends on December 1 because 154 sessions start late on November 30 and run past midnight. The busiest hour, starting at 8 in the evening, carries 7.6% of sessions and the quietest, starting at 4 in the morning, carries 0.8%.

Averaging over a month hides most of the blanks, and the ones that remain are not random. Sessions under two minutes miss the retransmission figure 54.0% of the time against about 25% for longer ones, and the 474 subscribers whose sessions mostly lack it left at 17.7% against 13.2% for everyone else. That looks like an indirect effect, since short sessions belong to less engaged subscribers and low engagement is a cause of leaving in the generator. Nothing in the generator ties a blank to leaving directly.

## What the data cannot show

Everything here comes from one designed month. The segments, the satisfaction score and the churn rankings find what the generator put there and say nothing about how strong those signals are on a real network.

The month has no voice or SMS, no roaming, no tariff, no location beyond a home cell, and no weekly cycle, holiday or outage. Nobody changes handset or cell during the month, and every subscriber has at least one data session, while on a real network the least engaged subscribers of all would have none.

The home cell drives most of the experience measures. It explains 80.4% of the variance in log round trip time against 8.4% for the handset tier, but the features never carry it, so a segment alone cannot say where a subscriber is badly served.

The competitor promotions are real in the generator and nearly invisible in the data. With a median of 67 subscribers per cell, the spread of churn between cells left after the round trip trend is 4.5 points, against 4.2 points from chance alone.
