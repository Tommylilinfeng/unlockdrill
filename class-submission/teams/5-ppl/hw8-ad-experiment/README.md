# Homework 8: Ad experiment (5 PPL, UnlockDrill)

On November 30 the team confirmed $0 spent. The web signup test is complete. Meta delivery evidence is pending.

- [Experiment card](experiment_card.md) with the proposed audience, schedule and decision rule.
- [GA4 Realtime](analytics/realtime-tagged-visit-and-signup.jpg) shows the campaign-tagged landing visit and one signup during the production test. [Key-event settings](analytics/key-event-configuration.jpg) show the coded account event `sign_up`.
- [Demand strategy](../demand_strategy.md) and [November 30 weekly update](../weekly_update_2026-11-30.md).

## The ad

| | |
| --- | --- |
| Platform | Meta, Instagram placements only |
| Page | `/for/scrollers`, "Start with one question. That's the whole ask." |
| Link | `https://unlockdrill.com/for/scrollers/?utm_source=meta&utm_medium=paid&utm_campaign=5ppl_unlockdrill_adtest_nov2026&utm_content=scrollers_v1` |
| Headline | Start with one question. |
| Text | Meant to study, opened your phone instead? UnlockDrill asks one SAT question first. Answer it in under a minute, then you're back. Skip anytime. Free, for ages 18+. |
| Button | Sign up |
| Image | [Live question screen at mobile width](creative/question-preview.jpg) |
| Proposed budget and dates | $100 lifetime, Mon Nov 30 10:00 AM ET to Mon Dec 7 10:00 AM ET |

## Delivery and reporting

| As of | Impressions | Link clicks | Paid web signups | Spend |
| --- | ---: | ---: | ---: | ---: |
| November 30, before launch | — | — | — | $0, team-confirmed |

Dashes indicate that a delivery report is pending. One team test signup appeared in GA4 and is excluded. For the first delivery row, take impressions, **link clicks** and spend from the same Meta date range. In GA4 filter the web stream by session source `meta`, medium `paid`, this campaign and event `sign_up`. Exclude team tests and iOS app events. Record the reporting cutoff and timezone.

## What the Meta owner supplies

1. Before launch, send the account owner’s name, the seven-day link-click forecast (or the range and period Meta shows), final targeting and placements, and scheduled start/end with timezone. Use a $100 lifetime budget. If Meta provides no click forecast, record what it actually shows and identify the course estimate separately.
2. When active, save an Ads Manager screenshot showing Active status, the $100 lifetime budget, and both dates in `screenshots/`. Use two captures if those fields are on separate screens. Crop billing and account details.
3. After at least one day of delivery, add a dated dashboard capture with impressions and spend above zero, link clicks, and the reporting window. The team adds the matching GA4 paid web signup count.

## Submission

The assignment text requires launch by November 13 and the HW9 result by November 20. The team’s proposed run starts later. Confirm the accepted timing with course staff. Put the final card and evidence in `teams/5-ppl/hw8-ad-experiment/` on the class PR, move the HW6 demand strategy to the team root, and include the weekly update there. One teammate submits the class PR link in CourseWorks.
