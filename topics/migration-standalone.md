---
title: Migrate a standalone instance
description: Migrate a standalone server to Valkey by copying a snapshot, using replication, or moving specific keys
---
 
> NOTE: The examples on this page use Redis OSS 7.2 as the source server. The steps apply to any source server that meets the requirements in [Migration compatibility](migration-compatibility.md).

To migrate a standalone Redis server to Valkey, you have the following options:

* [Physical migration](#physical-migration) by copying the most recent on-disk snapshot from the Redis server to Valkey and starting Valkey server with it
* [Setting up replication](#replication) between Redis and Valkey 
* [Migrating specific keys](#migrate-specific-keys)

The example migration steps are provided for Redis 7.2.5 and Valkey version 7.2.6.

<!--- TODO: split and add migration.md's original Redis migration into this, currently testing.--->