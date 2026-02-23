# scs_stashes

Server-owned stash nodes with spawn selection, loot rolling, refresh rules, and server-side validation. Built for FiveM with **ox_lib**, **ox_inventory**, and **ox_target**.

## Features

- **Stash nodes**: Server spawns nodes (type + location from config); client only spawns visuals and sends "open node X".
- **Anti-cheat**: Server validates node existence, distance, required item, skillcheck nonce, and rate limits.
- **Refresh**: Restart-only populate or timer-based refresh; loot is generated server-side and added to stashes.
- **Loot**: `LootGuaranteed` always added; `LootTable` with independent chance per entry; `FilledSlots` = min/max random rolls.

## Config

- **Config.Global**: `DefaultRefreshMinutes`, `RefreshMode` (`'timer'` | `'restart'`), `AntiSpamMs`.
- **Config.SpawnLocations**: Pools of `vector4` coords per key (e.g. `barrel`, `ammo_box`).
- **Config.StashTypes**: Per-type props, `StashesToSpawn`, slots/weight, `FilledSlots`, `LootGuaranteed`, `LootTable`, `RequiredItem`, `SkillCheck`, `OpenRadius`, `VisualSpawnDistance`, etc.

## Event flow

1. **Start**: Server builds nodes from config, registers stashes with ox_inventory, syncs node list (coords + typeKey + nodeId) to clients.
2. **Client**: Spawns props when player is within `VisualSpawnDistance`; ox_target option triggers `scs_stashes:tryOpen` with nodeId and player coords.
3. **Server**: Validates node, distance, required item; if skillcheck enabled, sends nonce and requests skillcheck; on success fills stash (if needed) and tells client to open.
4. **Client**: Runs ox_lib skillcheck, sends result + nonce; on `scs_stashes:openStash` opens via `exports.ox_inventory:openInventory('stash', { id = stashId })`.

## Dependencies

- **ox_lib**
- **ox_inventory**
- **ox_target**

Framework (QB/Qbox/ESX/Ox) is optional and used only for `GetPlayer`, `GetIdentifier`, `GetName` (logging) and for `GetItemCount`/`RemoveItem` when using a non-ox_inventory bridge.
