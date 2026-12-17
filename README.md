# Dev Pipeline V1.0.0 — Bilingual Edition

**One workflow, two language packages.** Both packages provide the same functionality and workflow stages; only the language of the Skill instructions, agent prompts, and documentation differs.

## Package contents

```text
dev-pipeline-v1.0.0-bilingual/
├── README.md
├── VERSION
├── zh/
│   ├── .claude/
│   │   ├── agents/
│   │   └── skills/dev-pipeline/SKILL.md
│   ├── README.md
│   ├── CLAUDE.md.example
│   └── VERSION
└── en/
    ├── .claude/
    │   ├── agents/
    │   └── skills/dev-pipeline/SKILL.md
    ├── README.md
    ├── CLAUDE.md.example
    └── VERSION
```

## Choose one language package

- `zh/` — Chinese Skill, Chinese agent prompts, Chinese README.
- `en/` — English Skill, English agent prompts, English README.

**Install only one language variant in a given project.** Both variants intentionally use the same Skill name (`dev-pipeline`) and agent names. Installing both into the same `.claude` directory would cause name/path collisions. To change language, back up the existing `.claude` files and replace them with the other language package.

## Install the Chinese package

1. Open the `zh/` folder.
2. Copy `zh/.claude/` into your project's root directory.
3. Read `zh/README.md` for usage and notes.
4. Start Claude Code in the project and run:

   ```text
   /dev-pipeline --feature 开发用户登录功能
   ```

   or

   ```text
   /dev-pipeline --debug 设备运行时出现 watchdog timeout
   ```

## Install the English package

1. Open the `en/` folder.
2. Copy `en/.claude/` into your project's root directory.
3. Read `en/README.md` for usage and notes.
4. Start Claude Code in the project and run:

   ```text
   /dev-pipeline --feature Build a user login feature
   ```

   or

   ```text
   /dev-pipeline --debug The device reports a watchdog timeout
   ```

## Reload the skill

If Claude Code does not show the skill immediately, run:

```text
/reload-skills
```

Or restart Claude Code and check `/help`.

## Workflow modes

### Feature Mode

Eight stages: requirements → Designer design → Main Agent design approval → Developer implementation → Tester verification → independent Reviewer review → Developer fix/revalidation loop → Main Agent final acceptance.

### Debug Mode

Nine stages: User bug input → Investigator investigation → Designer root-cause analysis → Main Agent fix-plan review → User decision → Developer fix/build/approved flashing → User-approved Tester verification → independent Reviewer review → Main Agent summary and User-confirmed closure.

## Included agents in both language packages

- Investigator
- Designer
- Developer
- Tester
- Reviewer

All agents use `model: inherit` by default. You can change model settings per agent if desired.

## Safety and operating notes

- Check `git status` before editing and preserve existing user changes.
- The workflow is prompt-orchestrated; it is not an unbypassable CI/CD gate.
- Never claim a test, build, or flashing operation passed unless it was actually executed and verified.
- Do not guess device targets, flashing commands, or parameters.
- Obtain explicit User approval before repair in Debug Mode.
- Ask the User before Debug verification begins.
- Do not close a Debug issue until the User explicitly confirms closure.
- Do not merge, push, deploy, or release without explicit authorization.

## Version

**V1.0.0** — Unified bilingual release. The Chinese and English packages are language variants of the same release, not separate feature versions.


## 一键上传到 GitHub

本发行包附带 Windows 和 macOS/Linux 上传脚本：

- Windows：双击 `一键上传到GitHub.bat`
- macOS：双击 `一键上传到GitHub.command`
- Linux：运行 `bash upload-to-github.sh`

详细步骤见 [`GITHUB_PUBLISH.md`](GITHUB_PUBLISH.md)。请先在 GitHub 创建一个空仓库。
