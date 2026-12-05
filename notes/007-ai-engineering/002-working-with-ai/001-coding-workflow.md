---
title: Coding Workflow
description: "Handoffs, decisions, and verification checkpoints in an AI-assisted coding workflow."
---

I work with an agent in short handoffs. We agree on the outcome first; the agent implements and shows what it verified; I review the evidence and decide whether to merge. Small changes can skip a ticket and a design round, but not a check that proves the change works.

## Agree on What Done Means

Start in chat. I ask the agent to surface assumptions and edge cases, then we agree on the outcome, what’s out of scope, and what I’ll accept as proof. If the agent still has to guess at a product or design decision that would change the implementation, we’re not ready to start.

For substantial work, the agent records the agreement in a Notion ticket. If the work needs splitting, each sub-item should deliver something I can check on its own, with its own acceptance criteria and blockers. For a small task, chat is enough. The handoff is ready when the agent can pick up the agreed slice without reopening the whole discussion.

## Hand Off an Isolated Workspace

I hand the agent a Herdr space or an Orca worktree, or use a plain Git worktree with Hermes. The agent confirms the repo, branch, and checkout before editing. The shared checkout stays out of the work.

If the work needs a design choice, the agent presents options with `/mockup-rounds` and I pick a direction before it implements that part. Otherwise, it goes straight to the agreed slice.

## Implement and Resolve Decisions

The agent implements the agreed slice and updates the relevant ticket sub-items. It can make routine implementation choices within scope. If a decision would change the scope, behavior, or acceptance criteria, it records the question on the relevant Notion sub-item, sets `Blocked on: me`, and waits on that part of the work. I answer in a Notion comment, or in chat for a small task. The agent records the decision before resuming.

## Verify the Result

The agent checks each acceptance criterion through the interface the user actually uses. For a UI change, that means starting the dev app and exercising the affected flow, not just passing the build. For an API change, that can mean sending a request to the running endpoint and checking the response and resulting state. Tests and linters are useful evidence, but they don’t replace a check of the behavior we agreed on.

If a check fails and the fix is within scope, the agent reproduces the problem, fixes it, and reruns the affected checks. If it can’t run a check, it reports the gap instead of counting it as a pass. The handoff should say what was checked, what passed, and what’s left for me to verify.

## Review, Merge, and Close

Once the checks and acceptance criteria pass, the agent uses `/git-pr` to prepare the review handoff and opens a PR when requested. I review the diff and the evidence, ask for changes if needed, and decide whether to merge. The agent runs `/clean-up` only after it confirms the merge. A review-ready PR is not a merged change, and a merge is not proof of deployment.

## What I’d Improve Next

The next improvements are to make the scope check more repeatable, give each repo a concrete verification recipe, and review changes against both the ticket and repo conventions before the PR handoff. A recurring correction is a candidate for an automated check once I can show it would have caught a real mistake. These are improvements to try, not gates this workflow assumes are already automated.

***

[Last modified: 2026-12-04]{.note-modified}
