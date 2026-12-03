Bridge = Bridge or {}
Bridge.Framework = nil

local function detectFramework()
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

CreateThread(function()
    local fw = detectFramework()
    Bridge.Framework = fw

    if fw == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()

        function Bridge.GetPlayer(src)
            return QBCore.Functions.GetPlayer(src)
        end

        function Bridge.GetIdentifier(src)
            local p = QBCore.Functions.GetPlayer(src)
            return p and p.PlayerData.citizenid or nil
        end

        function Bridge.GetName(src)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return GetPlayerName(src) end
            return ('%s %s'):format(p.PlayerData.charinfo.firstname, p.PlayerData.charinfo.lastname)
        end

        function Bridge.AddMoney(src, amount, account)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            account = account or 'cash'
            if account == 'bank' then
                return p.Functions.AddMoney('bank', amount, 'courier-contract')
            end
            return p.Functions.AddMoney('cash', amount, 'courier-contract')
        end

        function Bridge.AddItem(src, item, count)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            return p.Functions.AddItem(item, count)
        end

    elseif fw == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()

        function Bridge.GetPlayer(src)
            return ESX.GetPlayerFromId(src)
        end

        function Bridge.GetIdentifier(src)
            local xPlayer = ESX.GetPlayerFromId(src)
            return xPlayer and xPlayer.identifier or nil
        end

        function Bridge.GetName(src)
            local xPlayer = ESX.GetPlayerFromId(src)
            return xPlayer and xPlayer.getName() or GetPlayerName(src)
        end

        function Bridge.AddMoney(src, amount, account)
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            if account == 'bank' then
                xPlayer.addAccountMoney('bank', amount)
            else
                xPlayer.addMoney(amount)
            end
            return true
        end

        function Bridge.AddItem(src, item, count)
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            xPlayer.addInventoryItem(item, count)
            return true
        end

    else
        -- Fallback standalone / qbx (adapta qbx exports conforme precisares)
        function Bridge.GetPlayer(src) return src end
        function Bridge.GetIdentifier(src) return ('src:%s'):format(src) end
        function Bridge.GetName(src) return GetPlayerName(src) or ('Player %s'):format(src) end
        function Bridge.AddMoney(src, amount, account)
            print(('[yoda-courier-contracts][standalone] +%s (%s) for source %s'):format(amount, account or 'cash', src))
            return true
        end
        function Bridge.AddItem(src, item, count)
            print(('[yoda-courier-contracts][standalone] +%sx %s for source %s'):format(count, item, src))
            return true
        end
    end

    print(('[yoda-courier-contracts] Bridge mode initialized with: %s'):format(Bridge.Framework))
end)