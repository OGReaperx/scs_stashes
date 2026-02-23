--- @type table<string, { typeKey: string, coords: vector4, zone?: table, obj?: number }>
local Nodes = {}
local RESOURCE_NAME = GetCurrentResourceName()

--- Resolve prop to model hash (number). Accepts number or string model name.
local function resolvePropHash(prop)
    if not prop then return nil end
    if type(prop) == 'number' then return prop end
    if type(prop) == 'string' then return joaat(prop) end
    return nil
end

--- Swap closed prop to open model
local function swapPropToOpen(nodeId, node, typeConfig)
    if not node.obj or not DoesEntityExist(node.obj) then return end
    if not resolvePropHash(typeConfig.PropOpen) and not resolvePropHash(typeConfig.PropClosed) then return end

    local pos = GetEntityCoords(node.obj)
    local heading = GetEntityHeading(node.obj)

    RemoveTargetEntity(node.obj)
    if not DeleteEntitySafely(node.obj, 1500) then return end
    node.obj = nil

    local openHash = resolvePropHash(typeConfig.PropOpen) or resolvePropHash(typeConfig.PropClosed)
    if not openHash then return end
    lib.requestModel(openHash)
    if not HasModelLoaded(openHash) then return end

    local obj = CreateObject(openHash, pos.x, pos.y, pos.z, false, false, false)
    SetEntityHeading(obj, heading)
    PlaceObjectOnGroundProperly(obj)
    local buryOffset = typeConfig.Offset or 0
    if buryOffset > 0 then
        local p = GetEntityCoords(obj)
        SetEntityCoords(obj, p.x, p.y, p.z - buryOffset, false, false, false, false)
    end
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)

    node.obj = obj

    local targetDist = typeConfig.TargetDistance or 1.5
    local stashLabel = typeConfig.StashLabel or node.typeKey
    AddTargetEntity(obj, {
        {
            name = 'scs_stashes_reopen_' .. nodeId,
            icon = 'fas fa-box-open',
            label = stashLabel and ('Search %s'):format(stashLabel) or 'Search Stash',
            distance = targetDist,
            onSelect = function()
                TriggerServerEvent('scs_stashes:server:reopenStash', nodeId, GetPlayerCoords())
            end,
        },
    })
end

local function spawnProp(nodeId, node)
    local typeConfig = Config.StashTypes and Config.StashTypes[node.typeKey]
    if not typeConfig or node.obj and DoesEntityExist(node.obj) then
        if Config.Debug then print(('[scs_stashes] spawnProp SKIP: %s (no typeConfig or obj exists)'):format(tostring(nodeId))) end
        return
    end

    local hash = resolvePropHash(typeConfig.PropClosed) or resolvePropHash(typeConfig.PropOpen)
    if not hash then
        if Config.Debug then print(('[scs_stashes] spawnProp SKIP: %s (no prop hash)'):format(tostring(nodeId))) end
        return
    end
    lib.requestModel(hash)
    if not HasModelLoaded(hash) then
        if Config.Debug then print(('[scs_stashes] spawnProp SKIP: %s (model failed to load)'):format(tostring(nodeId))) end
        return
    end

    if Config.Debug then print(('[scs_stashes] spawnProp OK: %s'):format(tostring(nodeId))) end
    local c = node.coords
    local obj = CreateObject(hash, c.x or c[1], c.y or c[2], c.z or c[3], false, false, false)
    SetEntityHeading(obj, c.w or c[4] or 0.0)
    PlaceObjectOnGroundProperly(obj)
    local buryOffset = typeConfig.Offset or 0
    if buryOffset > 0 then
        local pos = GetEntityCoords(obj)
        SetEntityCoords(obj, pos.x, pos.y, pos.z - buryOffset, false, false, false, false)
    end
    FreezeEntityPosition(obj, true)
    SetEntityAsMissionEntity(obj, true, true)

    node.obj = obj

    local targetDist = typeConfig.TargetDistance or 1.5
    local stashLabel = typeConfig.StashLabel or node.typeKey

    AddTargetEntity(obj, {
        {
            name = 'scs_stashes_open_' .. nodeId,
            icon = 'fas fa-box-open',
            label = stashLabel and ('Open %s'):format(stashLabel) or 'Open Stash',
            distance = targetDist,
            onSelect = function()
                TriggerServerEvent('scs_stashes:server:checkRequiredItem', nodeId)
            end,
        },
    })
end

local function despawnProp(node)
    if not node.obj or not DoesEntityExist(node.obj) then return end
    if Config.Debug then print('[scs_stashes] despawnProp: removing prop') end
    RemoveTargetEntity(node.obj)
    DeleteEntity(node.obj)
    node.obj = nil
end

local function createZoneForNode(nodeId, node)
    local typeConfig = Config.StashTypes and Config.StashTypes[node.typeKey]
    if not typeConfig then return end

    local radius = typeConfig.VisualSpawnDistance or 100.0
    local c = node.coords
    local vec3Coords = vector3(c.x or c[1] or 0, c.y or c[2] or 0, c.z or c[3] or 0)

    local zone = lib.zones.sphere({
        coords = vec3Coords,
        radius = radius,
        onEnter = function()
            if Config.Debug then print(('[scs_stashes] Zone ENTER: %s'):format(tostring(nodeId))) end
            spawnProp(nodeId, node)
        end,
        onExit = function()
            if Config.Debug then print(('[scs_stashes] Zone EXIT: %s'):format(tostring(nodeId))) end
            despawnProp(node)
        end,
    })

    node.zone = zone
end

local function removeAllZonesAndProps()
    for nodeId, node in pairs(Nodes or {}) do
        if node.zone and node.zone.remove then
            node.zone:remove()
        end
        despawnProp(node)
    end
end

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= RESOURCE_NAME then return end
    removeAllZonesAndProps()
    Nodes = {}
end)

RegisterNetEvent('scs_stashes:client:setNodes', function(payload)
    removeAllZonesAndProps()
    Nodes = {}

    for i = 1, #(payload or {}) do
        local row = payload[i] or {}
        Nodes[row.nodeId] = {
            typeKey = row.typeKey,
            coords = row.coords,
        }
    end

    for nodeId, node in pairs(Nodes or {}) do
        createZoneForNode(nodeId, node or {})
    end

    local playerPos = GetPlayerCoords()
    for nodeId, node in pairs(Nodes or {}) do
        local typeConfig = Config.StashTypes and Config.StashTypes[node.typeKey]
        if typeConfig then
            local radius = typeConfig.VisualSpawnDistance or 100.0
            local c = node.coords
            local nodePos = vector3(c.x or c[1] or 0, c.y or c[2] or 0, c.z or c[3] or 0)
            if #(playerPos - nodePos) <= radius then
                spawnProp(nodeId, node)
            end
        end
    end
end)

--- Server approved open (required item OK); run minigame, progress bar, swap, then tryOpen.
RegisterNetEvent('scs_stashes:client:startStashOpen', function(nodeId)
    local node = Nodes and Nodes[nodeId]
    if not node then return end
    local typeConfig = Config.StashTypes and Config.StashTypes[node.typeKey]
    if not typeConfig then return end

    local sc = typeConfig.SkillCheck
    if sc and sc.Enabled then
        local success = Minigame(sc.Difficulty or 'normal', sc.Minigame or 'ox')
        if not success then
            Notify('You suck at this... Try again!', 'error')
            return
        end
    end

    local pb = typeConfig.progressBar
    if pb and pb.Enabled then
        local data = {
            label = pb.Label or 'Opening Stash',
            description = pb.Description or '',
            icon = pb.Icon or 'fa-solid fa-box',
            duration = (pb.Duration or 5) * 1000,
            useWhileDead = pb.UseWhileDead or false,
            canCancel = pb.CanCancel ~= false,
            disable = {
                move = pb.Disable and pb.Disable.Move,
                car = pb.Disable and pb.Disable.Car,
                combat = pb.Disable and pb.Disable.Combat,
            },
            anim = pb.Anim and {
                dict = pb.Anim.dict,
                clip = pb.Anim.clip,
                flag = pb.Anim.flag,
            } or {},
        }
        if not ProgressBar(data) then return end
    end

    swapPropToOpen(nodeId, node, typeConfig)
    TriggerServerEvent('scs_stashes:server:tryOpen', nodeId, GetPlayerCoords())
end)

RegisterNetEvent('scs_stashes:client:openStash', function(stashId)
    OpenStash(stashId)
end)

CreateThread(function()
    Wait(1500)
    TriggerServerEvent('scs_stashes:server:requestNodes')
end)
