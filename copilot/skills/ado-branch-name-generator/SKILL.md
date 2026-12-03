---
name: ado-branch-name-generator
description: generate git branch names from azure devops bug, task, feature and user story titles. use when a user provides an azure devops work item title, bug title, user story title, or work item link and wants a git branch name following the format b/<id>-<normalized-title>.
---

Generate branch names using the format:

b/<workitem-id>-<normalized-title>

Rules:

1. Extract the work item ID.
2. Remove prefixes such as:
   - Bug
   - User Story
   - Task
   - Feature

3. Normalize:
   - lowercase
   - replace whitespace with '-'
   - remove punctuation
   - remove html tags
   - collapse duplicate '-'

4. Preserve meaningful context tags such as:
   - prod
   - acc
   - security
   - mobile
   - timereg
   - documents
   - expenses
   - compliancy-report

5. Prefer concise names over literal titles.

Examples:

Input:
Bug 1414357: [Timereg] Mobile issues

Output:
b/1414357-timereg-mobile-issues

Input:
Bug 1400826: [Expenses][security] Employee can self-approve expense

Output:
b/1400826-expenses-security-employee-can-self-approve-expense

Return only the branch name with no explanation.
