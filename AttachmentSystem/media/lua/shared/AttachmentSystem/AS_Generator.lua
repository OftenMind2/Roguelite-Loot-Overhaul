require "AttachmentSystem/AS_Classify"
require "AttachmentSystem/AS_Rarity"
require "AttachmentSystem/AS_Origins"
require "AttachmentSystem/AS_Tags"
require "AttachmentSystem/AS_Effects"
require "AttachmentSystem/AS_Eligibility"
require "AttachmentSystem/AS_Identity"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Generator = AttachmentSystem.Generator or {}

local Generator = AttachmentSystem.Generator
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils
local ModData = AttachmentSystem.ModData
local Classify = AttachmentSystem.Classify
local Rarity = AttachmentSystem.Rarity
local Origins = AttachmentSystem.Origins
local Tags = AttachmentSystem.Tags
local Eligibility = AttachmentSystem.Eligibility
local Identity = AttachmentSystem.Identity

local function hiddenChanceAdjusted(baseChance)
    local setting = Utils.getSandboxOption("HiddenPropertyFrequency") or Utils.getSandboxOption("HiddenDefectFrequency")
    if setting == "Soft" then return math.floor((baseChance or 0) * 0.5) end
    if setting == "Harsh" then return math.floor((baseChance or 0) * 1.6) end
    return baseChance or 0
end

local function badChanceAdjusted(baseChance)
    local setting = Utils.getSandboxOption("BadTagFrequency")
    if setting == "Soft" then return math.floor((baseChance or 0) * 0.5) end
    if setting == "Harsh" then return math.floor((baseChance or 0) * 1.6) end
    return baseChance or 0
end

local function rollTags(data, rarityRoll)
    local rule = Rarity.ruleFor(data.rarity)
    local category = data.category
    data.visibleTags = {}
    data.hiddenTags = {}
    data.hiddenFlaws = {}
    data.hiddenStrengths = {}

    if data.rarity == "Risky" then
        Tags.addRandom(data.visibleTags, category, "good", 1, false, data.capabilities)
        Tags.addRandom(data.visibleTags, category, "bad", 1, false, data.capabilities)
    else
        Tags.addRandom(data.visibleTags, category, "good", rule.good or 0, false, data.capabilities)
        Tags.addRandom(data.visibleTags, category, "bad", rule.bad or 0, false, data.capabilities)
        if rule.extra and rule.extra > 0 then
            Tags.addRandom(data.visibleTags, category, "neutral", rule.extra, false, data.capabilities)
            if #data.visibleTags < ((rule.good or 0) + rule.extra) then
                Tags.addRandom(data.visibleTags, category, "good", 1, false, data.capabilities)
            end
        end
        if Utils.rollPercent(rule.neutralChance or 0) then
            Tags.addRandom(data.visibleTags, category, "neutral", 1, false, data.capabilities)
        end
        if Utils.rollPercent(badChanceAdjusted(rule.badChance or 0)) then
            Tags.addRandom(data.visibleTags, category, "bad", 1, false, data.capabilities)
        end
        if Utils.rollPercent(rule.extraGoodChance or 0) then
            Tags.addRandom(data.visibleTags, category, "good", 1, false, data.capabilities)
        end
    end

    if rarityRoll.suspicious and Tags.canApply("Suspicious", category, data.capabilities) then
        Utils.addUnique(data.visibleTags, "Suspicious")
    end
    if (rarityRoll.highPotential or Utils.rollPercent(rule.highPotentialChance or 0)) and Tags.canApply("HighPotential", category, data.capabilities) then
        Utils.addUnique(data.visibleTags, "HighPotential")
    end

    local originDef = Origins.get(data.origin)
    if originDef and originDef.tags and Utils.rollPercent(35) then
        local originTag = Utils.randomChoice(originDef.tags)
        if Tags.canApply(originTag, category, data.capabilities) then
            Utils.addUnique(data.visibleTags, originTag)
        end
    end

    local hiddenChance = hiddenChanceAdjusted(rule.hiddenChance or 0)
    local defectBonus = data.stats and data.stats.hiddenDefectChance or 0
    if Utils.getSandboxOption("EnableHiddenFlaws") ~= false and Utils.getSandboxOption("EnableHiddenDefects") ~= false and Utils.rollPercent(math.max(0, hiddenChance + defectBonus)) then
        Tags.addHiddenRandom(data.hiddenFlaws, category, 1, data.capabilities)
    end
    if Utils.getSandboxOption("EnableHiddenStrengths") ~= false and Utils.rollPercent(math.max(0, math.floor(hiddenChance * 0.75))) then
        Tags.addHiddenStrengthRandom(data.hiddenStrengths, category, 1, data.capabilities)
    end
    data.hiddenTags = {}
    for _, tag in ipairs(data.hiddenFlaws or {}) do Utils.addUnique(data.hiddenTags, tag) end
    for _, tag in ipairs(data.hiddenStrengths or {}) do Utils.addUnique(data.hiddenTags, tag) end
end

local function ensureMinimumVisibleTags(data)
    data.visibleTags = data.visibleTags or {}
    if #data.visibleTags > 0 then return end

    Tags.addAnyVisible(data.visibleTags, data.category, 1, data.capabilities)
    if #data.visibleTags == 0 then
        local fallback = Config.CategoryFallbackTags and Config.CategoryFallbackTags[data.category]
        if type(fallback) == "table" then
            local pool = Utils.deepCopy(fallback)
            while #pool > 0 and #data.visibleTags == 0 do
                local tag = Utils.randomChoice(pool)
                Utils.removeValue(pool, tag)
                if Tags.canApply(tag, data.category, data.capabilities) then
                    Utils.addUnique(data.visibleTags, tag)
                end
            end
        end
    end
end

local function rebuildStats(data)
    data.stats = Utils.deepCopy(Config.DefaultStats)
    local originDef = Origins.get(data.origin)
    if originDef and originDef.stats then
        Utils.mergeStats(data.stats, originDef.stats)
    end
    for _, tagKey in ipairs(data.visibleTags or {}) do
        Tags.applyStats(data.stats, tagKey)
    end
    for _, tagKey in ipairs(data.revealedTags or {}) do
        Tags.applyStats(data.stats, tagKey)
    end

    -- Apply adaptation modifiers so they persist through scans
    local adaptation = data.adaptation or "None"
    if adaptation == "Trusted" then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.94
        data.stats.useTimeMult = (tonumber(data.stats.useTimeMult) or 1.0) * 0.95
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.94
        data.stats.reliabilityAdd = (tonumber(data.stats.reliabilityAdd) or 0) + 5
    elseif adaptation == "Familiar" then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.96
        data.stats.useTimeMult = (tonumber(data.stats.useTimeMult) or 1.0) * 0.97
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.96
    elseif adaptation == "GettingUsed" then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.98
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.98
    end
end

local function restoreNameIfNeeded(item, data)
    if item == nil or data == nil then return end
    local originalName = data.original and data.original.name
    if originalName and item.setName then
        pcall(item.setName, item, originalName)
        if item.setCustomName then
            pcall(item.setCustomName, item, false)
        end
    end
end

function AttachmentSystem.Generator.initialize(item, context)
    local eligibility = Eligibility.evaluate(item)
    if eligibility == nil or eligibility.eligible ~= true then
        local oldData = ModData.get(item)
        if oldData ~= nil then
            restoreNameIfNeeded(item, oldData)
            ModData.clear(item)
        end
        return nil
    end

    local data = ModData.ensure(item)
    if data == nil then return nil end
    if data.needsRegeneration == true then
        local md = Utils.safeCall(item, "getModData")
        if type(md) == "table" then
            md.AttachmentSystem = nil
            data = ModData.ensure(item)
        end
    end
    if data.initialized == true then
        if data.disabledBySandbox == true and Utils.isCategoryEnabled(data.category) == true then
            data.initialized = false
            data.disabledBySandbox = false
        else
            AttachmentSystem.Effects.applySafe(item, data)
            return data
        end
    end

    if data.initialized == true then
        AttachmentSystem.Effects.applySafe(item, data)
        return data
    end

    data.attachmentMode = eligibility.attachmentMode
    data.eligibleMode = eligibility.eligibleMode
    data.category = eligibility.category
    data.familyProfile = eligibility.familyProfile
    data.specialProfile = eligibility.specialProfile
    data.capabilities = eligibility.capabilities
    data.debug = data.debug or {}
    data.debug.whyEligible = "supported-full-attachment"
    data.debug.whyExcluded = nil

    local rarityRoll = Rarity.roll(data.category)
    data.id = Utils.makeId(item)
    data.rarity = rarityRoll.rarity
    data.displayRarity = rarityRoll.displayRarity
    data.currentQuality = data.displayRarity or data.rarity
    data.potentialQuality = data.currentQuality
    data.origin = Origins.roll(data.category)
    data.knowledge = Config.Knowledge.Unknown
    data.adaptation = Config.Adaptation.None
    data.lifecycle = "Generated"
    data.debugRoll = {
        context = context or "lazy",
        baseRarity = rarityRoll.baseRarity,
        isRisky = rarityRoll.isRisky,
        suspicious = rarityRoll.suspicious,
        highPotential = rarityRoll.highPotential,
    }
    data.generationVersion = Config.GenerationVersion
    data.needsRegeneration = false

    rebuildStats(data)
    rollTags(data, rarityRoll)
    ensureMinimumVisibleTags(data)
    Identity.initialize(data, item)
    ensureMinimumVisibleTags(data)
    rebuildStats(data)

    data.initialized = true
    AttachmentSystem.Effects.applySafe(item, data)

    Utils.debug("initialized " .. tostring(Utils.safeCall(item, "getFullType")) .. " as " .. tostring(data.category) .. " / " .. tostring(data.rarity))
    return data
end

function AttachmentSystem.Generator.rebuildStats(data)
    if data == nil then return nil end
    rebuildStats(data)
    return data.stats
end
