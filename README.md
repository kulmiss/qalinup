# QalinUp (Ilays)

A study app: flashcard sets, study games, leaderboards, a social feed, and a paid "Plus" plan.

This one repo holds everything:

| Folder | What it is | Built with |
|---|---|---|
| [`app/`](app) | The phone app (Android, package `com.kulmis.ilays`) | Flutter / Dart |
| [`backend/`](backend) | The server: API for the app, admin panel, web pages, payments, push | Laravel 12 + Nova 5 (PHP 8.4, MySQL) |
| [`docs/`](docs) | How it works, how to run it, how to deploy it, decisions, reports | Markdown |

Live: **https://ilays.kulmiss.com** (API at `/api/v1`, admin at `/admin`).

## Start here

- [Overview: how the parts fit together](docs/overview.md)
- [Run it on your PC](docs/setup.md)
- [Deploy the backend and release the app](docs/deploy.md)
- [Decisions (why things work the way they do)](docs/decisions.md)
- [Known issues and open questions](docs/known-issues.md)
- [Reports](docs/reports) (reviews and bug hunts)

## Rules for this repo

1. **`main` is the trusted copy.** What's on `main` is what runs live (backend) or what's released (app).
2. **Work on a branch, open a pull request, merge with "Create a merge commit".**
3. **Never edit code on the server.** Change it here, then deploy.
4. **Never commit secrets**: the backend `.env`, signing keys, `key.properties`, database dumps.
5. **Don't break the app versions on people's phones:** API fields and URLs may be added, never renamed or removed.
6. Every pull request runs the checks in `.github/workflows` (backend tests on SQLite + MySQL, app analyze + tests).

## History

This repo joins two older repos, with their full history kept:

- `kulmiss/ilays` → `backend/`
- `kulmiss/ilays_flutter` → `app/`

`git log --follow <file>` still shows a file's history from before the move.
