require "AttachmentSystem/AS_Generator"
require "AttachmentSystem/AS_Registry"
require "AttachmentSystem/AS_Localization"
require "AttachmentSystem/AS_Appraisal"
require "AttachmentSystem/AS_Identity"
require "AttachmentSystem/AS_Audit"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Debug = AttachmentSystem.Debug or {}

local Debug = AttachmentSystem.Debug
local Utils = AttachmentSystem.Utils
local Tags = AttachmentSystem.Tags
local Registry = AttachmentSystem.Registry
local Loc = AttachmentSystem.Loc
local Appraisal = AttachmentSystem.Appraisal
local Identity = AttachmentSystem.Identity

local function serialize(value, depth)
    depth = depth or 0
    if depth > 3 then return "..." end
    if type(value) ~= "table" then return tostring(value) end
    local parts = {}
    for key, child in pairs(value) do
        table.insert(parts, tostring(key) .. "=" .. serialize(child, depth + 1))
    end
    table.sort(parts)
    return "{" .. table.concat(parts, ", ") .. "}"
end

function AttachmentSystem.Debug.printItem(item)
    local data = AttachmentSystem.Generator.initialize(item, "debug-print")
    print("[AttachmentSystem] " .. serialize(data))
end

function Debug.revealAll(item)
    local data = AttachmentSystem.Generator.initialize(item, "debug-reveal")
    if data == nil then return end
    while Appraisal.revealHidden(data, false) ~= nil do end
    while Appraisal.revealHidden(data, true) ~= nil do end
    data.knowledge = "Inspected"
    data.inspectedNote = "Debug revealed all hidden tags."
    Identity.updateLifecycle(data)
    AttachmentSystem.Generator.rebuildStats(data)
    AttachmentSystem.Effects.rebuildEffects(item)
    Debug.printItem(item)
end

function Debug.reroll(item)
    if item == nil then return end
    local data = AttachmentSystem.ModData.get(item)
    if data then
        AttachmentSystem.Effects.restoreOriginals(item, data)
    end
    local md = Utils.safeCall(item, "getModData")
    if type(md) ~= "table" then return end
    md.AttachmentSystem = nil
    AttachmentSystem.Generator.initialize(item, "debug-reroll")
    Debug.printItem(item)
end

function Debug.clearData(item)
    if item == nil then return end
    local data = AttachmentSystem.ModData.get(item)
    if data then
        AttachmentSystem.Effects.restoreOriginals(item, data)
    end
    AttachmentSystem.ModData.clear(item)
    if print then print("[AttachmentSystem] AS: Clear Item Data") end
end

function Debug.exportRegistry()
    Registry.export()
end

function Debug.forceRare(item)
    local data = AttachmentSystem.Generator.initialize(item, "debug-force-rare")
    if data == nil then return end
    data.rarity = "Rare"
    data.displayRarity = "Rare"
    data.currentQuality = "Rare"
    data.potentialQuality = data.potentialQuality or "Rare"
    Identity.initialize(data, item)
    AttachmentSystem.Generator.rebuildStats(data)
    AttachmentSystem.Effects.rebuildEffects(item)
    Debug.printItem(item)
end

function Debug.forceHiddenFlaw(item)
    local data = AttachmentSystem.Generator.initialize(item, "debug-force-hidden-flaw")
    if data == nil then return end
    Tags.addHiddenRandom(data.hiddenFlaws, data.category, 1, data.capabilities)
    data.hiddenTags = data.hiddenTags or {}
    for _, tag in ipairs(data.hiddenFlaws or {}) do Utils.addUnique(data.hiddenTags, tag) end
    AttachmentSystem.Effects.rebuildEffects(item)
    Debug.printItem(item)
end

function Debug.forceHiddenStrength(item)
    local data = AttachmentSystem.Generator.initialize(item, "debug-force-hidden-strength")
    if data == nil then return end
    Tags.addHiddenStrengthRandom(data.hiddenStrengths, data.category, 1, data.capabilities)
    data.hiddenTags = data.hiddenTags or {}
    for _, tag in ipairs(data.hiddenStrengths or {}) do Utils.addUnique(data.hiddenTags, tag) end
    AttachmentSystem.Effects.rebuildEffects(item)
    Debug.printItem(item)
end

function Debug.printLootStats()
    local stats = Registry.stats()
    if print then print("[AttachmentSystem] AS: Print Loot Stats " .. serialize(stats)) end
end

function Debug.validateLocalization()
    local missing = 0
    local function check(key)
        local value = Loc.get(key)
        if value == key then
            missing = missing + 1
            if print then print("[AttachmentSystem][MissingLoc] " .. tostring(key)) end
        end
    end
    for key, _ in pairs(AttachmentSystem.Config.Tags or {}) do
        check("IGUI_AS_Tag_" .. tostring(key))
        check("IGUI_AS_TagDesc_" .. tostring(key))
    end
    for key, _ in pairs(AttachmentSystem.Config.Origins or {}) do
        check("IGUI_AS_Origin_" .. tostring(key))
    end
    for _, row in ipairs(AttachmentSystem.Config.Rarities or {}) do
        check("IGUI_AS_Rarity_" .. tostring(row.key))
    end
    check("ContextMenu_AS_Submenu")
    check("ContextMenu_AS_AppraiseItem")
    check("ContextMenu_AS_DebugForceRare")
    check("ContextMenu_AS_DebugForceHiddenStrength")
    if print then print("[AttachmentSystem] AS: Validate Localization missing=" .. tostring(missing)) end
end

function Debug.runAudit()
    AttachmentSystem.Audit.printReport()
end

function Debug.tagList(data)
    local result = {}
    for _, tag in ipairs(data.visibleTags or {}) do table.insert(result, Tags.display(tag)) end
    for _, tag in ipairs(data.revealedTags or {}) do table.insert(result, Tags.display(tag)) end
    return table.concat(result, ", ")
end
