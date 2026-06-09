require "AttachmentSystem/AS_Utils"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Rarity = AttachmentSystem.Rarity or {}

local Rarity = AttachmentSystem.Rarity
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils

local function adjustedRarities(category)
    local rarityMultiplier = tonumber(Utils.getSandboxOption("RarityMultiplier")) or 1.0
    local exceptionalMultiplier = tonumber(Utils.getSandboxOption("RareChanceMultiplier")) or tonumber(Utils.getSandboxOption("ExceptionalChanceMultiplier")) or 1.0
    local profileKey = Config.CategoryRarityProfile and Config.CategoryRarityProfile[category] or "full"
    local source = (Config.RarityProfiles and Config.RarityProfiles[profileKey]) or Config.Rarities
    local result = {}
    for _, row in ipairs(source) do
        local copy = { key = row.key, weight = row.weight, exceptional = row.exceptional }
        if row.key == "Good" or row.key == "Rare" then
            copy.weight = copy.weight * rarityMultiplier
        end
        if row.exceptional then
            copy.weight = copy.weight * rarityMultiplier * exceptionalMultiplier
        end
        table.insert(result, copy)
    end
    return result
end

function Rarity.roll(category)
    if Utils.getSandboxOption("EnableRarity") == false or Utils.getSandboxOption("EnableRaritySystem") == false then
        return {
            rarity = "Common",
            displayRarity = "Common",
            isRisky = false,
            suspicious = false,
            highPotential = false,
        }
    end

    local picked = Utils.weightedPick(adjustedRarities(category))
    local rarity = picked and picked.key or "Common"
    local profileKey = Config.CategoryRarityProfile and Config.CategoryRarityProfile[category] or "full"
    local goodPlus = rarity == "Good" or rarity == "Rare" or rarity == "Exceptional" or rarity == "Unique"
    local isRisky = profileKey == "full" and goodPlus and Utils.rollPercent(7)
    local suspicious = Utils.rollPercent(10)
    local highPotential = (rarity == "Worn" or rarity == "Common") and Utils.rollPercent(8)

    return {
        rarity = isRisky and "Risky" or rarity,
        baseRarity = rarity,
        displayRarity = isRisky and "Risky" or rarity,
        isRisky = isRisky,
        suspicious = suspicious,
        highPotential = highPotential,
    }
end

function Rarity.ruleFor(rarity)
    return Config.RarityRules[rarity] or Config.RarityRules.Common
end
