require "AttachmentSystem/AS_InspectAction"
require "AttachmentSystem/AS_Debug"
require "AttachmentSystem/AS_Localization"
require "AttachmentSystem/AS_Appraisal"
require "AttachmentSystem/AS_SafeMode"
require "AttachmentSystem/AS_DebugUI"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.ContextMenu = AttachmentSystem.ContextMenu or {}

local ContextMenu = AttachmentSystem.ContextMenu
local Utils = AttachmentSystem.Utils
local Loc = AttachmentSystem.Loc
local SafeMode = AttachmentSystem.SafeMode

local function unwrapItem(entry)
    if entry == nil then return nil end
    if entry.getModData then return entry end
    if entry.items and Utils.safeCall(entry.items, "size") then
        return unwrapItem(Utils.safeCall(entry.items, "get", 0))
    end
    if entry.items and type(entry.items) == "table" then
        return unwrapItem(entry.items[1])
    end
    if entry.items and entry.items[1] then
        return unwrapItem(entry.items[1])
    end
    if entry.item then return entry.item end
    return entry
end

local function normalizeItems(items)
    local result = {}
    if type(items) ~= "table" then return result end
    for _, entry in ipairs(items) do
        local item = unwrapItem(entry)
        if item and item.getModData then
            table.insert(result, item)
        end
    end
    return result
end

local function playerByIndex(playerIndex)
    if getSpecificPlayer then
        local ok, playerObj = pcall(getSpecificPlayer, playerIndex)
        if ok then return playerObj end
    end
    return nil
end

local function addDebugOptions(context, item, playerObj)
    if Utils.getSandboxOption("Debug") ~= true then return end
    if SafeMode.isEnabled("DebugActions") == false then return end
    context:addOption("AS: Open Debug UI Panel", item, function(target)
        local ui = ISAttachmentSystemDebugUI:new(100, 100, 420, 500, playerObj or getPlayer(), target)
        ui:initialise()
        ui:addToUIManager()
    end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugPrintData", "AS: Print Data"), item, function(target) AttachmentSystem.Debug.printItem(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugRevealAll", "AS: Reveal All"), item, function(target) AttachmentSystem.Debug.revealAll(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugRerollItem", "AS: Reroll Item"), item, function(target) AttachmentSystem.Debug.reroll(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugClearData", "AS: Clear Item Data"), item, function(target) AttachmentSystem.Debug.clearData(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugForceRare", "AS: Force Rare"), item, function(target) AttachmentSystem.Debug.forceRare(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugForceHiddenFlaw", "AS: Force Hidden Flaw"), item, function(target) AttachmentSystem.Debug.forceHiddenFlaw(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugForceHiddenStrength", "AS: Force Hidden Strength"), item, function(target) AttachmentSystem.Debug.forceHiddenStrength(target) end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugExportRegistry", "AS: Export Item Registry"), item, function() AttachmentSystem.Debug.exportRegistry() end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugPrintLootStats", "AS: Print Loot Stats"), item, function() AttachmentSystem.Debug.printLootStats() end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugValidateLocalization", "AS: Validate Localization"), item, function() AttachmentSystem.Debug.validateLocalization() end)
    context:addOption(Loc.getOrFallback("ContextMenu_AS_DebugRunAudit", "AS: Run Full Audit"), item, function() AttachmentSystem.Debug.runAudit() end)
end

local function createSubMenu(context, item)
    if context == nil or context.addOption == nil or context.addSubMenu == nil or context.getNew == nil then return nil end
    local option = context:addOption(Loc.get("ContextMenu_AS_Submenu"), item, nil)
    local subMenu = context:getNew(context)
    context:addSubMenu(option, subMenu)
    return subMenu
end

function ContextMenu.onFill(playerIndex, context, items)
    if context == nil or context.addOption == nil then return end
    local playerObj = playerByIndex(playerIndex)
    local normalized = normalizeItems(items)
    if #normalized ~= 1 then return end
    local item = normalized[1]
    local data = AttachmentSystem.Generator.initialize(item, "context-menu")
    if data == nil or data.disabledBySandbox == true then return end

    local subMenu = createSubMenu(context, item)
    if subMenu == nil then return end

    local manualMode = Utils.getSandboxOption("ManualAppraisalMode") or Utils.getSandboxOption("EnableManualAppraisal")
    local appraisalAllowed = manualMode ~= "Disabled"
    if manualMode == "DebugOnly" and Utils.getSandboxOption("Debug") ~= true then appraisalAllowed = false end
    if appraisalAllowed and Utils.getSandboxOption("EnableInspection") ~= false and SafeMode.isEnabled("Appraisal") ~= false then
        subMenu:addOption(Loc.get("ContextMenu_AS_AppraiseItem"), item, function(target)
            AttachmentSystem.Inspect.queue(playerObj, target)
        end)
        subMenu:addOption(Loc.getOrFallback("ContextMenu_AS_WorkbenchAppraise", "Workbench Appraisal"), item, function(target)
            AttachmentSystem.Appraisal.appraise(playerObj, target, "Workbench")
        end)
        subMenu:addOption(Loc.getOrFallback("ContextMenu_AS_RepairReveal", "Check After Repair"), item, function(target)
            AttachmentSystem.Appraisal.repairReveal(playerObj, target)
        end)
    end
    addDebugOptions(subMenu, item, playerObj)
end

if Events and Events.OnFillInventoryObjectContextMenu then
    Events.OnFillInventoryObjectContextMenu.Add(ContextMenu.onFill)
end
