# JulNow agent rules

Read julnow-infra/docs/STATE.md first, and update it at the end of every session.

For every AI agent that works in a JulNow repo, on any laptop. The 7 repos are in one folder ([SETUP.md](docs/SETUP.md)).
Read [RULES.md](docs/RULES.md) and [WORKFLOW.md](docs/WORKFLOW.md) first. Follow the existing structure of the repo you are in. Copy the closest existing feature before creating a new pattern.

The API contract is `julnow-admin-web/docs/api-contract.md`. If the code and the contract disagree, ask.

## Code style (always)
- Code must look like a person wrote it. No generated-looking boilerplate, no banner comments, no emojis.
- Comment only the main parts, in simple words (one short line).
- Same names, layers, error format and folders as the existing code.
- No new library or container without Sopheak's OK.
- Spring: controller, service, MyBatis mapper; every schema change is a new Flyway migration; never edit an old one. Flutter: data/ and presentation/, texts in l10n (Khmer and English). React: existing components and tokens.

## One task = one plan = one branch = one PR
1. Read the plan of the task: `.claude/plans/<ID>.md` in the folder that holds the repos. It is local, not in Git. If there is none, write a short one and get it approved. No code before that.
2. Branch feature/<ID>-<short-name>.
3. Code, then tests. For every API, update the Postman collection in julnow-infra.
4. Commit small, tick the checklist, write NEXT STEP in the plan, push the branch often.
5. Open the PR, then follow Git rules.

## Git rules
- Agents may create, commit and push feature/*, fix/*, docs/* and chore/* branches. Never push to main, never force push.
- No other git commands that change anything (no reset, no stash). Read-only git is fine.
- Commit format "[T##] What you did". Commits use the git config of the laptop's owner as author, with no Co-Authored-By line and no mention of an AI tool in commits or PRs.

### Merge
- A member's PR needs a normal approval from another person on GitHub (WORKFLOW.md C4). An agent never approves a PR, never merges a member's PR and never uses --admin on it.
- Only for tasks assigned to Sopheak: Sopheak's Claude Code may merge when the plan is approved and its checklist is done, the tests pass, and the review ends with "OK to commit". Command: `gh pr merge --squash --delete-branch --admin`. The --admin flag is for these PRs only.
- After a merge: switch to main, pull, delete the local branch.

## Contract and design first
- Backend: write or update the contract before the code, in its own PR.
- Mobile and admin web: read the contract and open the Figma screen before writing UI. If something is not in Figma or not in the contract, stop and ask.
- Do not edit another repo than the one of your task. Only the contract file and `julnow-infra/docs/STATE.md` are exceptions.

## Hand-off
Keep STATUS, checklist and NEXT STEP in the plan current so any agent can continue. When quota is nearly out, stop at a clean point, commit, push, update NEXT STEP.

## Do not
- Touch another person's or agent's branch, or a Flyway version not reserved for your task.
- Auth, security, money and database migrations: only with Sopheak's approval, written with a strong model (Opus) and reviewed by a fresh one.

## When you review
- The reviewer is a separate fresh agent (new context). It only gets the diff, the plan and the rules. It does not replace the approval of a person on a member's PR.
- Do NOT edit, create or delete any file. Do NOT run commands that change anything (no git add/commit/push/switch/reset/stash, no gradlew bootRun, no docker, no npm install). Reading files is fine.
- Check: does it do exactly the current part of the plan? Does it match the contract (paths, JSON names, error codes, status codes)? Bugs, null cases, transactions, security (secrets, SQL injection: MyBatis must use #{} never ${}, missing role/permission checks, data in error bodies or logs), Flyway (never edit a merged migration), tests, stray files.
- Style: code must look like a person on the team wrote it, short simple comments only on main parts, same structure and naming as the existing code, no new library.
- Answer in short English, in this order: MUST FIX (file:line, why), SHOULD FIX, OK. If nothing must be fixed, end with "OK to commit"; if not, end with the list of problems.

## Never
- Never read or search outside the folder that holds the JulNow repos.
- Never show or copy secrets (.env, .env.local, passwords, JWT secrets).
- Postgres in Docker is shared: never stop it.
