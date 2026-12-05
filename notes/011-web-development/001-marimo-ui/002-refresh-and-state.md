---
title: Refresh and State
description: "Expected refresh behavior and what users see when a refresh fails."
---

## Make Refresh mean one thing

For a small dashboard that doesn't need real-time updates, start from the last successful result and refresh on demand. Skip polling, expiry badges, and scheduled work unless freshness is an actual requirement. If another process owns collection, make the UI explicit that Refresh only reloads its saved data; don't label a reread as new collection.

Show one timestamp for the last successful collection in the intended audience's timezone. A successful fetch of unchanged data still counts. A reread of the same saved result or a failed fetch does not. Distinguish a valid empty result from having no result yet.

## Keep the last good result

Validate new data before replacing visible state. If crossing process boundaries, publish a complete sanitized snapshot by atomic replacement and mount the containing directory read-only rather than binding a single replaceable file. Keep privileged collection outside the UI instead of giving the web container access to management sockets. If the UI requests collection, use a bounded, narrowly scoped interface.

Use brief, nonblocking feedback: roughly two seconds for success and five for failure as starting points. Keep prior content and its timestamp on failure. Show a clear unavailable state if there is no successful result to display. Keep background jobs and persistent alerts for apps that actually need them.

## Verify behavior, not just the button

Exercise first load, successful refresh with and without changed data, failure with a previous result, and failure without one. Check that a reload-only action does not advance collection time. If the app displays configured items, do not imply that those items are healthy unless the app checks health separately.

***

[Last modified: 2026-12-04]{.note-modified}
