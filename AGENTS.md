# Agent guide

How to build, test and deploy this repo. It holds small C# console apps, each showing how one system design concept works. They target .NET 8, use the `MySql.Data` package and connect to a local MySQL server. Keep each example small and easy to follow.

Run every command from the repo root.

## Project map

| Path | What it is |
| --- | --- |
| `01_QueryDBShard/` | Picks a database connection by user ID to simulate sharding |
| `01_QueryDBShard/preReq/populate_posts.sh` | Creates the database and adds sample posts |
| `02_Polling/` | Simulates long polling. `PollServer`, for short polling, isn't called at the moment |
| `SystemPrototype.sln` | Lists every project |
| `.github/scripts/check-structure.sh` | Checks folder and project names |
| `.github/workflows/check-structure.yml` | Runs that check on GitHub |

## Build

You need the .NET 8 SDK. Building doesn't need MySQL.

```bash
dotnet build SystemPrototype.sln
```

This also restores NuGet packages. To build one project:

```bash
dotnet build 02_Polling/Polling.csproj
```

The build must finish with 0 errors. A full rebuild (`--no-incremental`) currently gives four warnings, all in `02_Polling`: CS4014, CS8603 and two CS8604. Don't add new ones. The `Task.Run` behind CS4014 is meant to run in the background while the long poll waits, so don't `await` it there.

## Test

There are no automated tests. **`dotnet test` exits with code 0 without running any, so never report that as tests passing.**

Before you finish a change:

1. Build the solution.
2. Run the naming check. It only sees files git tracks, so `git add` new files first:

   ```bash
   bash .github/scripts/check-structure.sh
   ```

3. If you changed how a program behaves, run it by hand (below). If you can't, say so.

If you add a test project, the naming check applies to it too. Agree where it goes with the owner first. Then update this section and add a CI step that runs the tests.

### Run the programs

**These programs change data in MySQL. Ask the owner before running them or the setup script, and only use a local development database.**

Both programs connect to `baishali_test` on `localhost:3306` as `root`, with no password. These settings are in each `Program.cs`. If your setup needs a password, don't commit it.

The setup script needs the `mysql` command-line client, which may use its own connection settings. Make sure it connects to the same server. The script doesn't use `DB_PASS`: that line is commented out, and the `mysql` commands don't pass a password.

Run the script once, before either program. It creates the `baishali_test` database, which both need, and the `posts` table. **Each run adds 10 more posts.** It doesn't stop on errors and can print its success message even if a command failed, so check the output.

```bash
bash 01_QueryDBShard/preReq/populate_posts.sh
```

**QueryDBShard** only reads data, and doesn't ask for input:

```bash
dotnet run --project 01_QueryDBShard/QueryDBShard.csproj
```

- It looks up posts with IDs 1 and 5. The query matches `posts.id`, not `user_id`.
- It should use connection index 0 for ID 1 and index 1 for ID 5. If those posts exist, it prints their content.
- All connections go to the same database. The index is `(userId - 1) % 3`. `userShardMap` is only used to open connections, not to choose one.
- Query results (`reader`) aren't closed, so a second query on the same connection will fail.

**Polling** changes data and asks for a server ID:

```bash
dotnet run --project 02_Polling/Polling.csproj
```

- It creates the `server_status` table if needed, and adds any missing rows for IDs 1–4.
- **Use an ID from 1 to 4.** Other IDs can crash it, because the code doesn't handle a missing row.
- To see it wait, choose a row whose status is `Created`. If the rows were just created, use ID 3. It checks every 0.5 seconds, and a background task changes the status after about 5 seconds. The program then sets it back to `Created`.
- With any other status, the poll ends straight away. The program still sets that row to `Created`, so the same ID should wait on the next run.
- The "New Status" message prints the status it was comparing against (`Created`), not the new one.
- `02_Polling/README.md` is out of date: it describes short polling every 5 seconds. Follow the code instead.

## Continuous integration (CI)

`check-structure.yml` runs on pull requests and pushes to `main`. It **only checks names**. It doesn't build the code, run programs or deploy, so a passing check doesn't mean the code compiles. Always build locally too.

## Deploy

**This repo isn't deployed anywhere.** The programs only run locally. There's no hosting, container, package publishing, release process or deploy workflow, and merging to `main` only runs the naming check.

Don't add or run any deployment or publishing steps unless the owner asks. If deployment is added, update this section with the target, trigger, required secret names (never their values), how to check it worked and how to roll back.

## Add an example

1. Use the next number and a PascalCase name, such as `03_Caching/Caching.csproj`. Numbers can't be skipped or reused. The naming check treats every top-level folder as an example, except dot-folders such as `.github`, so a folder like `docs/` would fail.
2. Create the project:

   ```bash
   dotnet new console --framework net8.0 --name Caching --output 03_Caching
   ```

3. Add it to the solution. `--in-root` stops `dotnet` creating an extra solution folder:

   ```bash
   dotnet sln SystemPrototype.sln add --in-root 03_Caching/Caching.csproj
   ```

4. Add it to `README.md`, with any setup steps, and to the project map above.
5. Follow the steps in [Test](#test).

## Working rules

- Work on a branch and open a pull request into `main`. The owner reviews and merges it.
- Only commit, push or open a pull request when the owner asks.
- Never commit passwords or other secrets. Don't commit `bin/` or `obj/` either (git ignores both).
- In your summary, say what you ran, what happened and what you couldn't check.
- If you change how the repo is built, tested or deployed, update this file in the same pull request.
