-- client notification
--- @param message string
--- @param type_ string 'error' | 'success' | 'info'
function Notify(message, type_)
    if Config.Notify == 'ox' and GetResourceState('ox_lib') == 'started' then
        lib.notify({
            title = 'Notification',
            description = message or '',
            type = type_ or 'info',
            position = 'top-right',
            duration = 5000,
        })
        return
    end
    if Config.Notify == 'lation_ui' and GetResourceState('lation_ui') == 'started' then
        exports.lation_ui:notify({
            title = 'Notification',
            description = message or '',
            type = type_ or 'info',
            position = 'top-right',
            duration = 5000,
        })
        return
    end
    if Config.Notify == 'qb' and GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.Notify(message or '', type_ or 'primary', 5000)
        return
    end
    if GetResourceState('ox_lib') == 'started' then
        lib.notify({ title = 'Notification', description = message or '', type = type_ or 'info', duration = 5000 })
    end
end

-- server notification
--- @param message string
--- @param type_ string
RegisterNetEvent('scs_stashes:client:notify', function(message, type_)
    Notify(message, type_)
end)

--- @param data table
function ProgressBar(data)
    data.anim = data.anim or {}
    data.prop = data.prop or {}
    data.disable = data.disable or {}

    if Config.Progressbar == 'lation_ui' and GetResourceState('lation_ui') == 'started' then
        if exports.lation_ui:progressBar({
            label = data.label,
            description = data.description or nil,
            icon = data.icon or nil,
            duration = data.duration,
            useWhileDead = data.useWhileDead,
            canCancel = data.canCancel,
            disable = data.disable,
            anim = {
                dict = data.anim.dict or nil,
                clip = data.anim.clip or nil,
                flag = data.anim.flag or nil,
            },
            prop = {
                model = data.prop.model or nil,
                bone = data.prop.bone or nil,
                pos = data.prop.pos or nil,
                rot = data.prop.rot or nil,
            },
        }) then
            return true
        end
        return false
    elseif Config.Progressbar == 'ox' and GetResourceState('ox_lib') == 'started' then
        if lib.progressBar({
            label = data.label,
            duration = data.duration,
            position = data.position or 'bottom',
            useWhileDead = data.useWhileDead,
            canCancel = data.canCancel,
            disable = data.disable,
            anim = {
                dict = data.anim.dict or nil,
                clip = data.anim.clip or nil,
                flag = data.anim.flag or nil,
            },
            prop = {
                model = data.prop.model or nil,
                bone = data.prop.bone or nil,
                pos = data.prop.pos or nil,
                rot = data.prop.rot or nil,
            },
        }) then
            return true
        end
        return false
    elseif Config.Progressbar == 'qb' and GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        if QBCore.Functions.Progressbar(data.name or 'stash', data.label or '', data.duration, data.useWhileDead, data.canCancel, {
            disableMovement = data.disable.move,
            disableCarMovement = data.disable.car,
            disableMouse = false,
            disableCombat = data.disable.combat,
        }, {
            animDict = data.anim.dict or nil,
            anim = data.anim.clip or nil,
            flags = data.anim.flag or nil,
        }, {
            model = data.prop.model or nil,
            bone = data.prop.bone or nil,
            coords = data.prop.pos or nil,
            rotation = data.prop.rot or nil,
        }) then
            return true
        end
        return false
    else
        -- Add your custom progress bar here
        return false
    end
end

-- Add target to entity
--- @param entity number
--- @param data table
function AddTargetEntity(entity, data)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:addLocalEntity(entity, data)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetEntity(entity, { options = data, distance = 2 })
    end
end

-- Add circle target zones
--- @param data table
function AddCircleZone(data)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:addSphereZone(data)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddCircleZone(data.name, data.coords, data.radius, {
            name = data.name,
            options = data.options,
            distance = 2,
        })
    end
end

-- Add model target zones
--- @param models table|string
--- @param options table
function AddModelTarget(models, options)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:addModel(models, options)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:AddTargetModel(models, {
            options = options,
            distance = 2.0,
        })
    end
end

-- Function to remove circle zone
--- @param name string
function RemoveCircleZone(name)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeZone(name)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:RemoveZone(name)
    end
end

-- Remove target from entity
--- @param entity number
--- @param data table|string|nil Optional; qb uses for options, ox can omit
function RemoveTargetEntity(entity, data)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeLocalEntity(entity, data)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:RemoveTargetEntity(entity, data)
    end
end

-- Remove model targets
--- @param models table|string
--- @param options table|string
function RemoveModelTarget(models, options)
    if Config.Target == 'ox' and GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeModel(models, options)
    elseif Config.Target == 'qb' and GetResourceState('qb-target') == 'started' then
        exports['qb-target']:RemoveTargetModel(models, options)
    end
end
