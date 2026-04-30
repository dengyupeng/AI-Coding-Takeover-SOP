# First Readme

Read this file first if you want the shortest path to project takeover.

## Default Rule

Use `start-takeover.ps1` or `start-takeover.sh` as the default operator entrypoint.

Shortest forms:

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

It is the real one-command bridge:

```text
start-takeover
  -> new-takeover-config
  -> takeover.config.json
  -> takeover.ps1
  -> TAKEOVER_SETUP.md
```

If you do not pass parameters, it runs as a small interactive wizard.

## Where To Put The SOP Package

| Scenario | Put `AI-Coding-Takeover-SOP/` here | Run command here |
| --- | --- | --- |
| Single project from one workspace | workspace root | workspace root |
| Package copied into one project | project root | project root |
| Multi-project workspace | workspace root | workspace root |
| Mixed workspace with several target projects | workspace root | workspace root |

Rule:

- Put the package at the highest directory that manages the target project or projects.
- Run the command from the same directory that should own `takeover.config.json`.

## One-Command Takeover By Scenario

### 1. Existing Project

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./your-project
```

### 2. New Project

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P new -T E:\2026\Code\new-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P new -T ./new-project
```

### 3. Source-Docs-Driven Project

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P docs -T E:\2026\Code\your-project -D E:\2026\Docs\your-project
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P docs -T ./your-project -D ./docs-source
```

### 4. Project-Local Package

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T .
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T .
```

### 5. Mixed Workspace With Multiple Targets

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\api
.\AI-Coding-Takeover-SOP\start-takeover.ps1 -P existing -T E:\2026\Code\web
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./api
bash ./AI-Coding-Takeover-SOP/start-takeover.sh -P existing -T ./web
```

## Interactive Wizard

```powershell
.\AI-Coding-Takeover-SOP\start-takeover.ps1
```

```bash
bash ./AI-Coding-Takeover-SOP/start-takeover.sh
```

The wizard asks only:

1. scenario
2. target project path
3. source docs path, only for `source_docs_project`

Git and bootstrap options stay on defaults unless you use advanced commands.

## Advanced Commands

These are still useful, but they are no longer the default operator path:

- `new-takeover-config.ps1`: generate config only
- `takeover.ps1`: execute takeover from an existing config
- `templates/takeover.config.example.json`: hand-edit from scratch
- `scripts/init-agent-project.ps1`: low-level project initialization only

Use them only when you intentionally want a split or automated workflow.
