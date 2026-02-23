Framework, Inventory = nil, nil

-- Get framework
local function initializeFramework()
    if GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
        Framework = 'esx'
    elseif GetResourceState('qbx_core') == 'started' then
        Framework = 'qbx'
    elseif GetResourceState('qb-core') == 'started' then
        QBCore = exports['qb-core']:GetCoreObject()
        Framework = 'qb'
    elseif GetResourceState('ox_core') == 'started' then
        Ox = require '@ox_core.lib.init'
        Framework = 'ox'
    else
        -- Add custom framework here
    end
end

-- Returns the current framework identifier
--- @return string|nil Framework name or nil if none set
function GetCurrentFramework()
    return Framework
end

-- Get inventory
local function initializeInventory()
    if GetResourceState('ox_inventory') == 'started' then
        Inventory = 'ox_inventory'
    elseif GetResourceState('qb-inventory') == 'started' then
        Inventory = 'qb-inventory'
    elseif GetResourceState('ps-inventory') == 'started' then
        Inventory = 'ps-inventory'
    elseif GetResourceState('origen_inventory') == 'started' then
        Inventory = 'origen_inventory'
    elseif GetResourceState('codem-inventory') == 'started' then
        Inventory = 'codem-inventory'
    elseif GetResourceState('core_inventory') == 'started' then
        Inventory = 'core_inventory'
    else
        -- Add custom inventory here
    end
end

-- Get player from source
--- @param source number Player server ID
--- @return table|nil Player object or nil
function GetPlayer(source)
    if not source then return end
    if Framework == 'esx' then
        return ESX.GetPlayerFromId(source)
    elseif Framework == 'qb' then
        return QBCore.Functions.GetPlayer(source)
    elseif Framework == 'qbx' then
        return exports.qbx_core:GetPlayer(source)
    elseif Framework == 'ox' then
        return Ox.GetPlayer(source)
    else
        -- Add custom framework here
    end
end

--- @param src number
--- @param eventName string
--- @vararg any
function TriggerToPlayer(src, eventName, ...)
    if not src or type(src) ~= 'number' or src <= 0 or not GetPlayer(src) then return end
    TriggerClientEvent(eventName, src, ...)
end

local triggerToPlayer = TriggerToPlayer

-- Function to get a player identifier by source
--- @param source number Player ID
function GetIdentifier(source)
    local player = GetPlayer(source)
    if not player then return end
    if Framework == 'esx' then
        return player.identifier
    elseif Framework == 'qb' or Framework == 'qbx' then
        return player.PlayerData.citizenid
    elseif Framework == 'ox' then
        return player.stateId
    else
        -- Add custom framework here
    end
end

-- Function to get a player's name
--- @param source number Player server ID
--- @return string Display name or 'Unknown'
function GetName(source)
    local player = GetPlayer(source)
    if not player then return 'Unknown' end
    if Framework == 'esx' then
        return player.getName() or 'Unknown'
    elseif Framework == 'qb' or Framework == 'qbx' then
        local ci = player.PlayerData and player.PlayerData.charinfo
        return ci and (ci.firstname .. ' ' .. ci.lastname) or 'Unknown'
    elseif Framework == 'ox' then
        return player.get('firstName') .. ' ' .. player.get('lastName')
    end
    return 'Unknown'
end

--- @param src number Player server ID
--- @return vector3|nil
function GetPlayerCoords(src)
    if not src or type(src) ~= 'number' or src <= 0 then return end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 or not DoesEntityExist(ped) then return end
    local c = GetEntityCoords(ped)
    return vector3(c.x, c.y, c.z)
end

-- Returns number of specified item in players inventory
--- @param source number Player ID
--- @param item string Item to search
--- @return number
function GetItemCount(source, item)
    if not source or not item then return 0 end
    local player = GetPlayer(source)
    if not player then return 0 end
    if Inventory then
        if Inventory == 'ox_inventory' then
            return exports[Inventory]:Search(source, 'count', item) or 0
        elseif Inventory == 'core_inventory' then
            return exports[Inventory]:getItemCount(source, item)
        elseif Inventory == 'origen_inventory' then
            return exports[Inventory]:getItemCount(source, item) or 0
        else
            local itemData = exports[Inventory]:GetItemByName(source, item)
            if not itemData then return 0 end
            return itemData.amount or itemData.count or 0
        end
    else
        if Framework == 'esx' then
            local itemData = player.getInventoryItem(item)
            if not itemData then return 0 end
            return itemData.count or itemData.amount or 0
        elseif Framework == 'qb' then
            local itemData = player.Functions.GetItemByName(item)
            if not itemData then return 0 end
            return itemData.amount or itemData.count or 0
        else
            -- Add custom framework here
        end
    end
    return 0
end

-- Returns correct framework money type if needed
--- @param type string Money type
--- @return string
local function convertMoneyType(type)
    if type == 'money' and (Framework == 'qb' or Framework == 'qbx') then
        type = 'cash'
    elseif type == 'cash' and (Framework == 'esx' or Framework == 'ox') then
        type = 'money'
    else
        -- Add custom framework here
    end
    return type
end

-- Returns balance of players account
--- @param source number Player ID
--- @param type string Account to check
--- @return number
function GetPlayerBalance(source, type)
    local player = GetPlayer(source)
    if not player then return 0 end
    if Framework == 'esx' then
        return player.getAccount(convertMoneyType(type)).money or 0
    elseif Framework == 'qb' then
        return player.PlayerData.money[convertMoneyType(type)] or 0
    elseif Framework == 'qbx' then
        return player.Functions.GetMoney(convertMoneyType(type)) or 0
    elseif Framework == 'ox' then
        if type == 'cash' or type == 'money' then
            return GetItemCount(source, convertMoneyType(type)) or 0
        end
        return Ox.GetCharacterAccount(source).balance or 0
    else
        -- Add custom framework here
    end
    return 0
end

-- Add money to players account
--- @param source number Player ID
--- @param type string Account to add to
--- @param amount number Amount to add
function AddMoney(source, type, amount)
    local player = GetPlayer(source)
    if not player then return end
    if Framework == 'esx' then
        player.addAccountMoney(convertMoneyType(type), amount)
    elseif Framework == 'qb' or Framework == 'qbx' then
        player.Functions.AddMoney(convertMoneyType(type), amount)
    elseif Framework == 'ox' then
        if type == 'cash' or type == 'money' then
            exports.ox_inventory:AddItem(source, convertMoneyType(type), amount)
        else
            local accountId = Ox.GetCharacterAccount(source).id
            Ox.DepositMoney(source, accountId, amount)
        end
    else
        -- Add custom framework here
    end
end

-- Remove money from players account
--- @param source number Player ID
--- @param type string Account to remove from
--- @param amount number Amount to remove
function RemoveMoney(source, type, amount)
    local player = GetPlayer(source)
    if not player then return end
    if Framework == 'esx' then
        player.removeAccountMoney(convertMoneyType(type), amount)
    elseif Framework == 'qb' or Framework == 'qbx' then
        player.Functions.RemoveMoney(convertMoneyType(type), amount)
    elseif Framework == 'ox' then
        if type == 'cash' or type == 'money' then
            RemoveItem(source, convertMoneyType(type), amount)
        else
            local accountId = Ox.GetCharacterAccount(source).id
            Ox.WithdrawMoney(source, accountId, amount)
        end
    else
        -- Add custom framework here
    end
end

-- Returns if player can carry item
--- @param source number Player ID
--- @param item string Item name
--- @param count number Item quantity
function CanCarry(source, item, count)
    if count <= 0 then return true end
    local player = GetPlayer(source)
    if not player then return true end
    if Inventory then
        if Inventory == 'ox_inventory' then
            return exports[Inventory]:CanCarryItem(source, item, count)
        elseif Inventory == 'qb-inventory' then
            return exports[Inventory]:CanAddItem(source, item, count)
        elseif Inventory == 'ps-inventory' then
            local totalWeight = exports[Inventory]:GetTotalWeight(player.PlayerData.items)
            if not totalWeight then return false end
            local itemInfo = QBCore.Shared.Items[item:lower()]
            if not itemInfo then return false end
            if (totalWeight + (itemInfo['weight'] * count)) <= 120000 then
                return true
            end
            return false
        elseif Inventory == 'origen_inventory' then
            return exports[Inventory]:canCarryItem(source, item, count)
        elseif Inventory == 'codem-inventory' then
            return true
        elseif Inventory == 'core_inventory' then
            return true
        else
            -- Add custom inventory here
            return true
        end
    else
        if Framework == 'esx' then
            if player.canCarryItem(item, count) then
                return true
            end
            return false
        elseif Framework == 'qb' then
            local totalWeight = QBCore.Player.GetTotalWeight(player.PlayerData.items)
            if not totalWeight then return false end
            local itemInfo = QBCore.Shared.Items[item:lower()]
            if not itemInfo then return false end
            if (totalWeight + (itemInfo['weight'] * count)) <= 120000 then
                return true
            end
            return false
        else
            -- Add custom framework here
        end
    end
end

-- Adds an item to players inventory
--- @param source number Player ID
--- @param item string Item to add
--- @param count number Quantity to add
--- @param metadata any|table Optional metadata
function AddItem(source, item, count, metadata)
    if count <= 0 then return end
    local player = GetPlayer(source)
    if not player then return end
    if Inventory then
        if Inventory == 'ox_inventory' then
            exports[Inventory]:AddItem(source, item, count, metadata)
        elseif Inventory == 'core_inventory' then
            exports[Inventory]:addItem(source, item, count, metadata)
        elseif Inventory == 'origen_inventory' then
            local success, msgOrItem = exports.origen_inventory:addItem(source, item, count, metadata)
            if not success then
                print('^1[ERROR]: Failed to add item to inventory: '.. msgOrItem.. '^0')
                return
            end
        else
            exports[Inventory]:AddItem(source, item, count, nil, metadata)
            if Framework == 'qb' then
                triggerToPlayer(source, Inventory.. ':client:ItemBox', QBCore.Shared.Items[item], 'add')
            end
        end
    else
        if Framework == 'esx' then
            player.addInventoryItem(item, count)
        elseif Framework == 'qb' then
            player.Functions.AddItem(item, count, nil, metadata)
        else
            -- Add custom framework here
        end
    end
end

-- Removes an item from players inventory
--- @param source number Player ID
--- @param item string Item to remove
--- @param count number Quantity to remove
function RemoveItem(source, item, count)
    local player = GetPlayer(source)
    if not player then return end
    if Inventory then
        if Inventory == 'core_inventory' then
            exports[Inventory]:removeItem(source, item, count)
        else
            exports[Inventory]:RemoveItem(source, item, count)
            if Framework == 'qb' then
                triggerToPlayer(source, Inventory.. ':client:ItemBox', QBCore.Shared.Items[item], 'remove')
            end
        end
    else
        if Framework == 'esx' then
            player.removeInventoryItem(item, count)
        elseif Framework == 'qb' then
            player.Functions.RemoveItem(item, count)
        else
            -- Add custom framework here
        end
    end
end

-- Give vehicle keys to player
--- @param source number Player ID
--- @param plate string Vehicle plate
--- @param vehicle number Vehicle entity (optional)
function GiveVehicleKeys(source, plate, vehicle)
    if GetResourceState('qbx_vehiclekeys') == 'started' and vehicle then
        exports.qbx_vehiclekeys:GiveKeys(source, vehicle)
    elseif GetResourceState('qb-vehiclekeys') == 'started' then
        triggerToPlayer(source, 'vehiclekeys:client:SetOwner', plate)
    elseif GetResourceState('wasabi_carlock') == 'started' then
        exports.wasabi_carlock:GiveKey(source, plate)
    elseif GetResourceState('cd_garage') == 'started' then
        triggerToPlayer(source, 'cd_garage:AddKeys', plate)
    elseif GetResourceState('vehicles_keys') == 'started' then
        TriggerEvent('vehicles_keys:selfGiveVehicleKeys', source, plate)
    else
        -- Add custom vehicle keys here
    end
end

--- @return number
function GetOnlineCops()
    local count = 0
    if Framework == 'esx' then
        local players = ESX.GetExtendedPlayers('job', 'police')
        count = #players
    elseif Framework == 'qb' then
        local players = QBCore.Functions.GetPlayersOnDuty('police')
        count = #players
    elseif Framework == 'qbx' then
        for i = 1, #GetPlayers() do
            local playerId = GetPlayers()[i]
            local player = exports.qbx_core:GetPlayer(playerId)
            if player and player.PlayerData.job.type == 'leo' and player.PlayerData.job.onduty then
                count = count + 1
            end
        end
    elseif Framework == 'ox' then
        for i = 1, #GetPlayers() do
            local playerId = GetPlayers()[i]
            local player = Ox.GetPlayer(playerId)
            if player then
                local groups = player.getGroups()
                if groups and (groups['police'] or groups['sheriff'] or groups['lspd']) then
                    count = count + 1
                end
            end
        end
    else
        -- Add custom framework here
    end
    return count
end
--- Register a stash
--- @param stashId string
--- @param label string
--- @param slots number
--- @param weight number
--- @param owner string|boolean|nil (ox only; ignored for qb)
function RegisterStash(stashId, label, slots, weight, owner)
    if not stashId then return end
    if Inventory == 'ox_inventory' then
        exports.ox_inventory:RegisterStash(stashId, label, slots, weight, owner or false)
    elseif Inventory == 'qb-inventory' then
        exports['qb-inventory']:CreateInventory(stashId, {
            label = label,
            maxweight = weight,
            slots = slots,
        })
    end
end

--- Get stash inventory
--- @param stashId string
--- @return table|nil
function GetStashInventory(stashId)
    if not stashId then return end
    if Inventory == 'ox_inventory' then
        return exports.ox_inventory:GetInventory(stashId)
    elseif Inventory == 'qb-inventory' then
        return exports['qb-inventory']:GetInventory(stashId)
    end
end

--- Add item to stash.
--- @param stashId string
--- @param item string
--- @param count number
--- @param metadata table|nil
--- @return boolean success
function AddItemToStash(stashId, item, count, metadata)
    if not stashId or not item or not count or count < 1 then return false end
    if Inventory == 'ox_inventory' then
        return exports.ox_inventory:AddItem(stashId, item, count, metadata)
    elseif Inventory == 'qb-inventory' then
        return exports['qb-inventory']:AddItem(stashId, item, count, false, metadata or {}, 'scs_stashes')
    end
    return false
end

--- Clear stash inventory.
--- @param stashId string
function ClearStashInventory(stashId)
    if not stashId then return end
    if Inventory == 'ox_inventory' then
        local inv = exports.ox_inventory:GetInventory(stashId)
        if inv then
            exports.ox_inventory:ClearInventory(stashId)
        end
    elseif Inventory == 'qb-inventory' then
        exports['qb-inventory']:ClearStash(stashId)
    end
end

--- Open stash for a player
--- @param src number
--- @param stashId string
--- @param label string
--- @param slots number
--- @param maxWeight number
function OpenStashForPlayer(src, stashId, label, slots, maxWeight)
    if not src or not stashId then return end
    if Inventory == 'ox_inventory' then
        TriggerToPlayer(src, 'scs_stashes:client:openStash', stashId)
    elseif Inventory == 'qb-inventory' then
        exports['qb-inventory']:OpenInventory(src, stashId, {
            label = label or stashId,
            maxweight = maxWeight or 100000,
            slots = slots or 10,
        })
    else
        TriggerToPlayer(src, 'scs_stashes:client:openStash', stashId)
    end
end

initializeFramework()
initializeInventory()
