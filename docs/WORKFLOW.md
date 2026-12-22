# JulNow Workflow

Daily work and Git. First-time setup is in [SETUP.md](SETUP.md). Run commands in PowerShell 7.

## Part B: Daily work

**Start of day**

1. Open Docker Desktop, then start the database (in `D:\julnow\julnow-infra`): `docker compose up -d postgres`
2. Get the latest code of every repo (it switches to `main` and skips a repo that has uncommitted changes):

```powershell
D:\julnow\julnow-infra\scripts\pull-all.ps1
```

3. Start what you need: services ([SETUP.md](SETUP.md) A4), admin web (A5), app (A6).

**End of day:** push your work, stop the services (`Ctrl+C`), then `docker compose stop`.

| I want to... | Command (in `julnow-infra`) |
|---|---|
| Check the database | `docker compose ps` |
| Stop it (keep data) | `docker compose stop` |
| Open SQL | `docker compose exec postgres psql -U julnow -d julnow_auth` |
| Reset everything (**deletes all data**) | `docker compose down -v` |

### After a pull: do I need to do anything?

Your services and apps run on your laptop. Docker only runs the database, so there is no image to rebuild (no `--build`).

| What changed in the pull | What you do |
|---|---|
| Java code | Nothing. Restart the service (`bootRun` downloads new libraries by itself). |
| `package.json` (admin web) | `npm install` |
| `pubspec.yaml` (mobile) | `flutter pub get` |
| A new Flyway migration (`db/migration/V...`) | Nothing. It runs when the service starts. |
| `.env.example` (admin web) | Compare it with your `.env.local`. Git does not update `.env.local`. Then restart `npm run dev`. |
| `docker-compose.yml` | `docker compose up -d postgres` (Docker makes the container again, your data stays). |
| `postgres/init/` (a new database) | `docker compose down -v`, then `docker compose up -d postgres`. **Deletes all your local data.** The init files run only when the database is first created. |
| A service stops with a Flyway "checksum" or "validate failed" error | Same reset as the line above. It only touches your laptop. |

## Part C: Git workflow

```
main → pull → new branch → code → commit → push → PR → review → squash merge → delete branch
```

**1 task = 1 branch = 1 PR.** Keep PRs small (1 to 2 days of work). Never push to `main`.

### C1. Start a task

```powershell
git checkout main
git pull
git checkout -b feature/<task-name>
```

Prefixes: `feature/` new feature, `fix/` bug, `docs/` docs only. Never reuse a name that was already merged.
Backend task? Read [MYBATIS.md](MYBATIS.md) "Start here" and [RULES.md](RULES.md) D6 first.

### C2. Save your work

Check the branch first. **It must not be `main`.**

```powershell
git branch --show-current
git add .
git status --short
git commit -m "[T12] Add register API"
git push -u origin feature/<task-name>
```

- Message format: `[Task ID] What you did`.
- `git status --short` must show only your own files. No `build/`, `.gradle/`, `.idea/`, `node_modules/`, `.env`. A wrong file is staged? `git restore --staged <file>`.
- After the first push, just `git push`. Commit small, push at least once a day.

### C3. Open a Pull Request

Bring the newest `main` into your branch (do this also when a teammate merges something you need):

```powershell
git pull origin main
```

Then open the PR:

```powershell
gh pr create --base main --head feature/<task-name> --title "[T12] Add register API" --body "What changed and how to test"
```

Write your own title and body about what you really changed. Post the link in the Telegram group.

Before you open it:
- [ ] It runs on your laptop without errors and the tests pass
- [ ] The newest `main` is merged in
- [ ] No merged migration file was changed ([RULES.md](RULES.md) D2)
- [ ] No passwords or `.env`
- [ ] API changed: Postman collection updated

### C4. Review and merge

**Reviewer** (a different pair, never your own PR):
1. Open the PR, **Files changed**, comment where unclear.
2. **Review changes → Approve → Submit review.**
3. After 1 approval: **Squash and merge**.

**Author**, after the merge:

```powershell
git checkout main
git pull --prune
git branch -D feature/<task-name>
```

`-D` (capital) because a squash merge makes a new commit, so Git cannot tell the branch was merged.

### C5. Conflict

Two people changed the same lines. Open the file, find `<<<<<<<` and `>>>>>>>`, choose **Accept Current**, **Incoming** or **Both**, save, then `git add .` and `git commit`. Not sure which to keep? Ask your pair or the leader first.

### C6. Team rules

1. Never push to `main` (it is protected).
2. Tell the group before editing shared files: `application.yaml`, `build.gradle`, `pubspec.yaml`, `docker-compose.yml`.
3. Before adding a Flyway migration, pull `main` and check the last `V` number of that service. Tell the group the number you take: two files with the same number stop the service.
4. Never commit `.env`, passwords or build folders.
5. After merging something important, tell the group: "Merged X, please pull".

### Git problems

| Problem | Fix |
|---|---|
| `git branch -d` says "not fully merged" | Use `git branch -D` after a squash merge (C4). |
| `gh pr create`: "you must first push the current branch" | Add `--head <branch-name>`. |
| `git push` is rejected ("fetch first") | `git pull`, then `git push` again. |
| You changed files but you are on `main` (not committed yet) | `git checkout -b feature/<task-name>`: your changes move with you. |
| You committed on `main` by mistake | Don't push. Ask the leader. |
| `pull-all.ps1` skipped a repo | It has uncommitted changes. Commit them (or ask the leader), then run it again. |
