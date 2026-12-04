---
title: Migrate a cluster
description: Migrate a cluster to Valkey by adding Valkey nodes as replicas and promoting them
---

> NOTE: The examples on this page use Redis OSS 7.2 as the source server. The steps apply to any source server that meets the requirements in [Migration compatibility](migration-compatibility.md).

<!-- This section demonstrates how to migrate a cluster. The first step is to add the required number of Valkey nodes to the existing cluster as replicas. Once the new Valkey nodes replicate the data, one Valkey replica is promoted to be a new primary for each Redis primary. After the migration, the Redis nodes are removed from the cluster. -->

<!-- TODO: migrating a cluster using promotion, use existing cluster tool to test this. -->
