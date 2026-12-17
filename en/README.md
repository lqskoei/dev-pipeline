# Dev Pipeline V1.0.0 — English Edition

## Overview

Dev Pipeline is a multi-agent software engineering workflow for Claude Code. It supports Feature Mode for new development and Debug Mode for evidence-driven issue investigation and repair.

## Installation

1. Extract this language package.
2. Copy its `.claude` directory into the target project's root directory.
3. Do not overwrite an existing project `CLAUDE.md`. If desired, merge selected rules from `CLAUDE.md.example` into the existing file.
4. Run `claude` from the project root.
5. If the skill does not appear, run `/reload-skills` or restart Claude Code.

## Usage

Feature development:

```text
/dev-pipeline --feature Build a user login feature with JWT and RBAC.
```

Bug investigation and repair:

```text
/dev-pipeline --debug The device occasionally reboots after running for a while; logs show watchdog timeout.
```

## Human decision gates in Debug Mode

1. After root-cause review, the User decides whether to approve the fix, escalate to the responsible party, or request more investigation.
2. After the Developer fixes and builds, the Main Agent asks the User whether verification should proceed.
3. After the final summary, the Main Agent must wait for explicit User confirmation before closing the issue.

Build and flashing operations must follow the project's actual configuration. Never guess device targets, commands, or flashing parameters. Obtain confirmation before operations that may affect field devices or production firmware.

## Included agents

- Investigator: issue investigation
- Designer: architecture design and root-cause analysis
- Developer: implementation, bug fixes, builds, and applicable flashing
- Tester: testing and regression verification
- Reviewer: independent code review

## Version and notes

- Version: **V1.0.0**
- Agents use `model: inherit` by default and inherit the model selected for the current Claude Code session.
- This workflow is orchestrated through Skills and agent prompts; it is not an unbypassable CI/CD enforcement gate.
- Check `git status` before work and preserve existing user changes.
- Never report tests, builds, or flashing as successful unless they were actually performed.
- Git merge, push, deployment, and release are not performed automatically.
