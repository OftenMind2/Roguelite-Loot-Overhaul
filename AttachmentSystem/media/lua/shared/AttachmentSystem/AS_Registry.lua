require "AttachmentSystem/AS_Eligibility"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Registry = AttachmentSystem.Registry or {}

local Registry = AttachmentSystem.Registry
local Utils = AttachmentSystem.Utils
local Eligibility = AttachmentSystem.Eligibility

local function capsToText(capabilities)
    local result = {}
    for key, value in pairs(capabilities or {}) do
        if value == true then table.insert(result, key) end
    end
    table.sort(result)
    return table.concat(result, ",")
end

function Registry.rowForItem(item)
    local info = Eligibility.evaluate(item)
    return {
        fullType = tostring(Utils.safeCall(item, "getFullType") or ""),
        displayName = tostring(Utils.safeCall(item, "getDisplayName") or Utils.safeCall(item, "getName") or ""),
        scriptType = tostring(Utils.safeCall(Utils.safeCall(item, "getScriptItem"), "getType") or ""),
        runtimeClass = tostring(item and item.class or ""),
        category = tostring(info.category),
        familyProfile = tostring(info.familyProfile or ""),
        specialProfile = tostring(info.specialProfile or ""),
        bodyLocation = tostring(Utils.safeCall(item, "getBodyLocation") or ""),
        weight = tostring(Utils.safeCall(item, "getActualWeight") or Utils.safeCall(item, "getWeight") or ""),
        isStackableCandidate = tostring(info.capabilities and info.capabilities.stackable == true),
        capabilities = capsToText(info.capabilities),
        eligibleMode = tostring(info.eligibleMode),
        whyExcluded = tostring(info.whyExcluded or ""),
    }
end

function AttachmentSystem.Registry.export()
    if print then print("[AttachmentSystem] AS: Export Item Registry") end
    if getScriptManager == nil then return false end
    local ok, manager = pcall(getScriptManager)
    if not ok or manager == nil then return false end
    local items = Utils.safeCall(manager, "getAllItems")
    local size = Utils.safeCall(items, "size")
    if tonumber(size) == nil then return false end

    for index = 0, size - 1 do
        local scriptItem = Utils.safeCall(items, "get", index)
        local fullType = Utils.safeCall(scriptItem, "getFullName") or Utils.safeCall(scriptItem, "getFullType") or Utils.safeCall(scriptItem, "getName")
        if print then
            print("[AttachmentSystem][Registry] " .. tostring(fullType))
        end
    end
    return true
end

function Registry.stats()
    local result = {
        processedItems = 0,
        excludedItems = 0,
        byCategory = {},
        byReason = {},
    }
    if getScriptManager == nil then return result end
    local ok, manager = pcall(getScriptManager)
    if not ok or manager == nil then return result end
    local items = Utils.safeCall(manager, "getAllItems")
    local size = tonumber(Utils.safeCall(items, "size"))
    if size == nil then return result end
    for index = 0, size - 1 do
        local item = Utils.safeCall(items, "get", index)
        local info = Eligibility.evaluate(item)
        local category = tostring(info.category or "generic")
        result.byCategory[category] = (result.byCategory[category] or 0) + 1
        if info.eligible == true then
            result.processedItems = result.processedItems + 1
        else
            result.excludedItems = result.excludedItems + 1
            local reason = tostring(info.whyExcluded or "unknown")
            result.byReason[reason] = (result.byReason[reason] or 0) + 1
        end
    end
    return result
end
