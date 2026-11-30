# UnlockDrill (5 PPL): Ad experiment card

Pre-launch draft, November 30. The team confirmed $0 spent. Finalize sections 1–8 on the class PR before the scheduled start, then freeze them. Record the seven-day result in section 9 for HW9.

---

## 1. Question

Should we keep sending new SAT takers to the "smaller first step" page (`/for/scrollers`) and its promise, "Start with one question. That's the whole ask," as our main way in?

## 2. Hypothesis

At least 8% of visitors from a Meta ad shown to US SAT takers aged 18 to 20, who see the promise "Start with one question," will create an UnlockDrill account.

## 3. The one variable

- **What we're testing:** the page. Does `/for/scrollers` turn cold visitors into account signups?
- **Everything we hold fixed:** one page (`/for/scrollers`) and the account flow behind it (`/signin`), one ad (one image, one headline, one text), one audience, $100 lifetime budget, the dates below, Instagram placements only. We will not change `/for/scrollers` or `/signin` until the end date.

## 4. Audience

- **Platform and targeting:** Meta, Instagram placements only (Feed, Stories, Reels). United States. Ages 18 to 20. Interests: SAT, College Board, Khan Academy, test preparation (whichever of these Meta offers when we build the audience). Advantage+ audience expansion off.
- **Why this audience:** our interviews and Reddit research came from SAT takers, and our 6 usability testers (homework 7) were SAT takers aged 18 to 19. Signups are limited to adults 18 and over under the course's data rule, so the ad is shown only to people 18 and over. Our interviewees describe losing study time to the phone ("Once I pick up my phone, hours are gone," I03), and Instagram is the app our landing page and demo are built around.

## 5. Setup

- **Platform:** Meta
- **The question this platform can answer:** do visitors sign up?
- **Campaign objective:** Traffic, optimized for link clicks
- **Budget:** $100 as a lifetime (total) budget
- **Proposed schedule:** November 30 at 10:00 AM to December 7 at 10:00 AM, Eastern. Owner to confirm the actual seven-day window in Ads Manager before launch and update the card if it changes.
- **Ad link:** `https://unlockdrill.com/for/scrollers/?utm_source=meta&utm_medium=paid&utm_campaign=5ppl_unlockdrill_adtest_nov2026&utm_content=scrollers_v1`
- **What counts as a signup:** an account created on unlockdrill.com (the create-account form succeeds, which fires the Google Analytics `sign_up` event) in the web stream, with session source `meta`, medium `paid`, and campaign `5ppl_unlockdrill_adtest_nov2026`. Accounts made by our team for testing are excluded.
- **Where we read signups from:** Google Analytics 4, `sign_up` events by session source, medium and campaign. We cross-check against new accounts in our database (Supabase) created between the start and end dates, excluding team test accounts.
- **Tracking check:** Yes. On November 30 a teammate-authorized QA signup reached the production profile from the tagged link via Sign in → Create an account. GA4 Realtime showed the tagged landing URL and one `sign_up` key event. Exclude this QA account from paid results. [Realtime evidence](analytics/realtime-tagged-visit-and-signup.jpg) · [Key-event settings](analytics/key-event-configuration.jpg)
- **Expected clicks:** about 166 (the course's typical figure for $100 on Meta; the owner will record Meta’s link-click estimate or displayed range and whether it is daily or for the full run)

## 6. The bar

The thresholds below use the course template’s 166-click planning row. Compare the seven-day Ads Manager estimate with the [course table](https://github.com/kenxle/columbia-startup-studio-fall-2026/blob/main/resources/template_experiment-card.md) before freezing the card. Record the selected row here before spending.

- We read the result once, after the end date.
- Floor: 2% of clicks create an account, which would mean the page isn't working. Good: 8%. Row used: 2% vs. 8% at 166 clicks.
- **PASS** if signups are 8 or more.
- **FAIL** if signups are 7 or fewer.
- **UNCLEAR:** none at this row.
- **Our prediction:** 5 signups. In homework 7, 4 of 6 testers hesitated at account creation before they had seen a question, so we expect the account step to cost us.

## 7. What we'll do

- **If PASS:** make `/for/scrollers` and the "one question" promise the default for our outreach and our Demo Day story, and put our effort into getting these new accounts through iPhone setup.
- **If FAIL:**
  - **Low click rate** (link click-through rate below 0.5%): the hook or the audience is off. Rewrite the ad angle, or test the "control, not a lock" page (`/for/blocker-skeptics`) next.
  - **Clicks but few signups:** the page is off. Ship the homework 7 change first: let people answer a question before asking for an account, then ask right after the explanation.
- **If UNCLEAR:** not possible at this row. If Meta delivers far fewer clicks than expected, we don't spend more and decide from our interviews and usability tests.

## 8. Stop rules

The only reasons to touch the ads mid-test: tracking is broken, the ad is disapproved, or spend is running over budget. Nothing else.

- **Owner of the ad account and this card:** Awaiting the name of the teammate responsible for Ads Manager and billing.

## 9. Result

Fill in after the end date (homework 9).

- **Impressions:** ___ **Clicks:** ___ **Click rate:** ___%
- **Signups:** ___ **Signup rate:** ___%
- **Spend:** $___ **Cost per signup:** $___
- **Call:** PASS / FAIL / UNCLEAR
- **Did we do what section 7 said?**
