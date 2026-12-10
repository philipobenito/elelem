# Per-System Persistence

## GitHub Issues

Use `issue_write` and `sub_issue_write` with GitHub MCP. With `gh`, check `gh issue create --help` for `--parent`. If the flag is unavailable, create the issue and use `gh api` to [add the sub-issue](https://docs.github.com/en/rest/issues/sub-issues#add-sub-issue). The endpoint takes the parent's issue number in the path and the child's numeric **ID** in `sub_issue_id`.

If `gh issue create --parent` fails, the issue may already exist even if no URL was printed. Locate the child in the target repository and check its parent. Record any confirmed issue; on resumption, add only the missing link. If the outcome is uncertain, stop before retrying.

Record prerequisites as `Depends on #N`. Where native nesting is unavailable, use `Part of #N` for the immediate group and `Epic: #N` for the design-bearing parent.

## Jira

Use the Atlassian MCP tools to inspect the target project's work types and hierarchy before choosing types. In the default hierarchy, an Epic can parent Stories or Tasks; either can parent a Subtask. Set `parent` when creating the work item. For an approved text link to a parent, use `Part of <key>`. Record prerequisites separately with a `blocks` link from the prerequisite to the dependent item, or `Depends on <key>` in the body if the link type is unavailable.

## GitLab Issues

Identify the project and, for a group epic, its group. Use GitLab MCP or `glab api graphql` with the [Work Items API](https://docs.gitlab.com/api/graphql/epic_work_items_api_migration_guide/) for epics and their hierarchy. Without epics, use a project issue as the parent. Use native child types where supported; for other levels use `Part of` or `Epic:` with the parent's reference. Use a full URL for a reference outside the current project. Record prerequisites as `Depends on <reference>`.

## Linear

Resolve the team and any project the user selected. Use Linear MCP to create a parent issue and attach sub-issues. Record prerequisites with blocking relations. For a nesting level the workspace cannot represent, use `Part of <issue key>` or `Epic: <issue key>` in the child.

## Markdown Document

Use the file as the parent. Under `## Tickets`, use a third-level heading for each ticket, or for each group with its tickets one level below. Refer to prerequisites by ticket title. If work must alternate between groups, list the overall order before the group headings.

```markdown
# Invoice Export

## Goal

[Outcome]

## Design

[Full approved design]

## Tickets

### Write Invoice Rows

Write one row per invoice using the columns in the design.

**Dependencies:** None

**Acceptance Criteria:**

- [ ] Each invoice appears once in the CSV.

### Download the CSV

Serve the CSV for the month selected on the invoices page.

**Dependencies:** Write Invoice Rows

**Acceptance Criteria:**

- [ ] The download contains the selected month's invoices.
```
