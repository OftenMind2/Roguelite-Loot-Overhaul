require "AttachmentSystem/AS_Generator"
require "AttachmentSystem/AS_Identity"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Appraisal = AttachmentSystem.Appraisal or {}

local Appraisal = AttachmentSystem.Appraisal
local Utils = AttachmentSystem.Utils
local Config = AttachmentSystem.Config
local Tags = AttachmentSystem.Tags
local Loc = AttachmentSystem.Loc
local Identity = AttachmentSystem.Identity

local function say(player, text)
    if player and player.Say then
        pcall(player.Say, player, tostring(text))
    elseif print then
        print("[AttachmentSystem] " .. tostring(text))
    end
end

local function playerHasAppraisalTool(player)
    local inventory = Utils.safeCall(player, "getInventory")
    local items = Utils.safeCall(inventory, "getItems")
    local size = tonumber(Utils.safeCall(items, "size"))
    if size == nil then return false end
    for index = 0, size - 1 do
        local item = Utils.safeCall(items, "get", index)
        local text = Utils.lower(tostring(Utils.safeCall(item, "getFullType") or Utils.safeCall(item, "getType") or ""))
        if Utils.containsText(text, "screwdriver") or Utils.containsText(text, "hammer") or Utils.containsText(text, "needle") or Utils.containsText(text, "glue") then
            return true
        end
    end
    return false
end

local function revealOne(data, strengthOnly)
    local source = strengthOnly and data.hiddenStrengths or data.hiddenFlaws
    if type(source) ~= "table" or #source == 0 then return nil end
    local tag = table.remove(source, 1)
    data.revealedTags = data.revealedTags or {}
    data.knownFlaws = data.knownFlaws or {}
    Utils.addUnique(data.revealedTags, tag)
    local def = Tags.get(tag)
    if def and def.strength ~= true then
        Utils.addUnique(data.knownFlaws, tag)
    end
    return tag
end

local function syncHiddenLegacy(data)
    data.hiddenTags = data.hiddenTags or {}
    data.hiddenFlaws = data.hiddenFlaws or {}
    data.hiddenStrengths = data.hiddenStrengths or {}
    for _, tag in ipairs(data.hiddenTags) do
        local def = Tags.get(tag)
        if def and def.strength == true then
            Utils.addUnique(data.hiddenStrengths, tag)
        else
            Utils.addUnique(data.hiddenFlaws, tag)
        end
    end
    data.hiddenTags = {}
    for _, tag in ipairs(data.hiddenFlaws) do Utils.addUnique(data.hiddenTags, tag) end
    for _, tag in ipairs(data.hiddenStrengths) do Utils.addUnique(data.hiddenTags, tag) end
end

function Appraisal.revealHidden(data, preferStrength)
    if data == nil then return nil end
    syncHiddenLegacy(data)
    local tag = nil
    if preferStrength == true then
        tag = revealOne(data, true) or revealOne(data, false)
    else
        tag = revealOne(data, false) or revealOne(data, true)
    end
    data.hiddenTags = {}
    for _, hidden in ipairs(data.hiddenFlaws or {}) do Utils.addUnique(data.hiddenTags, hidden) end
    for _, hidden in ipairs(data.hiddenStrengths or {}) do Utils.addUnique(data.hiddenTags, hidden) end
    if tag ~= nil then
        AttachmentSystem.Generator.rebuildStats(data)
    end
    return tag
end

function Appraisal.appraise(player, item, mode)
    if isClient() then
        return AttachmentSystem.Network.sendAppraiseItem(player, item, mode)
    end
    local data = AttachmentSystem.Generator.initialize(item, mode or "appraisal")
    if data == nil then return false end
    if mode == "Workbench" and playerHasAppraisalTool(player) ~= true then
        say(player, Loc.get("IGUI_AS_Appraisal_NeedsTool"))
        return false
    end
    data.usage = data.usage or {}
    data.usage.appraisals = (tonumber(data.usage.appraisals) or 0) + 1

    local revealChance = mode == "Workbench" and 85 or 55
    revealChance = revealChance + (tonumber(data.stats and data.stats.fieldRevealChanceAdd) or 0)
    revealChance = revealChance - (tonumber(data.stats and data.stats.inspectDifficultyAdd) or 0)

    if data.knowledge == Config.Knowledge.Unknown then
        data.knowledge = Config.Knowledge.LookedOver
    end

    local tag = nil
    if Utils.rollPercent(revealChance) then
        tag = Appraisal.revealHidden(data, mode == "Workbench")
    end

    if tag ~= nil then
        data.knowledge = Config.Knowledge.Inspected
        data.inspectedNote = Loc.get("IGUI_AS_Appraisal_Revealed") .. ": " .. Tags.display(tag)
        say(player, data.inspectedNote)
    else
        data.knowledge = Config.Knowledge.Inspected
        data.inspectedNote = Loc.get("IGUI_AS_Appraisal_NoReveal")
        say(player, data.inspectedNote)
    end

    Identity.updateLifecycle(data)
    AttachmentSystem.Effects.rebuildEffects(item)
    return true
end

function Appraisal.repairReveal(player, item)
    if isClient() then
        return AttachmentSystem.Network.sendRepairReveal(player, item)
    end
    local data = AttachmentSystem.Generator.initialize(item, "repair-reveal")
    if data == nil then return false end
    data.usage = data.usage or {}
    data.usage.repairs = (tonumber(data.usage.repairs) or 0) + 1

    local tag = Appraisal.revealHidden(data, true)
    if tag == nil and Utils.listContains(data.visibleTags or {}, "HighPotential") then
        data.currentQuality = data.potentialQuality or data.currentQuality
        data.inspectedNote = Loc.get("IGUI_AS_Appraisal_PotentialConfirmed")
    elseif tag ~= nil then
        data.inspectedNote = Loc.get("IGUI_AS_Appraisal_RepairRevealed") .. ": " .. Tags.display(tag)
    else
        data.inspectedNote = Loc.get("IGUI_AS_Appraisal_RepairChecked")
    end

    data.knowledge = Config.Knowledge.Inspected
    Identity.updateLifecycle(data)
    AttachmentSystem.Generator.rebuildStats(data)
    AttachmentSystem.Effects.rebuildEffects(item)
    say(player, data.inspectedNote)
    return true
end
