--[[
    OpenGather — config  (v2.0)
    A free, open-source gather -> sell job for FiveM. ESX + QBCore + Qbox.
    The whole loop is config-driven: reskin into recycling / fishing / mining /
    fruit-picking / herb-gathering by editing only this file.
]]

Config = {}

-- 'esx' or 'qb'
Config.Framework = 'esx'

-- QUICK TEST MODE: false = no item needed (counts tracked server-side). Flip true for real items.
Config.UseItems = false

-- Interaction style:
--   false = markers + press E (ZERO dependencies — runs anywhere)
--   true  = ox_target eye-targeting (auto-falls back to markers if ox_target is missing)
Config.UseTarget = false

-- Optional ox_lib progress bar during gathering (requires ox_lib). Safe to leave off.
Config.UseProgressBar = false

-- Job restriction (turn on once selling to RP servers)
Config.RequireJob = false
Config.JobName    = 'recycler'

-- ANTI-CHEAT: server re-checks the player is actually near the zone before paying out.
Config.ServerDistanceCheck = true
Config.MaxInteractDistance = 5.0   -- generous tolerance for latency

-- ===================== WHAT YOU FIND (per zone) =====================
Config.CollectZones = {
    {
        coords = vector3(2434.6, 3054.5, 48.1),
        label  = 'Search the scrap pile',
        loot = {
            { item = 'scrap_metal', chance = 75, min = 1, max = 3 },
            { item = 'copper',      chance = 25, min = 1, max = 2 },
        },
    },
    {
        coords = vector3(2447.3, 3068.9, 48.1),
        label  = 'Search the wreck',
        loot = {
            { item = 'scrap_metal', chance = 70, min = 1, max = 4 },
            { item = 'aluminum',    chance = 30, min = 1, max = 2 },
        },
    },
    {
        coords = vector3(2419.8, 3079.2, 48.2),
        label  = 'Search the bins',
        loot = {
            { item = 'scrap_metal', chance = 80, min = 1, max = 2 },
            { item = 'copper',      chance = 15, min = 1, max = 1 },
            { item = 'aluminum',    chance = 15, min = 1, max = 2 },
        },
    },
}

-- ===================== WHAT IT SELLS FOR (global, per unit) =====================
Config.SellPrices = {
    scrap_metal = { min = 6,  max = 10 },
    copper      = { min = 18, max = 28 },
    aluminum    = { min = 12, max = 20 },
}
Config.SellPoint = { coords = vector3(2333.7, 3126.5, 48.2), label = 'Sell materials' }

-- Display names for items (used in notifications so they read "Scrap Metal", not "scrap_metal")
Config.ItemLabels = {
    scrap_metal = 'Scrap Metal',
    copper      = 'Copper',
    aluminum    = 'Aluminum',
}

-- ===================== FEEL =====================
Config.CollectCooldown = 5            -- seconds between successful searches
Config.CollectTime     = 4000         -- ms gather takes
Config.Anim = { dict = 'amb@prop_human_bum_bin@idle_a', name = 'idle_a' }

-- ===================== MARKERS (used when UseTarget = false) =====================
Config.MarkerDrawDistance = 20.0
Config.InteractDistance   = 1.5
Config.Marker     = { type = 1, size = vector3(1.5, 1.5, 1.0), color = { r = 255, g = 200, b = 0,   a = 120 } }
Config.SellMarker = { type = 1, size = vector3(1.8, 1.8, 1.0), color = { r = 0,   g = 200, b = 100, a = 120 } }

-- ===================== BLIPS =====================
Config.Blip     = { enabled = true, sprite = 365, color = 5, scale = 0.8, name = 'Scrap Collection' }
Config.SellBlip = { enabled = true, sprite = 500, color = 2, scale = 0.8, name = 'Scrap Yard (Sell)' }

-- ===================== TEXT =====================
Config.Text = {
    collect      = 'Press ~INPUT_PICKUP~ to search',
    sell         = 'Press ~INPUT_PICKUP~ to sell materials',
    searching    = 'Searching...',
    collected    = 'You found %sx %s',
    sold         = 'Sold your materials for $%s',
    foundNothing = 'You found nothing this time...',
    nothingToSell= 'You have nothing to sell',
    cooldown     = 'Catch your breath before searching again',
    wrongJob     = 'You need to be a recycler for this',
    tooFar       = 'You are too far away',
}
