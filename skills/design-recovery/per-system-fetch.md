# Per-System Fetch

## GitHub Issues

Use `issue_read` with `get`, `get_comments`, `get_parent` and `get_sub_issues` as needed. Check closing pull requests and cross-references on the issue timeline for related work.

With `gh issue view <url> --json`, request `title,body,state,stateReason,labels` and the supported relationship fields (`parent`, `subIssues`, `blockedBy`, `closedByPullRequestsReferences`). Check `gh issue view --help` for available fields. Use `gh api --paginate` for comments, timeline events and, when `blockedBy` is unavailable, `repos/OWNER/REPO/issues/NUMBER/dependencies/blocked_by`. The [sub-issue endpoints](https://docs.github.com/en/rest/issues/sub-issues) expose parents and children.

## Jira

Use `getJiraIssue` for the description, parent or epic association and issue links. Check the direction of blocking links. Read all pages of [issue comments](https://developer.atlassian.com/cloud/jira/platform/rest/v3/api-group-issue-comments/#api-rest-api-3-issue-issueidorkey-comment-get). Follow review links from the discussion or the development integration when available.

## GitLab Issues

Use GitLab MCP or `glab api graphql` to read the work item and its [hierarchy](https://docs.gitlab.com/api/graphql/epic_work_items_api_migration_guide/) in its project or group. Use the epic association on instances without work item hierarchy support. For project issues, read `discussions` for threads and replies, `links` for blockers, and [`related_merge_requests`](https://docs.gitlab.com/api/issues/#list-all-merge-requests-related-to-an-issue) for changes. These endpoints are relative to `GET /projects/:id/issues/:issue_iid`.

## Linear

Use `get_issue` with relations to find the parent and blockers. Fetch the discussion with `list_comments`. Check issue attachments and links in the discussion for related reviews or design documents.

## Markdown Document

In a handoff backlog, read `## Design` and the requested entry under `## Tickets` for its deliverable, acceptance criteria and named prerequisites. For other documents, follow the sections and references that define the requested work.
