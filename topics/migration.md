---
title: Migration to Valkey
description: How to migrate from Redis and other RESP-compatible servers to Valkey
---
 
This guide describes how to migrate data from a RESP-compatible server to Valkey.
You will learn how to migrate a standalone instance and a cluster.

The examples in this guide use Redis OSS 7.2 as the source server, deployed in Docker.
The same steps apply to other source servers and deployments, as long as the source meets the requirements in [Migration compatibility](migration-compatibility.md).
Which methods you can use depends on the source server's data format and replication protocol, not only on RESP support.
Refer to [install Valkey](installation.md) for installation options.

## Why to migrate to Valkey?

Valkey is a vendor-neutral, open-source continuation of Redis OSS.
It keeps compatibility with Redis OSS 7.2 and earlier versions while adding Valkey-specific features and improvements in later releases.

See the latest release in the [downloads page](https://valkey.io/download/).

## Migration guide

<!-- TODO: I should add a decision table here, maybe source server x downtime tolerance x topology -> method? 
User path: compatibility, prep verify and cut over, then actually migrate single/cluster, then command mapping
-->

* [Migration compatibility](migration-compatibility.md): Check whether your source server can be migrated to Valkey.
* [Prepare, verify, and cut over](migration-verify.md): Inventory the source, verify the migrated data, switch clients, and roll back.
* [Migrate a standalone instance](migration-standalone.md): Copy a snapshot, set up replication, or move specific keys.
* [Migrate a cluster](migration-cluster.md): Add Valkey nodes to an existing cluster and promote them.
* [Command mapping](migration-command-mapping.md): Map commands from other servers to their Valkey equivalents.
