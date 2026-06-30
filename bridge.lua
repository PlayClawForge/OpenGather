--[[
    BRIDGE — framework abstraction.
    Runs on BOTH client and server (shared_script) and branches on IsDuplicityVersion().
    This is why client.lua / server.lua never mention ESX or QBCore directly:
    adding a new framework = editing only this file.
]]

Bridge = {}
local fw = Config.Framework

if not IsDuplicityVersion() then
    ---------------------------------------------------------------------- CLIENT
    if fw == 'esx' then
        ESX = exports['es_extended']:getSharedObject()
        function Bridge.Notify(msg) ESX.ShowNotification(msg) end
        function Bridge.GetJobName()
            local d = ESX.GetPlayerData()
            return (d and d.job and d.job.name) or nil
        end

    elseif fw == 'qb' then
        QBCore = exports['qb-core']:GetCoreObject()
        function Bridge.Notify(msg) QBCore.Functions.Notify(msg) end
        function Bridge.GetJobName()
            local d = QBCore.Functions.GetPlayerData()
            return (d and d.job and d.job.name) or nil
        end
    end

else
    ---------------------------------------------------------------------- SERVER
    if fw == 'esx' then
        ESX = exports['es_extended']:getSharedObject()
        function Bridge.AddMoney(src, amount)
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then xPlayer.addMoney(amount) end
        end
        function Bridge.GetItemCount(src, item)
            local xPlayer = ESX.GetPlayerFromId(src)
            if not xPlayer then return 0 end
            local inv = xPlayer.getInventoryItem(item)
            return (inv and inv.count) or 0
        end
        function Bridge.AddItem(src, item, count)
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then xPlayer.addInventoryItem(item, count) end
        end
        function Bridge.RemoveItem(src, item, count)
            local xPlayer = ESX.GetPlayerFromId(src)
            if xPlayer then xPlayer.removeInventoryItem(item, count) end
        end
        function Bridge.GetJobName(src)
            local xPlayer = ESX.GetPlayerFromId(src)
            return (xPlayer and xPlayer.job and xPlayer.job.name) or nil
        end

    elseif fw == 'qb' then
        QBCore = exports['qb-core']:GetCoreObject()
        function Bridge.AddMoney(src, amount)
            local P = QBCore.Functions.GetPlayer(src)
            if P then P.Functions.AddMoney('cash', amount) end
        end
        function Bridge.GetItemCount(src, item)
            local P = QBCore.Functions.GetPlayer(src)
            if not P then return 0 end
            local it = P.Functions.GetItemByName(item)
            return (it and it.amount) or 0
        end
        function Bridge.AddItem(src, item, count)
            local P = QBCore.Functions.GetPlayer(src)
            if P then P.Functions.AddItem(item, count) end
        end
        function Bridge.RemoveItem(src, item, count)
            local P = QBCore.Functions.GetPlayer(src)
            if P then P.Functions.RemoveItem(item, count) end
        end
        function Bridge.GetJobName(src)
            local P = QBCore.Functions.GetPlayer(src)
            return (P and P.PlayerData.job and P.PlayerData.job.name) or nil
        end
    end
end
