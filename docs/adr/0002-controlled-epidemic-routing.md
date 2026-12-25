# 0002 — Controlled epidemic routing

Status: accepted

## Context

In a disaster the set of reachable phones changes constantly, links last
seconds to minutes, and there is often no end-to-end path at any single
moment. Route discovery protocols (AODV, OLSR and similar) assume paths that
exist long enough to be found.

## Decision

Store-carry-forward with epidemic replication: every node offers what it
holds to every neighbour, and the neighbour takes what it has not seen.
Replication is bounded by inventory exchange, deduplication, hop limit,
expiry, per-author and per-link rate limits, bounded storage with priority
eviction, and purge on authenticated acknowledgement.

## Consequences

* Works without any knowledge of topology and across partitions.
* Costs bandwidth, storage and battery proportional to network size; it does
  not scale to large, dense networks. Measured in the simulator's 500-node
  run: tens of thousands of redundant transfers for 80 messages.
* Every relay learns who is writing to whom.
* Smarter schemes (spray-and-wait, PRoPHET, geographic hints) could replace
  the selection of what to offer without changing the wire format.
