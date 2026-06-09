require "AttachmentSystem/AS_ModData"
require "AttachmentSystem/AS_Identity"
require "AttachmentSystem/AS_SafeMode"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Effects = AttachmentSystem.Effects or {}

local Effects = AttachmentSystem.Effects
local Utils = AttachmentSystem.Utils
local SafeMode = AttachmentSystem.SafeMode

local function saveOriginal(data, key, value)
    data.original = data.original or {}
    if data.original[key] == nil then
        data.original[key] = value
    end
end

local function buildDisplayName(data, item)
    local baseName = data.original and data.original.name
    if baseName == nil or baseName == "" then
        baseName = Utils.safeCall(item, "getDisplayName") or Utils.safeCall(item, "getName") or Utils.safeCall(item, "getType") or "Item"
        saveOriginal(data, "name", baseName)
    end
    if AttachmentSystem.Identity and AttachmentSystem.Identity.buildName then
        return AttachmentSystem.Identity.buildName(data, item)
    end
    return tostring(data.displayRarity or data.rarity or "Common") .. " " .. tostring(baseName)
end

function Effects.applyDisplayName(item, data)
    if item == nil or data == nil or data.nameApplied == true then return end
    if item.setName == nil then return end
    local mode = Utils.getSandboxOption("GeneratedNamesMode") or Utils.getSandboxOption("EnableGeneratedNames") or "TooltipOnly"
    if mode ~= "FullRename" then
        local originalName = data.original and data.original.name
        if originalName and item.setName then
            pcall(item.setName, item, originalName)
            if item.setCustomName then pcall(item.setCustomName, item, false) end
        end
        data.nameApplied = false
        return
    end

    local name = buildDisplayName(data, item)
    local ok, err = pcall(item.setName, item, name)
    if not ok then
        Utils.debug("setName failed: " .. tostring(err))
        return
    end
    if item.setCustomName then
        pcall(item.setCustomName, item, true)
    end
    data.nameApplied = true
end

function Effects.rebuildEffects(item)
    local data = AttachmentSystem.ModData.get(item)
    if data == nil or type(data.stats) ~= "table" then return end
    data.effectsApplied = false
    data.nameApplied = false
    Effects.applySafe(item, data)
end

function Effects.applySafe(item, data)
    if item == nil or data == nil then return end
    if Utils.isCategoryEnabled(data.category) == false then return end

    Effects.applyDisplayName(item, data)
    if SafeMode.isEnabled("Effects") == false then return end

    if data.effectsApplied == true then return end

    local stats = data.stats or {}
    local weightMult = tonumber(stats.weightMult) or 1.0
    if weightMult ~= 1.0 then
        local originalActual = Utils.safeCall(item, "getActualWeight")
        if tonumber(originalActual) ~= nil and item.setActualWeight then
            saveOriginal(data, "actualWeight", originalActual)
            local ok, err = pcall(item.setActualWeight, item, math.max(0.01, originalActual * weightMult))
            if not ok then Utils.debug("setActualWeight failed: " .. tostring(err)) end
        end
    end

    local lightMult = tonumber(stats.lightRadiusMult) or 1.0
    if lightMult ~= 1.0 then
        local originalLight = Utils.safeCall(item, "getLightDistance")
        if tonumber(originalLight) ~= nil and item.setLightDistance then
            saveOriginal(data, "lightDistance", originalLight)
            local ok, err = pcall(item.setLightDistance, item, math.max(0, originalLight * lightMult))
            if not ok then Utils.debug("setLightDistance failed: " .. tostring(err)) end
        end
    end

    data.effectsApplied = true
end
