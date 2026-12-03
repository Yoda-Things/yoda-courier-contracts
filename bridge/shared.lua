Bridge = Bridge or {}

function Bridge.DetectFramework()
    if Config and Config.Framework and Config.Framework ~= 'auto' then
        return Config.Framework
    end

    if GetResourceState('qbx_core') == 'started' then
        return 'qbx'
    elseif GetResourceState('qb-core') == 'started' then
        return 'qb'
    elseif GetResourceState('es_extended') == 'started' then
        return 'esx'
    end

    return 'standalone'
end

function Bridge.HasOxInventory()
    return GetResourceState('ox_inventory') == 'started'
end

Bridge.Framework = Bridge.DetectFramework()