fx_version 'cerulean'
game 'gta5'
author 'ScytheCode Studios'
description 'scs_stashes - Tarkov style stashes'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/util.lua',
    'client/minigames.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
    'server/version_check.lua',
}

dependencies {
    'ox_lib',
}

lua54 'yes'
