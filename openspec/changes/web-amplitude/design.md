## Decisions

Use [Amplitude HTTP V2](https://amplitude.com/docs/apis/analytics/http-v2) over HTTPS, one small event per action. The browser gets only the public ingestion key. A strict event list and no referrer prevent the page URL, query, identity, answers or app selection entering the payload. A random tab identifier ties steps together. No session replay, SDK autocapture, cross-site cookies or persisted queue. A blocked request can lose a count and must never delay an exit.

Use the existing distinct lesson step reporter and practice callbacks. Count signup starts on the first edit of a registration form. Count success only with a session, with a separate pending event for email confirmation. Leave GA4 semantics unchanged. The private /privacy control means this is a self-selected sample.

## Verification

Use a local opt-in browser run with environment=qa. Inspect Event Segmentation and exclude QA from production analysis. Configure the correct project region before release. No App Store or device behavior is inferred.
