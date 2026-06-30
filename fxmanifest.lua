fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'OpenGather'
author 'ClawForge'
description 'OpenGather — a free, open-source configurable gather & sell job. ESX + QBCore + Qbox. Optional ox_target / ox_lib.'
version '2.0.0'
repository 'https://github.com/ClawForge/OpenGather'

-- Optional integrations (only if enabled in config): ox_target, ox_lib. Not hard dependencies.

shared_scripts {
    'config.lua',
    'bridge.lua',
}

client_script 'client.lua'
server_script 'server.lua'
