local RESOURCE_NAME = GetCurrentResourceName()

local function isInvokedByResource()
    local r = GetInvokingResource()
    return not r or r == RESOURCE_NAME
end

--- @type table<string, { typeKey: string, coords: vector4, stashId: string, refreshAt: number, filledThisCycle: boolean }>
local Nodes = {}
--- @type table<number, number> Last use timestamp per source (anti-spam)
local LastUse = {}
local function log(msg, _level)
    if not Config or not Config.Debug then return end
    print(('[scs_stashes] %s'):format(tostring(msg)))
end

local function logExploit(src, reason, nodeId, extra)
    local ident = GetIdentifier(src) or tostring(src)
    local name = GetName(src) or 'Unknown'
    log(('Exploit: src=%s ident=%s name=%s reason=%s nodeId=%s %s'):format(
        tostring(src), tostring(ident), name, tostring(reason), tostring(nodeId), extra or ''), 'info')
    -- Optional: TriggerServerEvent('stash:webhook', { identifier = ident, name = name, nodeId = nodeId, reason = reason, ... })
end

--- Roll count from min/max (number or table).
local function rollCount(cfg)
    if type(cfg) == 'number' then return cfg end
    if type(cfg) == 'table' and cfg[1] and cfg[2] then
        return math.random(cfg[1], cfg[2])
    end
    return 1
end

--- Generate loot for one stash type (guaranteed + variable slot filling with independent chances).
--- @param typeConfig table StashTypes[typeKey]
--- @return table[] list of { name, count, metadata? }
local function rollLoot(typeConfig)
    local out = {}
    local guaranteed = typeConfig.LootGuaranteed or {}
    local lootTable = typeConfig.LootTable or {}
    local filledSlots = typeConfig.FilledSlots or { 0, 0 }
    local minFilled, maxFilled = filledSlots[1], filledSlots[2]
    local numRolls = math.random(minFilled, maxFilled)

    for i = 1, #(guaranteed or {}) do
        local entry = guaranteed[i] or {}
        local count = rollCount(entry.count)
        if count > 0 then
            out[#out + 1] = { name = entry.name, count = count, metadata = entry.metadata }
        end
    end

    for _ = 1, numRolls do
        for i = 1, #(lootTable or {}) do
            local entry = lootTable[i] or {}
            local chance = entry.chance or 0
            if math.random() <= chance then
                local count = rollCount(entry.count)
                if count > 0 then
                    out[#out + 1] = { name = entry.name, count = count, metadata = entry.metadata }
                end
                break -- one hit per roll (independent chance per entry, first match)
            end
        end
    end

    return out
end

--- Ensure stash inventory exists, clear if refreshed, fill with loot, return true.
local function ensureStashFilled(nodeId, typeKey)
    local node = Nodes[nodeId]
    if not node then return false end

    local typeConfig = Config.StashTypes[typeKey]
    if not typeConfig then return false end

    local stashId = node.stashId
    local now = os.time()
    local refreshMinutes = typeConfig.SpawnLogic and typeConfig.SpawnLogic.RefreshTimerMinutes or Config.Global.DefaultRefreshMinutes

    if Config.Global.RefreshMode == 'timer' and now >= node.refreshAt then
        node.refreshAt = now + (refreshMinutes * 60)
        node.filledThisCycle = false
        ClearStashInventory(stashId)
    end

    if node.filledThisCycle then return true end

    local inv = GetStashInventory(stashId)
    if not inv then return false end

    local loot = rollLoot(typeConfig)
    for i = 1, #(loot or {}) do
        local item = loot[i] or {}
        local ok = AddItemToStash(stashId, item.name, item.count, item.metadata)
        if not ok and Config.Debug then
            log(('AddItem failed stash=%s item=%s count=%s'):format(stashId, item.name, tostring(item.count)))
        end
    end
    node.filledThisCycle = true
    return true
end

--- Pick N unique indices from 1..max (for location selection).
local function pickUniqueIndices(n, max)
    if n >= max then
        local t = {}
        for i = 1, max do t[#t + 1] = i end
        return t
    end
    local chosen = {}
    while #chosen < n do
        local idx = math.random(1, max)
        local found
        for i = 1, #(chosen or {}) do
            local v = chosen[i] or {}
            if v == idx then found = true break end
        end
        if not found then chosen[#chosen + 1] = idx end
    end
    return chosen
end

local function buildNodes()
    local runId = os.time()
    for typeKey, typeConfig in pairs(Config.StashTypes) do
        local locKey = typeConfig.SpawnLocationKey
        local locations = Config.SpawnLocations and Config.SpawnLocations[locKey]
        if not locations or #locations == 0 then
            log(('No SpawnLocations for key %s'):format(tostring(locKey)))
            goto continue
        end

        local toSpawn = math.min(typeConfig.StashesToSpawn or 1, #locations)
        local indices = pickUniqueIndices(toSpawn, #locations)

        for i = 1, #(indices or {}) do
            local idx = indices[i] or {}
            local coords = locations[idx]
            local nodeId = ('%s:%s:%s:%s'):format(RESOURCE_NAME, typeKey, runId, idx)
            local stashId = ('stash:%s:%s:%s'):format(typeKey, runId, idx)

            if not coords then goto continue_node end

            local refreshMinutes = typeConfig.SpawnLogic and typeConfig.SpawnLogic.RefreshTimerMinutes or Config.Global.DefaultRefreshMinutes
            local refreshAt = os.time() + (refreshMinutes * 60)

            Nodes[nodeId] = {
                typeKey = typeKey,
                coords = coords,
                stashId = stashId,
                refreshAt = refreshAt,
                filledThisCycle = false,
            }

            RegisterStash(
                stashId,
                typeConfig.StashLabel or typeKey,
                typeConfig.StashSlots or 10,
                typeConfig.StashMaxWeight or 100000,
                false
            )
            ::continue_node::
        end
        ::continue::
    end
end

--- Sync node list to a client (coords, typeKey, nodeId only – no loot).
--- @param src number
local function syncNodesToClient(src)
    local payload = {}
    for nodeId, node in pairs(Nodes or {}) do
        payload[#payload + 1] = {
            nodeId = nodeId,
            typeKey = node.typeKey,
            coords = node.coords,
        }
    end
    TriggerToPlayer(src, 'scs_stashes:client:setNodes', payload)
end

--- Distance between two vec3/vec4 (vector3 math per effective-fivem-lua).
--- @param a table|vector3|vector4
--- @param b table|vector3|vector4
--- @return number
local function distance(a, b)
    local ax = a.x or a[1] or 0
    local ay = a.y or a[2] or 0
    local az = a.z or a[3] or 0
    local bx = b.x or b[1] or 0
    local by = b.y or b[2] or 0
    local bz = b.z or b[3] or 0
    return #(vector3(ax, ay, az) - vector3(bx, by, bz))
end

RegisterNetEvent('scs_stashes:server:checkRequiredItem', function(nodeId)
    if not isInvokedByResource() then return end
    local src = source
    if not src or not nodeId then return end

    local node = Nodes and Nodes[nodeId]
    if not node then return end

    local typeConfig = Config.StashTypes[node.typeKey]
    if not typeConfig then return end

    local openRadius = typeConfig.OpenRadius or 2.0
    local playerPos = GetPlayerCoords(src)
    if not playerPos then return end
    local dist = distance(playerPos, node.coords)
    if dist > openRadius then return end

    if typeConfig.RequiredItem and typeConfig.RequiredItem ~= '' then
        local count = GetItemCount(src, typeConfig.RequiredItem) or 0
        if count < 1 then
            TriggerToPlayer(src, 'scs_stashes:client:notify', 'Missing required item', 'error')
            return
        end
    end

    TriggerToPlayer(src, 'scs_stashes:client:startStashOpen', nodeId)
end)

RegisterNetEvent('scs_stashes:server:tryOpen', function(nodeId, playerCoords)
    if not isInvokedByResource() then return end
    local src = source
    if not src or not nodeId then return end

    local now = GetGameTimer()
    if LastUse[src] and (now - LastUse[src]) < Config.Global.AntiSpamMs then
        logExploit(src, 'spam', nodeId)
        return
    end
    LastUse[src] = now

    local node = Nodes and Nodes[nodeId]
    if not node then
        logExploit(src, 'invalid_node', nodeId)
        return
    end

    local typeConfig = Config.StashTypes[node.typeKey]
    if not typeConfig then return end

    local openRadius = typeConfig.OpenRadius or 2.0
    local playerPos = GetPlayerCoords(src) or playerCoords
    local dist = distance(playerPos or vector3(0, 0, 0), node.coords)
    if dist > openRadius then
        logExploit(src, 'too_far', nodeId, ('dist=%.2f radius=%.2f'):format(dist, openRadius))
        return
    end

    if typeConfig.RequiredItem and typeConfig.RequiredItem ~= '' then
        local count = GetItemCount(src, typeConfig.RequiredItem) or 0
        if count < 1 then
            TriggerToPlayer(src, 'scs_stashes:client:notify', 'Missing required item', 'error')
            return
        end
    end

    if not ensureStashFilled(nodeId, node.typeKey) then return end
    if typeConfig.RequiredItem and typeConfig.RequiredItem ~= '' then
        RemoveItem(src, typeConfig.RequiredItem, 1)
    end
    OpenStashForPlayer(src, node.stashId, typeConfig.StashLabel or node.typeKey, typeConfig.StashSlots or 10, typeConfig.StashMaxWeight or 100000)
end)

RegisterNetEvent('scs_stashes:server:reopenStash', function(nodeId, playerCoords)
    if not isInvokedByResource() then return end
    local src = source
    if not src or not nodeId then return end

    local node = Nodes and Nodes[nodeId]
    if not node then return end

    local typeConfig = Config.StashTypes[node.typeKey]
    if not typeConfig then return end

    local openRadius = typeConfig.OpenRadius or 2.0
    local playerPos = GetPlayerCoords(src) or playerCoords
    local dist = distance(playerPos or vector3(0, 0, 0), node.coords)
    if dist > openRadius then return end

    OpenStashForPlayer(src, node.stashId, typeConfig.StashLabel or node.typeKey, typeConfig.StashSlots or 10, typeConfig.StashMaxWeight or 100000)
end)

AddEventHandler('onResourceStart', function(name)
    if name ~= RESOURCE_NAME then return end

    log('Resource started, building nodes...')
    Nodes = {}
    LastUse = {}

    if not Inventory or (Inventory ~= 'ox_inventory' and Inventory ~= 'qb-inventory') then
        log('ox_inventory or qb-inventory required; none detected. Inventory=' .. tostring(Inventory))
        return
    end

    buildNodes()

    local players = GetPlayers()
    for i = 1, #players do
        syncNodesToClient(tonumber(players[i]))
    end
    local nodeCount = 0
    for _ in pairs(Nodes) do nodeCount = nodeCount + 1 end
    log(('Nodes built: %d'):format(nodeCount))
    log('Startup complete.')
end)

RegisterNetEvent('scs_stashes:server:requestNodes', function()
    if not isInvokedByResource() then return end
    local src = source
    if src and Nodes and next(Nodes) then syncNodesToClient(src) end
end)

--- Optional: timer-based refresh (clear + reset filledThisCycle for all nodes of a type).
if Config.Global.RefreshMode == 'timer' then
    CreateThread(function()
        local intervalMs = (Config.Global.DefaultRefreshMinutes or 120) * 60 * 1000
        while true do
            Wait(intervalMs)
            local now = os.time()
            for nodeId, node in pairs(Nodes or {}) do
                local typeConfig = Config.StashTypes[node.typeKey]
                if typeConfig and now >= node.refreshAt then
                    node.refreshAt = now + ((typeConfig.SpawnLogic and typeConfig.SpawnLogic.RefreshTimerMinutes or Config.Global.DefaultRefreshMinutes) * 60)
                    node.filledThisCycle = false
                    ClearStashInventory(node.stashId)
                end
            end
        end
    end)
end

exports('GetNodes', function() return Nodes or {} end)
