---
title: Command mapping
description: Map commands from other RESP-compatible servers to their Valkey equivalents
---

<!-- TODO: new page from migration.md. I need to verify against a Valkey build. -->

This page lists commands whose name, arguments, or behavior differ between Valkey and other servers.
Commands not listed here are expected to behave the same <!-- Maybe delete this in the future as tests continue. -->.

<!-- TODO: state scope (sources and minimum Valkey version) and how the list was produced (command JSON diff + manual verification). Initial table below should map commands to capability based on DB features. -->

Each table uses the following columns:

* **Valkey command**: The command to use in Valkey.
* **Since**: The first Valkey version with the command.
* **Source equivalent**: The command on the source server.
* **Differences**: Differences in arguments, replies, or behavior.
* **Action**: `none`, `rewrite call`, or `no equivalent`.

## Expiration

| Capability | Valkey command | Since | Source equivalent | Differences | Action |
|------------|----------------|-------|-------------------|-------------|--------|

## Conditional writes

| Capability | Valkey command | Since | Source equivalent | Differences | Action |
|------------|----------------|-------|-------------------|-------------|--------|

## Replication and administration

| Capability | Valkey command | Since | Source equivalent | Differences | Action |
|------------|----------------|-------|-------------------|-------------|--------|

## Scripting and functions

| Capability | Valkey command | Since | Source equivalent | Differences | Action |
|------------|----------------|-------|-------------------|-------------|--------|

## Modules and extended data types

| Capability | Valkey command | Since | Source equivalent | Differences | Action |
|------------|----------------|-------|-------------------|-------------|--------|

## Commands with no Valkey equivalent

| Capability | Source command | Source | Workaround |
|------------|----------------|--------|------------|
