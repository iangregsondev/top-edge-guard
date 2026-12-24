# Triage Labels

The skills speak in terms of five canonical triage roles. This file maps those roles to the actual label strings used in this repo's issue tracker.

| Label in mattpocock/skills | Label in our tracker | Meaning                                  |
| -------------------------- | -------------------- | ---------------------------------------- |
| `needs-triage`             | `needs-triage`       | Maintainer needs to evaluate this issue  |
| `needs-info`               | `needs-info`         | Waiting on reporter for more information |
| `ready-for-agent`          | `ready-for-agent`    | Fully specified, ready for an AFK agent  |
| `ready-for-human`          | `ready-for-human`    | Requires human implementation            |
| `wontfix`                  | `wontfix`            | Will not be actioned                     |

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), use the corresponding label string from this table.

The label names are also written in `.github/workflows/issue-approved.yml`, `.github/workflows/needs-info.yml`, the forms in `.github/ISSUE_TEMPLATE/`, `CLAUDE.md` and the rest of this file. If you rename a label, update all of them.

## Lifecycle

Only the maintainer decides which triage label an issue gets. An agent can suggest one, but adds or changes it only after the maintainer agrees. The one exception is the `Needs info` workflow, described in steps 4 and 5.

1. **Opening**: a new issue starts at `needs-triage`. The issue forms add it, but `gh issue create` doesn't use the forms, so add `--label needs-triage`. If the maintainer has already agreed the issue's content and label, use that label instead. Issues created by `/wayfinder` are the exception: they're for planning, so they carry only `wayfinder:` labels, never a triage label, and these steps don't apply to them.
2. **Triage**: the maintainer replaces `needs-triage` with one of the other four labels. If that is `wontfix`, comment with the reason, then close the issue with `gh issue close <n> --reason "not planned"`. When asked what to work on next, an agent also lists the `needs-triage` and `needs-info` issues, and any open issues with no triage label (apart from `wayfinder:` ones), and suggests what to do with each.
3. **Starting work**: work starts only on `ready-for-agent` or `ready-for-human`. If an issue has neither, stop and tell the maintainer. The `Issue approved` check (`.github/workflows/issue-approved.yml`) enforces this on every PR to `main`: it fails unless every issue the PR closes is open and has one of those labels, apart from the [PRs with no issue](#prs-with-no-issue) below. Changing an issue's label doesn't run the check again, so afterwards press "Re-run" on any open PR that closes it, or edit the PR's description.
4. **Waiting for information**: ask the question in a comment, and ask for the answer as a comment too, because an edited description doesn't always count as a reply. Make any other changes to the issue, then check whether an answer has already arrived. If it has, don't add `needs-info`: the workflow below would miss that answer. If not, add `needs-info` last.

   After that, any comment by a person counts as a reply, even the maintainer's. So do editing an older comment and most other changes, such as a new title or label. To ask a follow-up question or edit a comment, remove `needs-info` first, then follow the same steps to add it again.

   Once a day, the `Needs info` workflow (`.github/workflows/needs-info.yml`) checks the open `needs-info` issues:

   - **After a reply**, it replaces `needs-info` with `needs-triage`.
   - **After 14 days with no reply**, it closes the issue as not planned, with a comment saying why and how to continue. Editing the description either restarts the 14 days or counts as a reply.

   It doesn't notice replies to issues that are already closed.

5. **Closing**: a closed issue keeps no `needs-*` label, so whoever closes it removes `needs-triage` or `needs-info`. The `Needs info` workflow removes any they miss, once a day. The other labels stay, as a record of the decision.

   If the issue was finished, not closed as `wontfix` or for lack of a reply, its acceptance criteria also get checked off after it closes. Merging its PR usually closes it automatically, so this step is easy to miss. The maintainer checks them off, or an agent does once the maintainer agrees. If the issue has an agent brief (a comment written during triage), use only the brief's list. Any boxes in the issue body then stay empty, which is expected. Otherwise, use the list in the issue body. If there's no list, there's nothing to check off.

   - Check a box only once that point has been verified. A merged PR isn't proof on its own.
   - If a point can only be verified after merging, check it off then, even though the issue is already closed.
   - If a point was dropped, not met or is still waiting to be verified, leave its box empty and say why in a comment.

6. **Reopening**: a reply to a closed issue doesn't reopen it: only the maintainer decides that, although people can reopen an issue they closed themselves. When an issue is reopened, replace `ready-for-agent`, `ready-for-human` or `wontfix` with `needs-triage`, or add `needs-triage` if it has no triage label, and uncheck any point that no longer holds. The old label was for the finished work, and leaving a `ready-for-*` label on would let a PR pass the `Issue approved` check before the issue is triaged again.

## PRs with no issue

`no-issue-needed` is a label for PRs, not issues. It makes the `Issue approved` check pass without an approved issue, and is meant for small wording fixes, such as typos and broken links.

Only the maintainer decides whether a PR gets it. An agent can suggest it, but adds it only after the maintainer agrees. Adding it runs the check again automatically.

## Labels changed by automation

Labels that start with `bot:` are added and removed by automation. People and agents never change them by hand.

`bot:ai-assisted` marks a PR whose author said they used AI. The `AI label` workflow (`.github/workflows/ai-label.yml`) reads the `**AI:**` line in the PR's description when the PR is opened, edited or reopened:

- **"None"** removes the label.
- **Any other answer** adds it, even "No" or "N/A".
- **An empty or missing line** changes nothing.

If the label is wrong, edit that line and the workflow updates it. The label shows only what the author wrote: nothing checks whether it's true.

The label's name is also written in `.github/scripts/ai-label.mjs`, its tests, the workflow and `.github/pull_request_template.md`. If you rename it, update all of them.
