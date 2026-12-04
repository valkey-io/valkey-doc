---
title: Migration to Valkey
description: Choose how to move to Valkey from a RESP-compatible server
---

This guide helps you to move to Valkey from a server that speaks the RESP protocol.
In this guide, that server is called the *source server*.
It covers standalone instances and clusters.

## What Valkey accepts

Valkey accepts the following:

* Clients: Valkey speaks RESP2 and RESP3. Client libraries that connect to the source server can connect to Valkey.
* Replication: Valkey can replicate from a source server that supports `PSYNC` or `SYNC` and sends a snapshot Valkey can read.
* Snapshot files: Valkey loads RDB files up to format version 11. With `rdb-version-check relaxed` (Valkey 8.1 and later), it can also load newer versions, depending on the data. See [Migration compatibility](migration-compatibility.md#load-a-snapshot-with-a-newer-format-version).
* Any RESP server: If none of the above applies, Valkey can still receive a copy of every key over RESP.
* Commands: Valkey has hash field expiration, conditional writes with `SET ... IFEQ` and `DELIFEQ`, and, in the `valkey/valkey-bundle` image, JSON, Bloom filter, and search modules. For commands your application calls that Valkey might not currently support, see [Command mapping](migration-command-mapping.md).

The examples in this guide were tested with Valkey 9.2.1.
For more information on installation, refer to the [Install Valkey](installation.md) documentation.

## Choose how to move

Answer the following three questions in order and stop at the first yes:

1. **Is the source server only a cache, with the data kept in another database?**
   Point your application at an empty Valkey server.
   It fills up again as the application reads data that is missing from the cache.
   Expect more cache misses, and more load on the other database, until Valkey has warmed up.
   You don't need the rest of this guide.

2. **Can you change the application to write to both servers?**
   [Write to both servers](#write-to-both-servers): new writes go to the source server and Valkey, and you switch reads to Valkey when it holds everything.
   This works with any source server.

3. **Otherwise, move the data.**
   Run the two checks below to find the method that works for your source server.

## Find the method for your source server

Run these checks against a test Valkey server, not your production target.
Run them in order: if the first check passes, skip the second.

1. **Replication:**
   On the test Valkey server, run `REPLICAOF <source-host> <source-port>`, wait a few seconds, then run `INFO REPLICATION`.
   The check passes if `master_link_status:up` appears and the key count matches the source server.
   Run `REPLICAOF NO ONE` when you're done.

2. **Snapshot:**
   Make the source server write a snapshot file in RDB format.
   Some servers write their own format by default; check the source server's documentation for how to write an RDB file.
   Copy the file to the data directory of a stopped test Valkey server and start that server.
   The check passes if the server starts and the key count matches.
   If it exits with `Can't handle RDB format version N`, try [relaxed loading](migration-compatibility.md#load-a-snapshot-with-a-newer-format-version) before you count the check as failed.
   Time this check: the time from writing the snapshot to Valkey accepting connections is close to the downtime of a snapshot copy.

If a check fails, the Valkey log says why; see [Errors that identify a method](migration-compatibility.md#errors-that-identify-a-method).

| Result | Use | Downtime | If that doesn't suit you |
|--------|-----|----------|--------------------------|
| Replication passes | [Replication](migration-standalone.md#replication), or for a cluster, [add Valkey nodes and fail over](migration-cluster.md#add-valkey-nodes-and-fail-over) | Seconds | [Snapshot copy](migration-standalone.md#snapshot-copy) |
| Only the snapshot passes | [Snapshot copy](migration-standalone.md#snapshot-copy) | As long as the snapshot check took | [Logical copy](migration-standalone.md#logical-copy) |
| Both fail | [Logical copy](migration-standalone.md#logical-copy), or for a cluster, [copy into a new Valkey cluster](migration-cluster.md#copy-into-a-new-valkey-cluster) | Grows with the size of the data | |

To move only some keys, use [`MIGRATE`](migration-standalone.md#migrate-specific-keys) if the replication check passed, or a logical copy otherwise.

## Migration steps

1. Choose the method, as described above.
2. [Check what the method needs](migration-compatibility.md#what-each-method-needs), and the [data types](migration-compatibility.md#data-types) and [modules](migration-compatibility.md#modules) you use.
3. [Prepare the source server](migration-verify.md#prepare-the-source-server): record the key count, types, and TTLs, and recreate configuration and ACL users on Valkey.
4. List the commands your application calls and check them against [Command mapping](migration-command-mapping.md).
5. Migrate the data: [standalone instance](migration-standalone.md) or [cluster](migration-cluster.md).
6. [Verify the data](migration-verify.md#verify-the-migrated-data), [switch clients](migration-verify.md#switch-clients-to-valkey), and keep a way to [roll back](migration-verify.md#roll-back).

## Write to both servers

This is an alternative for teams that can change their application code. New writes go to both servers while older keys are copied over, so it is not required to know whether Valkey can replicate from the source or load its snapshots.

1. Create the Valkey server and recreate the source server's configuration and ACL users on it.
2. Change the application so that every write, including deletes and expirations, goes to both servers.
   If a write fails on one server, the application must retry it or record it, or the two servers drift apart.
3. Copy the keys that existed before step 2.
   If every key has a TTL, you can wait for the old keys to expire instead.
   Otherwise, run a [logical copy](migration-standalone.md#logical-copy) while the application writes to both servers.
   A key that the application changes while the copy reads it can end up with the older value on Valkey, so run the copy when writes are few.
4. [Verify the data](migration-verify.md#verify-the-migrated-data).
5. Switch reads to Valkey, then stop writing to the source server.
