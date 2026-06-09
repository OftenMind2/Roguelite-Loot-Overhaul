require "AttachmentSystem/AS_Utils"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Origins = AttachmentSystem.Origins or {}

local Origins = AttachmentSystem.Origins
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils

local categoryBias = {
    weapon_firearm = { Military = 6, GarageKept = 4, Storage = 3 },
    weapon_melee = { GarageKept = 4, RoadWorn = 3, Storage = 3 },
    container_bag = { CorpseWorn = 4, RoadWorn = 3, Domestic = 3 },
    clothing_outer = { CorpseWorn = 3, Domestic = 4, FireDamaged = 2 },
    clothing_inner = { Domestic = 5, CorpseWorn = 2 },
    clothing_shoes = { CorpseWorn = 3, RoadWorn = 4, Military = 2 },
    clothing_gloves = { GarageKept = 3, Domestic = 3, CorpseWorn = 2 },
    tool = { GarageKept = 6, Improvised = 3, Neglected = 3 },
    light = { Storage = 5, GarageKept = 3, Neglected = 2 },
    medical = { Storage = 6, WellKept = 3, Neglected = 2 },
    literature = { Domestic = 4, Storage = 4, FireDamaged = 2 },
    map = { RoadWorn = 4, Storage = 3, Domestic = 3 },
}

function Origins.roll(category)
    local rows = {}
    local bias = categoryBias[category] or {}
    for key, origin in pairs(Config.Origins) do
        table.insert(rows, {
            key = key,
            weight = (origin.weight or 1) + (bias[key] or 0),
        })
    end
    local picked = Utils.weightedPick(rows)
    return picked and picked.key or "Storage"
end

function Origins.get(originKey)
    return Config.Origins[originKey] or Config.Origins.Storage
end
