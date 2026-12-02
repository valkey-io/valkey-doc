---
title: Migration compatibility
description: Source server versions, protocols, and data formats you can migrate to Valkey
---

<!-- Compatibility with Redis? Useful for users. To further expand/fix some mentions here.-->

You can migrate a Redis server to Valkey.
Valkey is compatible with Redis OSS 7.2 and all earlier open-source Redis versions, as Valkey 7.2.4 is a fork of Redis OSS 7.2.4.

> NOTE: In this guide, whenever a reference to a `redis-cli` or `valkey-cli` command is provided, the reference will only point to the Valkey version of the documentation.

The following table provides migration options depending on the Redis version you run:

| Redis source          | Valkey target       | Notes |
|-----------------------|---------------------|-------|
| OSS 2.x - 7.2.x       | Valkey 7.2 or later | Uses compatible protocol, configuration, and RDB/AOF formats. |
| CE 7.4 and later      | n/a                 | Data files are not compatible with Valkey. |

Compatibility details:

* Protocol: Valkey uses the RESP wire protocol and supports both RESP2 and RESP3. Existing Redis client libraries can connect to Valkey without code changes.
* Persistence: Valkey reads and writes RDB and AOF files compatible with Redis OSS 7.2. RDB files produced by Redis CE 7.4 and later are not compatible.
* Configuration: Valkey accepts Redis-style configuration files. Existing Redis OSS 7.2 configuration directives are supported, with additional Valkey-specific options for new features.
* CLI: `redis-cli` works with Valkey servers, and `valkey-cli` works with Redis OSS servers.
* INFO: Valkey reports `redis_version:7.2.4` in the [INFO](../commands/info.md) output for backward compatibility. Use `server_name` and `valkey_version` to detect the actual Valkey server and version.
* Lua scripting: Existing scripts that use the `redis` namespace continue to work. Valkey also supports the `server` namespace and `SERVER_NAME`, `SERVER_VERSION`, and `SERVER_VERSION_NUM` globals.
* Modules: Modules written for Redis OSS using the `RedisModule_` API work in Valkey. Valkey also provides the `ValkeyModule_` API and `valkeymodule.h` header for new modules.
