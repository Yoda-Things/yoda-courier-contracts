Config = {}

Config.Debug = true 
Config.Framework = 'auto' -- 'auto', 'qb', 'qbx', 'esx', 'standalone'

Config.BlacklistedJobs = {
    ['police'] = true,
    ['sheriff'] = true,
}

Config.NPC = {
    model = 'g_m_m_chicold_01',
    coords = vec4(707.35, -966.92, 30.41, 180.0), -- Exemplo: zona industrial
    scenario = 'WORLD_HUMAN_CLIPBOARD'
}

Config.Dropoffs = {
    vec3(1196.42, -3253.54, 7.10),
    vec3(-1159.14, -2008.73, 13.18),
    vec3(1532.18, 1728.45, 109.91),
}

Config.Contracts = {
    {
        id = 'vehicle_sport',
        type = 'vehicle', -- 'vehicle' ou 'materials'
        title = 'Encomenda Expresso',
        description = 'Localiza o veículo indicado na folha, rouba-o sem dar nas vistas e entrega-o na doca.',
        vehicles = { 'sultan', 'elegy', 'kuruma', 'tailgater2' },
        spawns = {
            vec4(-47.12, -1096.45, 26.42, 70.0),
            vec4(326.84, -203.19, 54.08, 160.0),
        },
        reward = { min = 1800, max = 2500, account = 'cash' },
        timeLimit = 900, -- 15 minutos em segundos
        minPlayers = 1,
        maxPlayers = 2
    },
    {
        id = 'stolen_electronics',
        type = 'materials',
        title = 'Carga Eletrónica',
        description = 'Recolhe as caixas de componentes no armazém e leva-as até ao recetor.',
        item = 'stolen_components',
        amount = 4, -- Total de caixas a recolher (ótimo para coop)
        pickupZone = vec3(844.12, -2362.88, 30.34),
        propModel = 'prop_cs_cardbox_01',
        reward = { min = 1200, max = 1800, account = 'cash' },
        timeLimit = 720,
        minPlayers = 1,
        maxPlayers = 4
    }
}

