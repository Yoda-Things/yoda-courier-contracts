fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'yoda-courier-contracts'
author 'Diogo Silva'
description 'Contracts Job'
version '1.0.0'

dependencies { 'ox_lib' }

shared_scripts {
    '@ox_lib/init.lua',
    'shared/**',
}

server_scripts {
    'server/**',
}

client_scripts {
    'client/**',
}

