--[[
    OpenGather — server (source of truth).
    Cooldowns, loot rolls, payouts, and a distance re-check all live here.
    The client only ever asks; the server decides what actually happens.
]]

local cooldowns = {}   -- [src] = GetGameTimer() value when the player may search again
local gathered  = {}   -- [src] = { [item] = count }  (only when UseItems == false)

local function label(item)
    return Config.ItemLabels[item] or item
end

local function nearZone(src, coords)
    if not Config.ServerDistanceCheck then return true end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    return #(GetEntityCoords(ped) - coords) <= Config.MaxInteractDistance
end

RegisterNetEvent('gatherjob:collect', function(zoneIndex)
    local src  = source
    local zone = Config.CollectZones[zoneIndex]
    if not zone then return end                       -- invalid / spoofed index

    if not nearZone(src, zone.coords) then
        return TriggerClientEvent('gatherjob:notify', src, Config.Text.tooFar)
    end
    if Config.RequireJob and Bridge.GetJobName(src) ~= Config.JobName then
        return TriggerClientEvent('gatherjob:notify', src, Config.Text.wrongJob)
    end

    local now = GetGameTimer()
    if cooldowns[src] and now < cooldowns[src] then
        return TriggerClientEvent('gatherjob:notify', src, Config.Text.cooldown)
    end
    cooldowns[src] = now + (Config.CollectCooldown * 1000)

    local foundAny = false
    for _, entry in ipairs(zone.loot) do
        if math.random(100) <= entry.chance then
            local amount = math.random(entry.min, entry.max)
            if Config.UseItems then
                Bridge.AddItem(src, entry.item, amount)
            else
                gathered[src] = gathered[src] or {}
                gathered[src][entry.item] = (gathered[src][entry.item] or 0) + amount
            end
            foundAny = true
            TriggerClientEvent('gatherjob:notify', src, (Config.Text.collected):format(amount, label(entry.item)))
        end
    end
    if not foundAny then
        TriggerClientEvent('gatherjob:notify', src, Config.Text.foundNothing)
    end
end)

RegisterNetEvent('gatherjob:sell', function()
    local src = source
    if not nearZone(src, Config.SellPoint.coords) then
        return TriggerClientEvent('gatherjob:notify', src, Config.Text.tooFar)
    end

    local total = 0
    for item, price in pairs(Config.SellPrices) do
        local count = Config.UseItems and Bridge.GetItemCount(src, item)
            or ((gathered[src] and gathered[src][item]) or 0)
        if count > 0 then
            total = total + (count * math.random(price.min, price.max))
            if Config.UseItems then
                Bridge.RemoveItem(src, item, count)
            else
                gathered[src][item] = 0
            end
        end
    end

    if total <= 0 then
        return TriggerClientEvent('gatherjob:notify', src, Config.Text.nothingToSell)
    end
    Bridge.AddMoney(src, total)
    TriggerClientEvent('gatherjob:notify', src, (Config.Text.sold):format(total))
end)

AddEventHandler('playerDropped', function()
    local src = source
    cooldowns[src] = nil
    gathered[src]  = nil
end)
