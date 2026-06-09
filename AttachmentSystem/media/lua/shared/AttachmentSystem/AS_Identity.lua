require "AttachmentSystem/AS_Tags"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Identity = AttachmentSystem.Identity or {}

local Identity = AttachmentSystem.Identity
local Config = AttachmentSystem.Config
local Utils = AttachmentSystem.Utils
local Tags = AttachmentSystem.Tags

local function displayFromTable(tableRef, key)
    local row = tableRef and tableRef[key]
    return (row and row.display) or tostring(key or "")
end

local function weightedFromMap(map)
    local rows = {}
    for key, row in pairs(map or {}) do
        table.insert(rows, { key = key, weight = row.weight or 1 })
    end
    local picked = Utils.weightedPick(rows)
    return picked and picked.key or nil
end

local function lineForCategory(category)
    local rows = {}
    for key, row in pairs(Config.Lines or {}) do
        if row.categories == nil or Utils.listContains(row.categories, category) then
            table.insert(rows, { key = key, weight = row.weight or 1 })
        end
    end
    local picked = Utils.weightedPick(rows)
    return picked and picked.key or nil
end

local function rarityIndex(key)
    return (Config.QualityOrder and Config.QualityOrder[key]) or 2
end

local function qualityAt(index)
    local bestKey = "Common"
    local bestDistance = 999
    for key, value in pairs(Config.QualityOrder or {}) do
        local distance = math.abs((tonumber(value) or 0) - index)
        if distance < bestDistance and key ~= "Risky" then
            bestKey = key
            bestDistance = distance
        end
    end
    return bestKey
end

local function addProfileTags(data, profile)
    if data == nil or profile == nil or type(profile.tags) ~= "table" then return end
    for _, tag in ipairs(profile.tags) do
        if Tags.canApply(tag, data.category, data.capabilities) and Utils.rollPercent(45) then
            Utils.addUnique(data.visibleTags, tag)
        end
    end
end

local function addMakerBiasTag(data)
    local maker = Config.Makers and Config.Makers[data.maker]
    if maker == nil or type(maker.tags) ~= "table" then return end
    local rows = {}
    for tag, weight in pairs(maker.tags) do
        if Tags.canApply(tag, data.category, data.capabilities) then
            table.insert(rows, { key = tag, weight = weight })
        end
    end
    local picked = Utils.weightedPick(rows)
    if picked and Utils.rollPercent(35) then
        Utils.addUnique(data.visibleTags, picked.key)
    end
end

function Identity.initialize(data, item)
    if data == nil then return end
    local profile = Config.SpecialProfiles and Config.SpecialProfiles[data.specialProfile or ""]
    data.maker = data.maker or (profile and profile.maker) or weightedFromMap(Config.Makers)
    data.line = data.line or (profile and profile.line) or lineForCategory(data.category)
    data.series = data.series or data.line
    data.currentQuality = data.currentQuality or data.displayRarity or data.rarity or "Common"
    data.potentialQuality = data.potentialQuality or data.currentQuality
    data.lifecycle = data.lifecycle or "Generated"
    data.salvageParts = data.salvageParts or Utils.deepCopy((profile and profile.salvageParts) or (Config.DefaultSalvageParts and Config.DefaultSalvageParts[data.category]) or {})

    addProfileTags(data, profile)
    addMakerBiasTag(data)

    if Utils.listContains(data.visibleTags or {}, "HighPotential") then
        local nextQuality = math.min(6, rarityIndex(data.currentQuality) + 2)
        data.potentialQuality = qualityAt(math.max(rarityIndex(data.potentialQuality), nextQuality))
    end

    data.generatedName = Identity.buildName(data, item)
end

function Identity.buildName(data, item)
    local baseName = data.original and data.original.name
    if baseName == nil or baseName == "" then
        baseName = Utils.safeCall(item, "getDisplayName") or Utils.safeCall(item, "getName") or Utils.safeCall(item, "getType") or "Item"
    end
    local maker = Identity.displayMaker(data)
    local line = Identity.displayLine(data)
    local rarity = data.displayRarity or data.rarity or "Common"
    if AttachmentSystem.Loc and AttachmentSystem.Loc.rarityName then
        rarity = AttachmentSystem.Loc.rarityName(rarity)
    end
    local name = tostring(rarity) .. " " .. tostring(maker) .. " \"" .. tostring(line) .. "\" " .. tostring(baseName)
    if data.nickname ~= nil then
        name = name .. " - " .. Identity.displayNickname(data)
    end
    return name
end

function Identity.nicknameFor(data)
    local rows = {}
    for key, row in pairs(Config.Nicknames or {}) do
        if row.categories == nil or Utils.listContains(row.categories, data.category) then
            table.insert(rows, { key = key, weight = row.weight or 1 })
        end
    end
    local picked = Utils.weightedPick(rows)
    return picked and picked.key or nil
end

function Identity.updateLifecycle(data)
    if data == nil then return end
    local usage = data.usage or {}
    local uses = (tonumber(usage.uses) or 0) + (tonumber(usage.hits) or 0)
    local hours = tonumber(usage.hoursWorn) or 0
    local repairs = tonumber(usage.repairs) or 0

    if data.adaptation == "Trusted" or uses >= 200 or hours >= 96 then
        data.lifecycle = "Trusted"
    elseif data.knowledge == "Proven" or uses >= 35 or hours >= 24 or repairs > 0 then
        data.lifecycle = "Proven"
    elseif data.knowledge == "FieldTested" or uses >= 10 or hours >= 6 then
        data.lifecycle = "Tested"
    elseif uses > 0 or hours > 0 or data.knowledge ~= "Unknown" then
        data.lifecycle = "Handled"
    else
        data.lifecycle = data.lifecycle or "Generated"
    end

    if data.lifecycle == "Trusted" and data.nickname == nil and Utils.getSandboxOption("EnableNicknames") == true then
        data.nickname = Identity.nicknameFor(data)
        data.nicknameReason = "Trusted through use."
        data.lifecycle = "Named"
    end
end

function Identity.displayMaker(data)
    if data == nil or data.maker == nil then return "" end
    if AttachmentSystem.Loc and AttachmentSystem.Loc.makerName then
        return AttachmentSystem.Loc.makerName(data.maker)
    end
    return displayFromTable(Config.Makers, data.maker)
end

function Identity.displayLine(data)
    if data == nil or data.line == nil then return "" end
    if AttachmentSystem.Loc and AttachmentSystem.Loc.lineName then
        return AttachmentSystem.Loc.lineName(data.line)
    end
    return displayFromTable(Config.Lines, data.line)
end

function Identity.displayNickname(data)
    if data == nil or data.nickname == nil then return "" end
    if AttachmentSystem.Loc and AttachmentSystem.Loc.nicknameName then
        return AttachmentSystem.Loc.nicknameName(data.nickname)
    end
    return displayFromTable(Config.Nicknames, data.nickname)
end
