require "AttachmentSystem/AS_Utils"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.ModData = AttachmentSystem.ModData or {}

local ModData = AttachmentSystem.ModData
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils

local function ensureTable(parent, key)
    if type(parent[key]) ~= "table" then
        parent[key] = {}
    end
    return parent[key]
end

local function fillMissing(target, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = Utils.deepCopy(value)
            else
                fillMissing(target[key], value)
            end
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

function AttachmentSystem.ModData.migrate(data)
    if type(data) ~= "table" then
        data = {}
    end
    local wasInitialized = data.initialized == true
    local oldGenerationVersion = tonumber(data.generationVersion) or 0
    fillMissing(data, AttachmentSystem.Config.DefaultData)
    fillMissing(data.stats, AttachmentSystem.Config.DefaultStats)
    if type(data.hiddenFlaws) ~= "table" then data.hiddenFlaws = {} end
    if type(data.hiddenStrengths) ~= "table" then data.hiddenStrengths = {} end
    if type(data.hiddenTags) == "table" then
        for _, tag in ipairs(data.hiddenTags) do
            local def = AttachmentSystem.Tags and AttachmentSystem.Tags.get and AttachmentSystem.Tags.get(tag)
            if def and def.strength == true then
                Utils.addUnique(data.hiddenStrengths, tag)
            else
                Utils.addUnique(data.hiddenFlaws, tag)
            end
        end
    end
    data.hiddenTags = {}
    for _, tag in ipairs(data.hiddenFlaws) do Utils.addUnique(data.hiddenTags, tag) end
    for _, tag in ipairs(data.hiddenStrengths) do Utils.addUnique(data.hiddenTags, tag) end
    if wasInitialized and oldGenerationVersion < AttachmentSystem.Config.GenerationVersion then
        data.needsRegeneration = true
    end
    data.version = AttachmentSystem.Config.SchemaVersion
    data.generationVersion = AttachmentSystem.Config.GenerationVersion
    return data
end

function AttachmentSystem.ModData.get(item)
    if item == nil then return nil end
    local md = Utils.safeCall(item, "getModData")
    if type(md) ~= "table" then return nil end
    return md.AttachmentSystem
end

function AttachmentSystem.ModData.clear(item)
    if item == nil then return false end
    local md = Utils.safeCall(item, "getModData")
    if type(md) ~= "table" then return false end
    md.AttachmentSystem = nil
    return true
end

function AttachmentSystem.ModData.ensure(item)
    if item == nil then return nil end
    local md = Utils.safeCall(item, "getModData")
    if type(md) ~= "table" then return nil end
    local data = ensureTable(md, "AttachmentSystem")
    return AttachmentSystem.ModData.migrate(data)
end

function AttachmentSystem.ModData.isInitialized(item)
    local data = ModData.get(item)
    return type(data) == "table" and data.initialized == true
end
