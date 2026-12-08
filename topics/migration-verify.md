---
title: Verify, switch clients, and roll back
description: Verify the migrated data, switch clients to Valkey, and roll back if needed
---

After the data is on Valkey, check that it matches the source server, then switch clients.

## Verify the migrated data

1. Count keys on Valkey the same way you counted them when you [prepared the source server](migration-prepare.md), and compare.
   If Valkey has fewer keys, list the missing ones:

   ```
   $ valkey-cli -h <source-host> -p <source-port> --scan | sort > source-keys.txt
   $ valkey-cli -h <valkey-host> -p <valkey-port> --scan | sort > valkey-keys.txt
   $ comm -23 source-keys.txt valkey-keys.txt
   ```

2. Read the sample keys you saved in step 7 of [Prepare the source server](migration-prepare.md) on Valkey, and compare the values.
   Set members are unordered, so compare them sorted.
3. Check that sample keys with a TTL still have one: `PTTL <key>` on Valkey should return a value close to the source.
4. If the source stored HyperLogLogs, run `PFCOUNT` on one of them on Valkey.
   An error means the values aren't portable; see [Data types](migration-compatibility.md#data-types).
5. If you used replication, run `INFO REPLICATION` on Valkey and check `master_link_status:up` before you switch clients.

## Switch clients to Valkey

How you switch depends on the method.

**Replication.** Valkey keeps receiving writes until you switch, so the data loss window is the time between pausing writes and promoting Valkey:

1. Stop writes on the source server.
   Stop writing clients, or block them with `CLIENT PAUSE <milliseconds> WRITE` if the source server supports it.
2. Compare replication offsets.
   `master_repl_offset` in `INFO REPLICATION` on the source server must equal `slave_repl_offset` on Valkey.
3. Promote Valkey: `REPLICAOF NO ONE` for a standalone server, or `CLUSTER FAILOVER` on each Valkey replica in a cluster.
4. Point clients at Valkey.

**Snapshot copy and logical copy.** Writes made to the source server after the snapshot or during the copy aren't on Valkey.
Stop writes before you take the snapshot or start the copy, and keep them stopped until clients point at Valkey.

## Roll back

Keep the source server running, unchanged, until you have confirmed that Valkey serves your application correctly.
If you need to go back:

1. Stop writes to Valkey.
2. Point clients back at the source server.

Writes made to Valkey after the switch aren't on the source server.
To keep them, copy them back with a [logical copy](migration-standalone.md#logical-copy) before you point clients back.
Valkey can't replicate to most source servers, and Valkey snapshots might not load on them.
