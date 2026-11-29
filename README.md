# SystemPrototype
We work with a lot of cloud components and variety of protocols on a daily basis. But do we really understand what it takes to implement these? This repo is an attempt to demystify large concepts into their core via an example-driven approach.

## Folder naming
Each topic lives in its own top-level folder named `NN_PascalCase`, numbered in order from `01` with no gaps or duplicates. The project file drops the number, and every project is listed in `SystemPrototype.sln`:

```
01_QueryDBShard/QueryDBShard.csproj
02_Polling/Polling.csproj
```

A GitHub Action checks these rules. To run the same check locally (it reads files tracked by git, so `git add` new ones first):

```bash
bash .github/scripts/check-structure.sh
```

## 01_QueryDBShard
The `QueryDBShard` program demonstrates how to manage database connections across multiple shards. It uses a static mapping of user IDs to shard connection strings to prototype how to query data sharded across different DBs. 

### How to Populate the Database
Before running the `QueryDBShard` program, you need to populate the `posts` table in the `baishali_test` database. You can do this by executing the `populate_posts.sh` script provided in the `preReq` directory. 

To populate the database, follow these steps:
1. Ensure you have MySQL installed and running.
2. Update the `DB_PASS` variable in the `populate_posts.sh` script with your MySQL root password if necessary.
3. Run the script using the following command:
   ```bash
   bash 01_QueryDBShard/preReq/populate_posts.sh
   ```

This will create the `posts` table and insert sample data for 10 users, allowing you to test the `QueryDBShard` functionality.
