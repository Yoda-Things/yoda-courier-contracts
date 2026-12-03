Bridge = Bridge or {}

CreateThread(function()
    local fw = Bridge.Framework

    if fw == 'qb' or fw == 'qbx' then
        local QBCore = exports['qb-core']:GetCoreObject()

        function Bridge.GetPlayerData(src)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return nil end

            local pd = p.PlayerData
            return {
                source = src,
                identifier = pd.citizenid,
                name = ('%s %s'):format(pd.charinfo.firstname, pd.charinfo.lastname),
                job = {
                    name = pd.job.name,
                    label = pd.job.label,
                    grade = pd.job.grade and pd.job.grade.level or 0,
                    onduty = pd.job.onduty
                },
                money = {
                    cash = pd.money.cash or 0,
                    bank = pd.money.bank or 0
                }
            }
        end

        function Bridge.AddMoney(src, amount, account)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            account = (account == 'bank') and 'bank' or 'cash'
            return p.Functions.AddMoney(account, amount, 'courier-contract')
        end

        function Bridge.RemoveMoney(src, amount, account)
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            account = (account == 'bank') and 'bank' or 'cash'
            return p.Functions.RemoveMoney(account, amount, 'courier-contract')
        end

        function Bridge.AddItem(src, item, count, metadata)
            if Bridge.HasOxInventory() then
                return exports.ox_inventory:AddItem(src, item, count, metadata)
            end
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            return p.Functions.AddItem(item, count, false, metadata)
        end

        function Bridge.RemoveItem(src, item, count)
            if Bridge.HasOxInventory() then
                return exports.ox_inventory:RemoveItem(src, item, count)
            end
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            return p.Functions.RemoveItem(item, count)
        end

        function Bridge.HasItem(src, item, count)
            count = count or 1
            if Bridge.HasOxInventory() then
                return (exports.ox_inventory:Search(src, 'count', item) or 0) >= count
            end
            local p = QBCore.Functions.GetPlayer(src)
            if not p then return false end
            local invItem = p.Functions.GetItemByName(item)
            return invItem ~= nil and invItem.amount >= count
        end

    elseif fw == 'esx' then
        local ESX = exports['es_extended']:getSharedObject()

        function Bridge.GetPlayerData(src)
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return nil end

            local job = xPlayer.getJob()
            local bankAccount = xPlayer.getAccount('bank')

            return {
                source = src,
                identifier = xPlayer.identifier,
                name = xPlayer.getName(),
                job = {
                    name = job.name,
                    label = job.label,
                    grade = job.grade or 0,
                    onduty = true
                },
                money = {
                    cash = xPlayer.getMoney() or 0,
                    bank = bankAccount and bankAccount.money or 0
                }
            }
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

        function Bridge.RemoveMoney(src, amount, account)
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            if account == 'bank' then
                if xPlayer.getAccount('bank').money < amount then return false end
                xPlayer.removeAccountMoney('bank', amount)
            else
                if xPlayer.getMoney() < amount then return false end
                xPlayer.removeMoney(amount)
            end
            return true
        end

        function Bridge.AddItem(src, item, count, metadata)
            if Bridge.HasOxInventory() then
                return exports.ox_inventory:AddItem(src, item, count, metadata)
            end
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            xPlayer.addInventoryItem(item, count)
            return true
        end

        function Bridge.RemoveItem(src, item, count)
            if Bridge.HasOxInventory() then
                return exports.ox_inventory:RemoveItem(src, item, count)
            end
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            xPlayer.removeInventoryItem(item, count)
            return true
        end

        function Bridge.HasItem(src, item, count)
            count = count or 1
            if Bridge.HasOxInventory() then
                return (exports.ox_inventory:Search(src, 'count', item) or 0) >= count
            end
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return false end
            local invItem = xPlayer.getInventoryItem(item)
            return invItem ~= nil and invItem.count >= count
        end

    else
        -- Standalone
        function Bridge.GetPlayerData(src)
            if not GetPlayerName(src) then return nil end
            return {
                source = src,
                identifier = ('src:%s'):format(src),
                name = GetPlayerName(src),
                job = { name = 'civilian', label = 'Civil', grade = 0, onduty = true },
                money = { cash = 0, bank = 0 }
            }
        end

        function Bridge.AddMoney(src, amount, account)
            Utils.Debug('[standalone] AddMoney: +%s (%s) -> source %s', amount, account or 'cash', src)
            return true
        end

        function Bridge.RemoveMoney(src, amount, account)
            Utils.Debug('[standalone] RemoveMoney: -%s (%s) -> source %s', amount, account or 'cash', src)
            return true
        end

        function Bridge.AddItem(src, item, count, metadata)
            Utils.Debug('[standalone] AddItem: +%sx %s -> source %s', count, item, src)
            return true
        end

        function Bridge.RemoveItem(src, item, count)
            Utils.Debug('[standalone] RemoveItem: -%sx %s -> source %s', count, item, src)
            return true
        end

        function Bridge.HasItem(src, item, count)
            Utils.Debug('[standalone] HasItem: %sx %s -> source %s (true)', count or 1, item, src)
            return true
        end
    end

    Utils.Debug('Bridge server initialized with: %s (ox_inventory: %s)', fw, tostring(Bridge.HasOxInventory()))
end)