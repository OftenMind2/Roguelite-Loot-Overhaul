require "AttachmentSystem/AS_Utils"
require "AttachmentSystem/AS_Capabilities"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Tags = AttachmentSystem.Tags or {}

local Tags = AttachmentSystem.Tags
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils
local Capabilities = AttachmentSystem.Capabilities

local function makePlayerFacingStats(stats)
    local result = {}
    if type(stats) ~= "table" then return result end
    for stat, value in pairs(stats) do
        local labelKey = Config.StatLabels and Config.StatLabels[stat]
        if labelKey and type(value) == "number" then
            table.insert(result, { stat = stat, labelKey = labelKey, value = value })
        end
    end
    table.sort(result, function(a, b) return tostring(a.stat) < tostring(b.stat) end)
    return result
end

local function normalizeDef(tagKey, def)
    if type(def) ~= "table" then return def end
    if def.displayNameKey == nil then def.displayNameKey = "IGUI_AS_Tag_" .. tostring(tagKey) end
    if def.descriptionKey == nil then def.descriptionKey = "IGUI_AS_TagDesc_" .. tostring(tagKey) end
    if def.requires == nil and Config.TagRequirements then def.requires = Config.TagRequirements[tagKey] end
    if def.playerFacingStats == nil then def.playerFacingStats = makePlayerFacingStats(def.stats) end
    return def
end

local function tagMatchesCategory(def, category)
    if def == nil then return false end
    if def.categories == nil then return true end
    return Utils.listContains(def.categories, category)
end

function Tags.canApply(tagKey, category, capabilities)
    local def = Tags.get(tagKey)
    if not tagMatchesCategory(def, category) then return false end
    return Capabilities.hasAll(capabilities, def and def.requires)
end

function Tags.get(tagKey)
    return normalizeDef(tagKey, Config.Tags[tagKey])
end

function Tags.display(tagKey)
    local def = Tags.get(tagKey)
    if AttachmentSystem.Loc and def and def.displayNameKey then
        return AttachmentSystem.Loc.getOrFallback(def.displayNameKey, def.display or tostring(tagKey))
    end
    return (def and def.display) or tostring(tagKey)
end

function Tags.note(tagKey)
    local def = Tags.get(tagKey)
    if AttachmentSystem.Loc and def and def.descriptionKey then
        local translated = AttachmentSystem.Loc.tagDescription(tagKey)
        if translated and translated ~= "" then return translated end
        if AttachmentSystem.Loc.isRussian and AttachmentSystem.Loc.isRussian() then return "" end
        return Config.TagNotes and Config.TagNotes[tagKey] or ""
    end
    return Config.TagNotes and Config.TagNotes[tagKey] or nil
end

function Tags.pool(category, kind, includeHidden, capabilities)
    local result = {}
    local categorySpecific = {}
    local global = {}
    for key, def in pairs(Config.Tags) do
        def = normalizeDef(key, def)
        if Tags.canApply(key, category, capabilities) and def.kind == kind then
            if includeHidden or def.hidden ~= true then
                if def.categories ~= nil then
                    table.insert(categorySpecific, key)
                else
                    table.insert(global, key)
                end
            end
        end
    end
    table.sort(categorySpecific)
    table.sort(global)
    for _, key in ipairs(categorySpecific) do table.insert(result, key) end
    for _, key in ipairs(global) do table.insert(result, key) end
    return result
end

function Tags.hiddenPool(category, capabilities, strengthOnly)
    local result = {}
    for key, def in pairs(Config.Tags) do
        def = normalizeDef(key, def)
        if def.hidden == true and Tags.canApply(key, category, capabilities) then
            if strengthOnly == nil or (def.strength == true) == strengthOnly then
                table.insert(result, key)
            end
        end
    end
    table.sort(result)
    return result
end

function Tags.visiblePool(category, capabilities)
    local result = {}
    for key, def in pairs(Config.Tags) do
        def = normalizeDef(key, def)
        if def.hidden ~= true and Tags.canApply(key, category, capabilities) then
            table.insert(result, key)
        end
    end
    table.sort(result)
    return result
end

function Tags.addRandom(target, category, kind, count, includeHidden, capabilities)
    count = count or 1
    local pool = Tags.pool(category, kind, includeHidden, capabilities)
    local added = 0
    while added < count and #pool > 0 do
        local tag = Utils.randomChoice(pool)
        Utils.removeValue(pool, tag)
        if Utils.addUnique(target, tag) then
            added = added + 1
        end
    end
    return added
end

function Tags.addAnyVisible(target, category, count, capabilities)
    count = count or 1
    local added = 0
    local kinds = { "neutral", "good", "bad" }
    for _, kind in ipairs(kinds) do
        if added >= count then break end
        added = added + Tags.addRandom(target, category, kind, count - added, false, capabilities)
    end
    return added
end

function Tags.addHiddenRandom(target, category, count, capabilities)
    count = count or 1
    local pool = Tags.hiddenPool(category, capabilities, false)
    local added = 0
    while added < count and #pool > 0 do
        local tag = Utils.randomChoice(pool)
        Utils.removeValue(pool, tag)
        if Utils.addUnique(target, tag) then
            added = added + 1
        end
    end
    return added
end

function Tags.addHiddenStrengthRandom(target, category, count, capabilities)
    count = count or 1
    local pool = Tags.hiddenPool(category, capabilities, true)
    local added = 0
    while added < count and #pool > 0 do
        local tag = Utils.randomChoice(pool)
        Utils.removeValue(pool, tag)
        if Utils.addUnique(target, tag) then
            added = added + 1
        end
    end
    return added
end

function Tags.applyStats(stats, tagKey)
    local def = Tags.get(tagKey)
    if def and def.stats then
        Utils.mergeStats(stats, def.stats)
    end
end

function Tags.visibleDisplayList(data, limit)
    local result = {}
    limit = limit or 99
    for _, tagKey in ipairs(data.visibleTags or {}) do
        if #result >= limit then break end
        table.insert(result, Tags.display(tagKey))
    end
    for _, tagKey in ipairs(data.revealedTags or {}) do
        if #result >= limit then break end
        table.insert(result, Tags.display(tagKey))
    end
    return result
end
