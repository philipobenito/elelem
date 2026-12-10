# Per-System Fetch

**Load model**: this file is **not** always in context. `./SKILL.md` loads it at step 2, once the reference has been resolved to a system. Read the section for that system and skip the rest; the others describe APIs this run will not call.

Each section covers both halves of what recovery needs: the call that fetches a ticket, and the mechanism the design walk follows to reach its parent. Parents are found through the system's native mechanism wherever one exists; body-text references (`Part of #N`, `Epic: #N`) are the fallback for paths with no native link, and each section says which those are.

## GitHub Issues

With GitHub MCP, use `issue_read` with `get` for the issue, `get_parent` for its parent and `get_sub_issues` for its children. With `gh issue view <number> --json title,body,labels,state,milestone,projectItems`, add `parent,subIssues` when supported. For CLI versions without those fields, use `gh api` with the [sub-issue endpoints](https://docs.github.com/en/rest/issues/sub-issues): `GET /repos/{owner}/{repo}/issues/{number}/parent` and `GET /repos/{owner}/{repo}/issues/{number}/sub_issues`.

Follow the native parent first, then `Part of` or `Epic:` references in the body when there is no native link.

## Jira

With Atlassian MCP tools: `getJiraIssue` with the issue key. The response includes the `parent` and `epic` fields natively, and the issue type (Epic, Story, Task) is useful context for what a node is likely to carry.

**Parent**: follow the `parent` or `epic` field on `getJiraIssue`. If neither is set, follow the `Part of <key>` reference in the body when present.

## GitLab Issues

Use GitLab MCP or `glab api graphql` to fetch the work item in its project or group namespace. Read its description and the parent and children from the [Work Items API](https://docs.gitlab.com/api/graphql/epic_work_items_api_migration_guide/) hierarchy. On instances without the work item hierarchy, read the epic association. For project issues, `glab issue view <number>` also provides the description. Follow `Part of` or `Epic:` references there when the item has no native parent.

## Linear

With Linear MCP tools. The response includes the `parent` field.

**Parent**: the `parent` field on the issue; body-text references where a workspace was populated without nesting.

## Markdown Document

A document needs no fetch call: read the file. Its heading structure is the shape, and the walk collapses to reading it. Where the document was written by the handoff skill, the file body carries the design under `## Design` and each ticket is a heading inside `## Tickets`, with grouping expressed by heading nesting; a hand-written document may use any structure, and its headings are read for what they say rather than matched against that template.
