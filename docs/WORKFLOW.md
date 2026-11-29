# JulNow Workflow

Daily work and Git. First-time setup is in [SETUP.md](SETUP.md). Run commands in PowerShell 7.

## Part B: Daily work

1. Open Docker Desktop and start the database: `docker compose up -d postgres` (in `D:\julnow\julnow-infra`).
2. Pull the latest code of every repo. It switches each repo to `main` and skips any repo with uncommitted changes:

```powershell
D:\julnow\julnow-infra\scripts\pull-all.ps1
```

3. Start what you need: services ([SETUP.md](SETUP.md) A4), admin web (A5), app (A6).
4. Do your task on a branch (Part C). Never push to `main`.
5. End of day: push your work, stop the services (`Ctrl+C`), `docker compose stop`.

| I want to... | Command (in `julnow-infra`) |
|---|---|
| Check the database | `docker compose ps` |
| Stop it (keep data) | `docker compose stop` |
| Open SQL | `docker compose exec postgres psql -U julnow -d julnow_auth` |
| Reset everything (deletes all data) | `docker compose down -v` |

## Part C: Git workflow

```
main → pull → new branch → code → commit → push → PR → review → squash merge → delete branch
```

**1 task = 1 branch = 1 PR.** Keep PRs small (1 to 2 days). Pull often.

### C1. Start a task

```powershell
git checkout main
git pull
git checkout -b feature/<task-name>
```

Prefixes: `feature/` (new feature), `fix/` (bug), `docs/` (docs only). Never reuse a name that was already merged.

### C2. Save your work

**Check the branch before every commit. It must not be `main`:**

```powershell
git branch --show-current
git add .
git status --short
git commit -m "[T12] Add register API"
git push -u origin feature/<task-name>
```

- Message format: `[Task ID] What you did`.
- In `git status --short` only your own files should show: no `build/`, `.gradle/`, `.idea/`, `node_modules/`, `.env`.
- After the first push, just `git push`. Commit small, push at least once a day.

### C3. Open a Pull Request

First bring in new `main` code (do this also whenever a teammate merges something you need):

```powershell
git checkout main
git pull
git checkout feature/<task-name>
git merge main
```

```powershell
gh pr create --base main --head feature/<task-name> --title "[T12] Add register API" --body "What changed and how to test"
```

Write your own title and body: they must describe what you really changed. Post the link in the Telegram group.

Before you open it:
- [ ] It runs on your laptop without errors
- [ ] Latest `main` is merged in
- [ ] No merged migration file was changed ([RULES.md](RULES.md) D2)
- [ ] No passwords or `.env`

### C4. Review and merge

1. Open the PR, **Files changed**, comment where unclear.
2. **Review changes → Approve → Submit review.** You cannot approve your own PR. A pair's PR is reviewed by a different pair.
3. After 1 approval: **Squash and merge**.

Then on your laptop:

```powershell
git checkout main
git pull
git branch -D feature/<task-name>
git fetch --prune
```

`-D` (capital) because a squash merge makes a new commit, so Git cannot tell the branch was merged.

### C5. Conflict

Two people changed the same lines. Open the file, find `<<<<<<<` and `>>>>>>>`, choose **Accept Current**, **Incoming** or **Both**, save, then `git add .` and `git commit`. Not sure which to keep? Ask your pair or the leader first.

### C6. Team rules

1. Never push to `main` (it is protected).
2. Tell the group before editing shared files: `application.yaml`, `build.gradle`, `pubspec.yaml`, `docker-compose.yml`.
3. Never commit `.env`, passwords or build folders.
4. After merging something important, tell the group: "Merged X, please pull".

### Git problems

| Problem | Fix |
|---|---|
| `git branch -d` says "not fully merged" | Use `git branch -D` after a squash merge (C4). |
| `gh pr create`: "you must first push the current branch" | Add `--head <branch-name>`. |
| You committed on `main` by mistake | Don't push. Ask the leader. |
