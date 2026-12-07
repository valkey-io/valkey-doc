---
title: Administration
description: Advice for configuring and managing Valkey in production
---

## Valkey administration tips

### Linux

* Deploy Valkey using the Linux operating system.
  Valkey is also regularly tested on macOS and FreeBSD, and from time to time on other OpenBSD, NetBSD, DragonFlyBSD and Solaris-derived systems.
  However, Linux is where most of the stress testing is performed, and where most production deployments are run.
  For installation steps, see the [Installation guide](installation.md).

* Disable Transparent Huge Pages and set `vm.overcommit_memory = 1`. See [Recommended Linux settings](installation.md#recommended-linux-settings).

### Memory

* Ensure that swap is enabled and that your swap file size is equal to amount of memory on your system. If Linux does not have swap set up, and your Valkey instance accidentally consumes too much memory, Valkey can crash when it is out of memory, or the Linux kernel OOM killer can kill the Valkey process. When swapping is enabled, you can detect latency spikes and act on them.

* Set an explicit `maxmemory` option limit in your instance to make sure that it will report errors instead of failing when the system memory limit is near to be reached. Note that `maxmemory` should be set by calculating the overhead for Valkey, other than data, and the fragmentation overhead. So if you think you have 10 GB of free memory, set it to 8 or 9.

* If you are using Valkey in a write-heavy application, while saving an RDB file on disk or rewriting the AOF log, Valkey can use up to 2 times the memory normally used. The additional memory used is proportional to the number of memory pages modified by writes during the saving process, so it is often proportional to the number of keys (or aggregate types items) touched during this time. Make sure to size your memory accordingly.

* See the `LATENCY DOCTOR` and `MEMORY DOCTOR` commands to assist in troubleshooting.

### Process management

* When running under daemontools, use `daemonize no`.

### Replication

* Size the replication backlog (`repl-backlog-size`, 10 MB by default) to hold the write traffic the primary receives during the longest replica disconnection you expect. When a replica reconnects within that window, it can do a partial resynchronization instead of a full one.

* If you use replication, Valkey performs RDB saves even if persistence is disabled. (This does not apply to diskless replication.) If you don't have disk usage on the primary, enable diskless replication.

* If you are using replication, ensure that either your primary has persistence enabled, or that it does not automatically restart on crashes. Replicas will try to maintain an exact copy of the primary, so if a primary restarts with an empty data set, replicas will be wiped as well.

### Security

* By default, Valkey does not require any authentication and listens on all network interfaces. Never expose an unsecured instance to the internet or other networks attackers can reach. See [Securing Valkey](installation.md#securing-valkey) and the [Security](security.md) page.

## Running Valkey on EC2

* Use HVM based instances, not PV based instances.
* The use of Valkey persistence with EC2 EBS volumes needs to be handled with care because sometimes EBS volumes have high latency characteristics.
* You may want to try diskless replication if you have issues when replicas are synchronizing with the primary.

## Upgrading or restarting a Valkey instance without downtime

Valkey is designed to be a long-running process in your server. You can modify many configuration options without a restart using the `CONFIG SET` command. You can also switch from AOF to RDB snapshots persistence, or the other way around, without restarting Valkey. Check the output of the `CONFIG GET *` command for more information.

From time to time, a restart is required, for example, to upgrade the Valkey process to a newer version, or when you need to modify a configuration parameter that is currently not supported by the `CONFIG` command.

Follow these steps to avoid downtime.

* Set up your new Valkey instance as a replica for your current Valkey instance. In order to do so, you need a different server, or a server that has enough RAM to keep two instances of Valkey running at the same time.

* If you use a single server, ensure that the replica is started on a different port than the primary instance, otherwise the replica cannot start.

* Wait for the replication initial synchronization to complete. Check the replica's log file.

* Using `INFO`, ensure the primary and replica have the same number of keys. Use `valkey-cli` to check that the replica is working as expected and is replying to your commands.

* Allow writes to the replica using `CONFIG SET replica-read-only no`.

* Configure all your clients to use the new instance (the replica). Note that you may want to use the `CLIENT PAUSE` command to ensure that no client can write to the old primary during the switch.

* Once you confirm that the primary is no longer receiving any queries (you can check this using the `MONITOR` command), elect the replica to primary using the `REPLICAOF NO ONE` command, and then shut down your primary.

If you are using [Valkey Sentinel](sentinel.md) or [Valkey Cluster](cluster-tutorial.md), the simplest way to upgrade to newer versions is to upgrade one replica after the other. Then you can perform a manual failover to promote one of the upgraded replicas to primary, and finally promote the last replica.
