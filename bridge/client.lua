Bridge = Bridge or {}

CreateThread(function()
    local fw = Bridge.Framework

    if fw == 'qb' or fw == 'qbx' then
        local QBCore = exports['qb-core']:GetCoreObject()

        function Bridge.GetPlayerData()
            local pd = QBCore.Functions.GetPlayerData()
            if not pd or not pd.citizenid then return nil end

            return {
                identifier = pd.citizenid,
                name = ('%s %s'):format(pd.charinfo.firstname, pd.charinfo.lastname),
                job = {
                    name = pd.job.name,
                    label = pd.job.label,
                    grade = pd.job.grade and pd.job.grade.level or 0,
                    onduty = pd.job.onduty
                }
            }
        end

    elseif fw == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()

        function Bridge.GetPlayerData()
            local pd = ESX.GetPlayerData()
            if not pd or not pd.identifier then return nil end

            return {
                identifier = pd.identifier,
                name = ('%s %s'):format(pd.firstName or '', pd.lastName or ''),
                job = {
                    name = pd.job and pd.job.name or 'unemployed',
                    label = pd.job and pd.job.label or 'Desempregado',
                    grade = pd.job and pd.job.grade or 0,
                    onduty = true
                }
            }
        end

    else
        function Bridge.GetPlayerData()
            return {
                identifier = ('src:%s'):format(GetPlayerServerId(PlayerId())),
                name = GetPlayerName(PlayerId()),
                job = { name = 'civilian', label = 'Civil', grade = 0, onduty = true }
            }
        end
    end

    function Bridge.Notify(msg, kind)
        if GetResourceState('ox_lib') == 'started' then
            lib.notify({
                description = msg,
                type = kind or 'inform'
            })
        elseif fw == 'qb' or fw == 'qbx' then
            TriggerEvent('QBCore:Notify', msg, kind == 'error' and 'error' or 'primary')
        elseif fw == 'esx' then
            TriggerEvent('esx:showNotification', msg)
        else
            BeginTextCommandThefeedPost('STRING')
            AddTextComponentSubstringPlayerName(msg)
            EndTextCommandThefeedPostTicker(false, true)
        end
    end

    Utils.Debug('Bridge client initialized with: %s', fw)
end)