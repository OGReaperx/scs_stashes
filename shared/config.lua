Config = {}

Config.Debug = true

Config.VersionCheck = {
    Enabled = true,
}

Config.Notify = 'lation_ui' -- 'ox' for ox_lib | 'qb' for qb-core | 'lation_ui' for lation_ui
Config.Progressbar = 'lation_ui' -- 'ox' for ox_lib | 'qb' for qb-core | 'lation_ui' for lation_ui
Config.Target = 'ox' -- 'ox' for ox_target | 'qb' for qb-target | 'lation_ui' for lation_ui

Config.Global = {
    DefaultRefreshMinutes = 120,
    RefreshMode = 'timer', -- 'timer' | 'restart'
    AntiSpamMs = 800,
}

-- Location pools per type (vec4: x, y, z, heading).
-- Each stash type references one of these via SpawnLocationKey.
Config.SpawnLocations = {
    barrel = {
        vec4(-791.06, -2271.33, 11.75, 182.46),
        -- vector4(200.0, 500.0, 80.0, 180.0),
        -- Add more coords for your map
    },
    ammo_box = {
        vec4(454.37, -1110.64, 28.19, 78.78),
    },
    weapon_box = {
        vec4(-285.5, -2224.24, 7.91, 237.78),
    },
}

-- Stash type definitions: props, spawn/loot/refresh rules, skillcheck, required item.
Config.StashTypes = {
    barrel = {
        PropClosed = `prop_barrel_01a`, -- closed/lidded barrel
        PropOpen = `prop_barrel_03a`,  -- open-top barrel
        SpawnLocationKey = 'barrel',
        Offset = 0.8,
        StashesToSpawn = 8,
        StashLabel = 'Buried Stash',
        StashSlots = 8,
        StashMaxWeight = 80000,
        FilledSlots = { 3, 8 },

        VisualSpawnDistance = 100.0,
        OpenRadius = 2.0,
        TargetDistance = 1.5,

        RequiredItem = 'lockpick',

        SkillCheck = {
            Enabled = true,
            Difficulty = 'easy',
            Minigame = 'lation_ui', -- 'ox' | 'bl_ui' | 'ps-ui' | 'lation_ui' | 'custom'
        },

        progressBar = {
            Enabled = true,
            Duration = 10, -- in seconds
            Label = 'Opening Stash',
            Description = 'Opening the stash...',
            Icon = 'fa-solid fa-box',
            UseWhileDead = false,
            CanCancel = true,
            Disable = {
                Move = true,
                Car = true,
                Combat = true,
            },
            Anim = {
                dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
                clip = 'machinic_loop_mechandplayer',    
                flag = 1
            }
        },

        SpawnLogic = {
            RefreshOnStart = true,
            RefreshTimerMinutes = 120,
            CleanOnStop = true,
        },

        LootGuaranteed = {
            { name = 'bandage', count = { 1, 3 } },
            { name = 'water', count = { 2, 5 } },
        },

        LootTable = {
            { name = 'lockpick', count = { 1, 2 }, chance = 0.35 },
            { name = 'phone', count = 1, chance = 0.10 },
            { name = 'money', count = { 100, 500 }, chance = 0.50 },
            { name = 'weapon_knife', count = 1, chance = 0.05 },
            { name = 'ammo-9', count = { 10, 30 }, chance = 0.25 },
        },
    },
    ammo_box = {
        PropClosed = `prop_box_ammo07a`,
        PropOpen = `prop_box_ammo07b`,
        SpawnLocationKey = 'ammo_box',
        Offset = 0,
        StashesToSpawn = 8,
        StashLabel = 'Buried Ammo Box',
        StashSlots = 8,
        StashMaxWeight = 80000,
        FilledSlots = { 3, 8 },
        
        VisualSpawnDistance = 100.0,
        OpenRadius = 2.0,
        TargetDistance = 1.5,

        RequiredItem = 'lockpick',

        SkillCheck = {
            Enabled = true,
            Difficulty = 'easy',
            Minigame = 'lation_ui', -- 'ox' | 'bl_ui' | 'ps-ui' | 'lation_ui' | 'custom'
        },

        progressBar = {
            Enabled = true,
            Duration = 10, -- in seconds
            Label = 'Opening Stash',
            Description = 'Opening the stash...',
            Icon = 'fa-solid fa-box',
            UseWhileDead = false,
            CanCancel = true,
            Disable = {
                Move = true,
                Car = true,
                Combat = true,
            },
            Anim = {
                dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
                clip = 'machinic_loop_mechandplayer',    
                flag = 1
            }
        },

        SpawnLogic = {
            RefreshOnStart = true,
            RefreshTimerMinutes = 120,
            CleanOnStop = true,
        },

        LootGuaranteed = {
            { name = 'bandage', count = { 1, 3 } },
            { name = 'water', count = { 2, 5 } },
        },

        LootTable = {
            { name = 'ammo-9', count = { 1, 2 }, chance = 0.35 },
            { name = 'rifle-ammo', count = 1, chance = 0.5 },
            { name = 'smg-ammo', count = { 100, 500 }, chance = 0.25 },
            { name = 'shotgun-ammo', count = { 10, 30 }, chance = 0.10 },
        },
    },
    weapon_box = {
        PropClosed = `xm_prop_x17_chest_closed`,
        PropOpen = `xm_prop_x17_chest_open`,
        SpawnLocationKey = 'weapon_box',
        Offset = 0.05,
        StashesToSpawn = 8,
        StashLabel = 'Buried Weapon Box',
        StashSlots = 8,
        StashMaxWeight = 80000,
        FilledSlots = { 3, 8 },

        VisualSpawnDistance = 100.0,
        OpenRadius = 2.0,
        TargetDistance = 1.5,

        RequiredItem = 'lockpick',

        SkillCheck = {
            Enabled = true,
            Difficulty = 'easy',
            Minigame = 'lation_ui', -- 'ox' | 'bl_ui' | 'ps-ui' | 'lation_ui' | 'custom'
        },

        progressBar = {
            Enabled = true,
            Duration = 10, -- in seconds
            Label = 'Opening Stash',
            Description = 'Opening the stash...',
            Icon = 'fa-solid fa-box',
            UseWhileDead = false,
            CanCancel = true,
            Disable = {
                Move = true,
                Car = true,
            },
            Anim = {
                dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
                clip = 'machinic_loop_mechandplayer',    
                flag = 1
            }
        },

        SpawnLogic = {
            RefreshOnStart = true,
            RefreshTimerMinutes = 120,
            CleanOnStop = true,
        },
        
        LootGuaranteed = {
            { name = 'bandage', count = { 1, 3 } },
            { name = 'water', count = { 2, 5 } },
        },

        LootTable = {
            { name = 'weapon_knife', count = { 1, 2 }, chance = 0.35 },
            { name = 'weapon_pistol', count = 1, chance = 0.20 },
            { name = 'weapon_smg', count = { 100, 500 }, chance = 0.10 },
            { name = 'weapon_shotgun', count = { 10, 30 }, chance = 0.10 },
        },
    },
}

return Config

