--[[
    OpenGather — client (v2.0, performance-optimized)
    Visuals + input only. Asks the server for rewards; never grants them.

    Performance design:
      - Player ped/coords cached on a slow thread (not read every frame).
      - A SLOW filter thread (500ms) builds a tiny list of nearby points.
      - A FAST draw thread only runs while something is nearby; it idles at 500ms otherwise.
      - Hot-path natives are localized.
    Result: typically ~0.00-0.02ms idle on resmon.
]]

-- localize hot natives
local DrawMarker             = DrawMarker
local IsControlJustReleased  = IsControlJustReleased
local Wait                   = Wait

local busy     = false
local hasOxLib = GetResourceState('ox_lib') == 'started'

-- cached player state (refreshed on a slow thread instead of every frame)
local pPed    = PlayerPedId()
local pCoords = GetEntityCoords(pPed)

CreateThread(function()
    while true do
        pPed    = PlayerPedId()
        pCoords = GetEntityCoords(pPed)
        Wait(250)
    end
end)

local function showHelp(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local function makeBlip(coords, b)
    if not b.enabled then return end
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, b.sprite)
    SetBlipColour(blip, b.color)
    SetBlipScale(blip, b.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(b.name)
    EndTextCommandSetBlipName(blip)
end

local function gatherAction(durationMs)
    RequestAnimDict(Config.Anim.dict)
    local t = GetGameTimer()
    while not HasAnimDictLoaded(Config.Anim.dict) and GetGameTimer() - t < 2000 do Wait(10) end
    TaskPlayAnim(pPed, Config.Anim.dict, Config.Anim.name, 8.0, -8.0, durationMs, 1, 0, false, false, false)

    local completed = true
    if Config.UseProgressBar and hasOxLib then
        local ok, res = pcall(function()
            return exports.ox_lib:progressBar({
                duration = durationMs, label = Config.Text.searching,
                canCancel = true, useWhileDead = false,
                disable = { move = true, combat = true },
            })
        end)
        if ok then completed = (res ~= false) else Wait(durationMs) end
    else
        Wait(durationMs)
    end

    ClearPedTasks(pPed)
    return completed
end

local function collect(index)
    if busy then return end
    busy = true
    if gatherAction(Config.CollectTime) then
        TriggerServerEvent('gatherjob:collect', index)   -- server validates + rewards
    end
    busy = false
end

local function sell()
    if busy then return end
    busy = true
    TriggerServerEvent('gatherjob:sell')                 -- server validates + pays
    busy = false
end

-- unify every interaction point (collect zones + sell point) into one list
local points = {}
CreateThread(function()
    for i, zone in ipairs(Config.CollectZones) do
        points[#points + 1] = {
            coords = zone.coords, marker = Config.Marker, help = Config.Text.collect,
            label = zone.label, icon = 'fa-solid fa-hand', interact = function() collect(i) end,
        }
        makeBlip(zone.coords, Config.Blip)
    end
    points[#points + 1] = {
        coords = Config.SellPoint.coords, marker = Config.SellMarker, help = Config.Text.sell,
        label = Config.SellPoint.label, icon = 'fa-solid fa-dollar-sign', interact = sell,
    }
    makeBlip(Config.SellPoint.coords, Config.SellBlip)
end)

-- ===== ox_target mode =====
local function startTargetMode()
    for i = 1, #points do
        local pt = points[i]
        exports.ox_target:addSphereZone({
            coords = pt.coords, radius = 1.3, debug = false,
            options = {{ name = 'opengather_' .. i, icon = pt.icon, label = pt.label, distance = 2.0, onSelect = pt.interact }},
        })
    end
end

-- ===== marker mode: slow filter thread + fast draw thread =====
local nearby = {}

local function startMarkerMode()
    -- SLOW: build the tiny list of points within draw distance
    CreateThread(function()
        local drawDist = Config.MarkerDrawDistance
        while true do
            local coords = pCoords
            local list = {}
            for i = 1, #points do
                local pt = points[i]
                if #(coords - pt.coords) < drawDist then
                    list[#list + 1] = pt
                end
            end
            nearby = list
            Wait(500)
        end
    end)

    -- FAST: only active while something is nearby; idles otherwise
    CreateThread(function()
        local interactDist = Config.InteractDistance
        while true do
            local n = nearby
            local count = #n
            if count > 0 then
                local coords = pCoords
                for i = 1, count do
                    local pt = n[i]
                    local m  = pt.marker
                    DrawMarker(m.type, pt.coords.x, pt.coords.y, pt.coords.z, 0.0,0.0,0.0, 0.0,0.0,0.0,
                        m.size.x, m.size.y, m.size.z, m.color.r, m.color.g, m.color.b, m.color.a, false, false, 2, false, nil, nil, false)
                    if #(coords - pt.coords) < interactDist then
                        showHelp(pt.help)
                        if IsControlJustReleased(0, 38) then pt.interact() end
                    end
                end
                Wait(0)
            else
                Wait(500)
            end
        end
    end)
end

CreateThread(function()
    while #points == 0 do Wait(50) end   -- wait for points to populate
    if Config.UseTarget and GetResourceState('ox_target') == 'started' then
        startTargetMode()
    else
        if Config.UseTarget then
            print('^3[OpenGather] UseTarget is on but ox_target is not started — using markers.^7')
        end
        startMarkerMode()
    end
end)

RegisterNetEvent('gatherjob:notify', function(msg) Bridge.Notify(msg) end)
