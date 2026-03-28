# Trader Performance vs Bitcoin Market Sentiment

## Dataset Overview

- Sentiment rows: 2644
- Trader rows: 211224
- Joined rows with matching sentiment: 211218
- Trader rows missing a sentiment match: 6
- Invalid timestamp rows: 0
- Trade date coverage from trader file: 2023-05-01 to 2025-05-01
- Important note: although the assignment text suggests 2024 trader data, the provided `Timestamp IST` values span May 2023 through May 2025, and the analysis uses the observed dates in the file.

## Key Findings

- All five sentiment regimes were net profitable in aggregate, but the amount of profit per dollar traded varied significantly.
- Best sentiment regime by total net PnL: **Fear** with net PnL of **32,64,698.49** and win rate of **87.29%**.
- Worst sentiment regime by total net PnL: **Extreme Fear** with net PnL of **7,15,221.61** and win rate of **76.22%**.
- Best capital efficiency came during **Extreme Greed** at **21.5975** net PnL per $1,000 traded.
- Weakest capital efficiency came during **Extreme Fear** at **6.2473** net PnL per $1,000 traded.
- Opening actions such as `Open Long` and `Open Short` often show zero realized PnL and negative net because fees are booked immediately while profit is realized only when the position closes.
- Fees are material, so the report uses **net PnL = closed PnL - fees** for decision-oriented comparisons.

## Sentiment Summary

| Sentiment | Trades | Realized Trades | Win Rate % | Gross PnL | Fees | Net PnL | Net PnL / Trade | Net PnL / $1k Traded |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Fear | 61837 | 29808 | 87.29 | 33,57,155.44 | 92,456.95 | 32,64,698.49 | 52.7952 | 6.7547 |
| Extreme Greed | 39992 | 20853 | 89.17 | 27,15,171.31 | 27,030.67 | 26,88,140.65 | 67.217 | 21.5975 |
| Greed | 50303 | 25176 | 76.89 | 21,50,129.27 | 63,098.69 | 20,87,030.58 | 41.4892 | 7.232 |
| Neutral | 37686 | 18159 | 82.39 | 12,92,920.68 | 39,374.27 | 12,53,546.41 | 33.2629 | 6.9548 |
| Extreme Fear | 21400 | 10406 | 76.22 | 7,39,110.25 | 23,888.63 | 7,15,221.61 | 33.4216 | 6.2473 |

## Top Accounts

| Account | Trades | Realized Trades | Win Rate % | Net PnL | Net PnL / $1k Traded |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0xb1231a4a2dd02f2276fa3c5e2a2f3436e6bfed23 | 14733 | 6279 | 79.1 | 21,27,387.28 | 37.6239 |
| 0x083384f897ee0f19899168e3b1bec365f52a9012 | 3818 | 1732 | 79.27 | 15,92,824.51 | 25.8168 |
| 0xbaaaf6571ab7d571043ff1e313a9609a10637864 | 21192 | 9997 | 99.12 | 9,31,567.10 | 13.6922 |
| 0xbee1707d6b44d4d52bfe19e41f8a828645437aab | 40184 | 22551 | 76.31 | 8,22,727.65 | 11.1018 |
| 0x513b8629fe877bb581bf244e326a047b249c4ff1 | 12236 | 5482 | 89.55 | 7,63,997.91 | 1.8153 |

## Bottom Accounts

| Account | Trades | Realized Trades | Win Rate % | Net PnL | Net PnL / $1k Traded |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0x8170715b3b381dffb7062c0298972d4727a0a63b | 4601 | 2341 | 75.22 | -1,69,200.51 | -16.6803 |
| 0x271b280974205ca63b716753467d5a371de622ab | 3809 | 1607 | 71.56 | -79,717.17 | -2.3534 |
| 0x3998f134d6aaa2b6a5f723806d00fd2bbbbce891 | 815 | 570 | 65.09 | -31,350.67 | -22.2361 |
| 0xb899e522b5715391ae1d4f137653e7906c5e2115 | 4838 | 2641 | 80.35 | -6,154.67 | -0.0565 |
| 0x39cef799f8b69da1995852eea189df24eb5cae3c | 3589 | 1767 | 66.55 | 12,998.26 | 0.756 |

## Directional Patterns

Top direction-plus-sentiment combinations by capital efficiency:
- Sell during **Extreme Greed**: net PnL **20,79,897.43**, win rate **92.47%**, efficiency **205.2908** net PnL per $1,000 traded.
- Sell during **Greed**: net PnL **7,64,600.86**, win rate **79.05%**, efficiency **75.3033** net PnL per $1,000 traded.
- Sell during **Neutral**: net PnL **2,08,930.32**, win rate **77.89%**, efficiency **54.7351** net PnL per $1,000 traded.

Weakest direction-plus-sentiment combinations by capital efficiency:
- Sell during **Extreme Fear**: net PnL **-1,41,046.64**, win rate **42.24%**, efficiency **-95.9228** net PnL per $1,000 traded.
- Sell during **Fear**: net PnL **-11,808.35**, win rate **76.69%**, efficiency **-2.6031** net PnL per $1,000 traded.
- Buy during **Fear**: net PnL **-1,476.27**, win rate **0%**, efficiency **-0.2814** net PnL per $1,000 traded.

## Hidden Patterns

Most efficient account and sentiment combinations with at least 500 trades:
- 0xb1231a4a2dd02f2276fa3c5e2a2f3436e6bfed23 in **Extreme Greed**: 1643 trades, net PnL **11,03,779.16**, win rate **93.84%**, efficiency **213.8473**.
- 0x430f09841d65beb3f27765503d0f850b8bce7713 in **Greed**: 772 trades, net PnL **2,27,299.96**, win rate **100%**, efficiency **193.4695**.
- 0x72743ae2822edd658c0c50608fd7c5c501b2afbd in **Greed**: 593 trades, net PnL **4,53,028.05**, win rate **69.89%**, efficiency **89.7149**.
- 0xb1231a4a2dd02f2276fa3c5e2a2f3436e6bfed23 in **Neutral**: 3457 trades, net PnL **3,98,266.55**, win rate **85.15%**, efficiency **43.9387**.
- 0x47add9a56df66b524d5e2c1993a43cde53b6ed85 in **Extreme Greed**: 3150 trades, net PnL **66,673.22**, win rate **85.04%**, efficiency **39.044**.

Least efficient account and sentiment combinations with at least 500 trades:
- 0x8170715b3b381dffb7062c0298972d4727a0a63b in **Greed**: 1653 trades, net PnL **-3,60,769.32**, win rate **70.08%**, efficiency **-124.0506**.
- 0x28736f43f1e871e6aa8b1148d38d4994275d72c4 in **Extreme Fear**: 574 trades, net PnL **-25,820.02**, win rate **59.35%**, efficiency **-55.7417**.
- 0x39cef799f8b69da1995852eea189df24eb5cae3c in **Extreme Fear**: 1668 trades, net PnL **-76,806.46**, win rate **47.68%**, efficiency **-11.3943**.
- 0x23e7a7f8d14b550961925fbfdaa92f5d195ba5bd in **Neutral**: 720 trades, net PnL **-12,194.69**, win rate **65.99%**, efficiency **-11.2427**.
- 0x271b280974205ca63b716753467d5a371de622ab in **Greed**: 540 trades, net PnL **-1,02,780.10**, win rate **43.14%**, efficiency **-9.801**.

## Strategy Implications

- Favor strategies that behave like the high-efficiency combinations in `Extreme Greed` and `Fear`, where the dataset shows the strongest net outcome per unit of capital traded.
- Treat fee drag as a first-class constraint. Some regimes generate decent gross PnL but lose a noticeable share of edge after transaction costs.
- Segment traders by market regime before copying or ranking them. A strong account overall can still underperform badly in a specific sentiment environment.
- Use the exported CSVs to build a screening layer that selects accounts conditionally on the current Fear and Greed regime rather than using a single static leaderboard.
