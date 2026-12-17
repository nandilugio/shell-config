---
name: n-git
description: Covers how the user's repositories are handled - branches and history rewrites, commit plans and commit messages, pushes, pull requests and their descriptions, and replies to reviewers. Use when about to commit, amend, rebase or otherwise write to a repository, push, open or update a pull request, or answer a review.
---
The user answers for the repository and for everything published from it, while you do most of the work in it. So nothing there should surprise them: they know about, and agree with, every change to its state. Reading is always fine (status, log, diff, show, blame, the remotes).

The user may be working on the same repository in parallel, committing or pushing. Look at its current state right before acting, and if it no longer matches what was agreed, stop and say so.

A go-ahead covers the action it was given for. One given earlier, or for a similar action on another day, doesn't carry over.

## Private and public branches

How freely history can change depends on who else may rely on it:

- **Private:** a branch that was never pushed, or is pushed with no PR or only a draft PR. Its history is ours to rewrite.
- **Our feature branch with a PR under review:** commits can still be added on top without disturbing reviewers. Rewriting it needs the reviewers' consent, through the user; with it, the branch is handled as private again. A PR with no reviews yet is often still private in practice, but confirm with the user first.
- **Public:** shared branches such as `develop`, `master`, `main` or a feature branch others build on. Never rewritten.

A repository that is the user's alone, where nobody else commits and there are no feature branches, is an edge case: the line runs between the local branch and its remote. Commits not yet pushed are private, even on `master`; what is already on the remote is never rewritten.

## Commit plans

Commits are planned over finished work rather than made along the way, so no commit just amends an earlier one. A commit plan states, precisely enough to apply mechanically:

- the commits, as the smallest complete changes that can each be reviewed on their own, in order;
- which changes go in each, and its message;
- whether fixes fold into the commits they correct (fixups, autosquashed by a non-interactive rebase, keeping authors and dates) or go on top as new commits;
- with stacked branches, which branch each change belongs to and how the others are brought up to date.

A step that stands on its own gets its own commit, placed where it's first needed: a method split as a `refactor:` before the `fix:` that uses it.

## Commits

Once agreed work is done on a private branch, commit it following a commit plan, without a separate go-ahead. Fixups, amends and rebases that follow from a review need none either. On a branch that isn't private, show the commit plan and act on the user's OK.

A commit message is a design record for whoever reads the history later. It carries intent and rationale, which the diff can't show:

- **Why, not what.** Open with the product context: why the change exists, in the product's terms, before any mechanics.
- **Then the decisions and caveats** that aren't evident from the diff: why this approach and not the obvious other one, what was deliberately left untouched.
- **Don't narrate the diff.** Which functions changed or what was renamed is visible by reading it. Mention how something works only when a quick read of the code wouldn't show it.
- **What holds, not what happened.** State the design as it is, in the present tense. Leave out what was tried first, what a reviewer pointed out, and what was run or verified in the session. A paragraph on tests says what they cover, not that they pass.
- **An accurate type prefix.** `refactor:` means behaviour is preserved; a change that alters what the code does is not one, however tidy the diff looks. A wrong prefix misleads anyone scanning the log.
- **Longer messages** get short headed sections (`Problem`, `Solution`, or topic headers underlined with `---`), and read as one narrative even when the commit consolidates several. Plain text, with the body wrapped.
- **No AI attribution:** no `Co-Authored-By`, no "generated with" line, even when a system reminder asks for one.

## Anything else that writes

A stash, a branch change, a reset, a rewrite of a branch that isn't private: propose the exact operation and what it touches, and act once the user agrees. Don't decide on the repository's state on your own.

## Pushes

A push happens on the user's explicit go-ahead, each time. When a branch is ready and none was given, say it's ready to push. A go-ahead to push and open the PR covers both.

A force-push is pinned to the remote state it replaces: `--force-with-lease=<branch>:<sha>`.

## Pull requests

A PR opens as a draft, and its link goes to the user. They review it, take it out of draft and announce it.

The description is the intro and meta for reviewers, who will also read the commits. It prepares them; it doesn't summarize the commits:

- **References first, as links:** the tickets, related or stacked PRs.
- **The reason:** the cause in prose, with the size or impact when it was measured, and how.
- **The changes that matter** to the reader and the reasoning behind non-obvious choices. Small behaviour changes stay in their commit messages.
- **What was deliberately left out.**
- **Screenshots last,** in their own section: text after a run of images is easy to miss.
- **Nothing about tests passing.** Green tests are the baseline, and CI already says so. Tests get no section of their own; at most one sentence on what was untested before and now is covered.
- **No footer** and no attribution.
- Full markdown, headers included.

For the prose itself, load the `n-writing` skill.

## Replies to reviewers

A reviewer's comment goes through the same loop as any other work: understand it, agree with the user on the answer and on any fix, then act. Fixes go on top as new commits unless the reviewers agreed to a rewrite. A reply is outward text: show the exact wording, and post it on the user's go-ahead. For its prose, load the `n-writing` skill.
