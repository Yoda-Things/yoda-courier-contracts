Bridge = Bridge or {}
Bridge.Framework = nil

CreateThread(function()
    if Config and Config.Framework and Config.Framework ~= 'auto' then
        Bridge.Framework = Config.Framework
    elseif GetResourceState('qbx_core') == 'started' then
        Bridge.Framework = 'qbx'
    elseif GetResourceState('qb-core') == 'started' then
        Bridge.Framework = 'qb'
    elseif GetResourceState('es_extended') == 'started' then
        Bridge.Framework = 'esx'
    else
        Bridge.Framework = 'standalone'
    end

    function Bridge.Notify(msg, kind)
        if GetResourceState('ox_lib') == 'started' then
            lib.notify({
                description = msg,
                type = kind or 'inform'
            })
        elseif Bridge.Framework == 'qb' then
            TriggerEvent('QBCore:Notify', msg, kind == 'error' and 'error' or 'primary')
        elseif Bridge.Framework == 'esx' then
            TriggerEvent('esx:showNotification', msg)
        else
            BeginTextCommandThefeedPost('STRING')
            AddTextComponentSubstringPlayerName(msg)
            EndTextCommandThefeedPostTicker(false, true)
        end
    end
end)