---
title: Migrate a standalone instance
description: Migrate a standalone server to Valkey with replication, a snapshot copy, MIGRATE, or a logical copy
---

This page describes four ways to migrate a standalone source server to Valkey.
To find out which ones your source server supports, see [Migration to Valkey](migration.md#find-the-method-for-your-source-server).

* [Replication](#replication): Valkey replicates from the source server, then you promote it. Downtime of seconds.
* [Snapshot copy](#snapshot-copy): copy a snapshot file from the source server and start Valkey with it.
* [Migrate specific keys](#migrate-specific-keys): move selected keys with `MIGRATE`.
* [Logical copy](#logical-copy): read every key over RESP and write it to Valkey. Works with any source server.

The examples were tested with Valkey 9.2.1.
Replace `source`, `valkey`, the ports, and the paths with your own values.
All commands use `valkey-cli`, which connects to any RESP server.

Before you start:

1. Check [what your method needs](migration-compatibility.md#what-each-method-needs).
2. [Prepare the source server](migration-prepare.md).

## Replication

Valkey connects to the source server as a replica, receives a full copy of the data, and then receives every write as it happens.
You switch clients after Valkey has caught up.

1. Make sure Valkey can reach the source server.
   If the source server requires a password, set it on Valkey first: `CONFIG SET masterauth <password>`, and `CONFIG SET masteruser <user>` if it uses ACL users.

2. On Valkey, start replicating from the source server:

   ```
   $ valkey-cli -h valkey -p 6379
   valkey:6379> REPLICAOF source 6379
   OK
   ```

3. Check the replication status:

   ```
   valkey:6379> INFO REPLICATION
   # Replication
   role:slave
   master_host:source
   master_port:6379
   master_link_status:up
   ...
   ```

   `master_link_status:up` means the initial copy has finished and Valkey is receiving writes.
   If it stays `down`, read the Valkey log; [Errors that identify a method](migration-compatibility.md#errors-that-identify-a-method) lists the errors you might see.

4. Compare key counts on both servers, as described in [Verify the migrated data](migration-verify.md#verify-the-migrated-data).

5. Stop writes on the source server, and wait until the replication offsets match:
   `master_repl_offset` on the source server must equal `slave_repl_offset` on Valkey.

6. Promote Valkey:

   ```
   valkey:6379> REPLICAOF NO ONE
   OK
   ```

   `INFO REPLICATION` now shows `role:master` and `connected_slaves:0`.

7. Point clients at Valkey. Keep the source server running until you no longer need to [roll back](migration-verify.md#roll-back).

> NOTE: The words "master" and "slave" in `INFO` output are kept for backward compatibility. The Valkey project otherwise uses "primary" and "replica".

## Snapshot copy

The source server writes its data to a snapshot file, and Valkey loads the file when it starts.
Writes made to the source server after the snapshot aren't copied, so writes stay stopped from step 2 until clients point at Valkey.

1. Find where the source server writes its snapshot:

   ```
   $ valkey-cli -h source -p 6379 CONFIG GET dir dbfilename
   1) "dir"
   2) "/data"
   3) "dbfilename"
   4) "dump.rdb"
   ```

   If the source server doesn't support `CONFIG GET`, or writes snapshots in its own format by default, check its documentation for how to write an RDB file.

2. Stop writes on the source server.

3. Write the snapshot:

   ```
   $ valkey-cli -h source -p 6379 SAVE
   OK
   ```

   `SAVE` blocks the source server until the file is written.
   On a large dataset, use `BGSAVE` instead and wait until `LASTSAVE` returns a newer time.

4. Copy the file to the Valkey data directory, and name it as Valkey's `dbfilename` setting expects (`dump.rdb` by default):

   ```
   $ scp source:/data/dump.rdb /var/lib/valkey/dump.rdb
   ```

   Keep a second copy of the file in case you need to start over.

5. Start Valkey with AOF turned off:

   ```
   $ valkey-server --dir /var/lib/valkey --appendonly no
   ```

   > NOTE: If `appendonly` is `yes` when Valkey starts, Valkey ignores the snapshot, starts empty, and writes an empty AOF. Turn AOF on after the data is loaded, with `CONFIG SET appendonly yes`.

6. Check that Valkey loaded the file. If it exited, read its log: an error such as `Can't handle RDB format version N` is described in [Migration compatibility](migration-compatibility.md#errors-that-identify-a-method).

   ```
   $ valkey-cli -h valkey -p 6379 DBSIZE
   (integer) 212
   ```

7. [Verify the data](migration-verify.md#verify-the-migrated-data), then point clients at Valkey.

## Migrate specific keys

[MIGRATE](../commands/migrate.md) moves one or more keys from the source server to Valkey.
The source server serializes each key with `DUMP` and sends it to Valkey, which restores it with its TTL.
Use it to move a few keys; for a full dataset, use one of the other methods.

1. Check the keys on the source server:

   ```
   $ valkey-cli -h source -p 6379
   source:6379> GET greeting
   "Hello Valkey"
   source:6379> HGETALL user:1
   1) "name"
   2) "Alice"
   3) "country"
   4) "Brazil"
   ```

2. On the source server, run `MIGRATE` with Valkey's host and port:

   ```
   source:6379> MIGRATE valkey 6379 "" 0 5000 COPY REPLACE KEYS greeting user:1 session:1
   OK
   ```

   where:

   * `""`: an empty key name, because the keys follow `KEYS`. To move one key, put its name here and leave out `KEYS`.
   * `0`: the database number on Valkey.
   * `5000`: the timeout in milliseconds.
   * `COPY`: keep the keys on the source server.
   * `REPLACE`: overwrite keys that already exist on Valkey.
   * `KEYS`: the keys to move.

   If Valkey requires a password, add `AUTH <password>` or `AUTH2 <user> <password>` before `KEYS`.

3. Check the keys on Valkey. Keys with a TTL keep it:

   ```
   $ valkey-cli -h valkey -p 6379
   valkey:6379> GET greeting
   "Hello Valkey"
   valkey:6379> TTL session:1
   (integer) 3594
   ```

## Logical copy

A logical copy reads each key from the source server over RESP and writes it to Valkey.
It needs no replication support and no shared file format, so it works with every source server.
It is a point-in-time copy: stop writes on the source server before you start, and keep them stopped until clients point at Valkey.

The following script does a logical copy.
It needs Python 3 and the `valkey` client library (`pip install valkey`).
It walks the keyspace with `SCAN`, reads each key with the command for its type, writes it to Valkey with its TTL, and reports the keys it skipped.
It handles the `TYPE` replies described in [Data types](migration-compatibility.md#data-types).

```python
import sys
import valkey

src = valkey.Valkey(host=sys.argv[1], port=int(sys.argv[2]))
dst = valkey.Valkey(host=sys.argv[3], port=int(sys.argv[4]))
copied, skipped = 0, []

def write(p, key, kind):
    if kind == "string":
        p.set(key, src.get(key))
    elif kind == "hash":
        p.hset(key, mapping=src.hgetall(key))
    elif kind == "list":
        p.rpush(key, *src.lrange(key, 0, -1))
    elif kind == "set":
        p.sadd(key, *src.smembers(key))
    elif kind == "zset":
        p.zadd(key, dict(src.zrange(key, 0, -1, withscores=True)))
    elif kind == "stream":
        for entry_id, fields in src.xrange(key):
            p.xadd(key, fields, id=entry_id)
    else:
        raise ValueError("unsupported type")

for key in src.scan_iter(count=1000):
    kind = src.type(key).decode()
    if kind == "bitmap":
        kind = "string"
    elif kind == "none" and src.exists(key):
        kind = "stream"
    p = dst.pipeline()
    p.delete(key)
    try:
        write(p, key, kind)
    except (ValueError, valkey.ResponseError) as e:
        skipped.append((key, kind, e))
        continue
    ttl = src.pttl(key)
    if ttl > 0:
        p.pexpire(key, ttl)
    p.execute()
    copied += 1

print(f"copied {copied} keys, skipped {len(skipped)}")
for key, kind, e in skipped:
    print(f"  skipped {key.decode()} (type {kind}): {e}")
```

The script copies database 0 and connects without a password.
For other databases or for authentication, add `db=`, `username=`, and `password=` to the two `valkey.Valkey(...)` calls.

To migrate with a logical copy:

1. Stop writes on the source server.
2. Record the key count with `SCAN`, as described in [Prepare the source server](migration-prepare.md).
3. Run the copy, with the source server first and Valkey second:

   ```
   $ python3 valkey_copy.py source 6379 valkey 6379
   copied 211 keys, skipped 1
     skipped lab:hll (type hyperloglog): unsupported type
   ```

4. Check the skipped keys, and copy them another way or decide to leave them.
5. [Verify the data](migration-verify.md#verify-the-migrated-data). Check HyperLogLogs with `PFCOUNT`.
6. Point clients at Valkey.

The script copies one key at a time, so it suits datasets that copy within the downtime you can accept.
Run it once against a test Valkey server to measure how long it takes.

Next: [Verify the data, switch clients, and roll back](migration-verify.md).
