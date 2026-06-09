require "AttachmentSystem/AS_Classify"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Capabilities = AttachmentSystem.Capabilities or {}

local Capabilities = AttachmentSystem.Capabilities
local Utils = AttachmentSystem.Utils
local Classify = AttachmentSystem.Classify

local function set(result, key, value)
    if value == nil then value = true end
    result[key] = value == true
end

local function textBlob(item)
    local scriptItem = Utils.safeCall(item, "getScriptItem")
    return Utils.lower(table.concat({
        tostring(Utils.safeCall(item, "getFullType") or ""),
        tostring(Utils.safeCall(item, "getType") or ""),
        tostring(Utils.safeCall(item, "getCategory") or ""),
        tostring(Utils.safeCall(item, "getDisplayCategory") or ""),
        tostring(Utils.safeCall(scriptItem, "getDisplayCategory") or ""),
    }, " "))
end

function AttachmentSystem.Capabilities.forItem(item, category)
    local result = {}
    if item == nil then
        result.generic = true
        return result
    end

    category = category or Classify.classifyItem(item)
    local blob = textBlob(item)
    local conditionMax = tonumber(Utils.safeCall(item, "getConditionMax")) or 0

    set(result, category, true)
    set(result, "hasCondition", conditionMax > 0)
    set(result, "repairable", conditionMax > 0)
    set(result, "canBeRepaired", conditionMax > 0)
    set(result, "stackable", Utils.isStackableOrConsumable(item))

    if category == "weapon_melee" or category == "weapon_firearm" then
        set(result, "weapon")
        set(result, "canBeEquipped")
    end
    if category == "weapon_melee" then
        set(result, "melee")
        set(result, "hasHandle")
        if Utils.containsText(blob, "knife") or Utils.containsText(blob, "axe") or Utils.containsText(blob, "blade") then
            set(result, "sharp")
        else
            set(result, "blunt")
        end
    end
    if category == "weapon_firearm" then
        set(result, "firearm")
        set(result, "hasAmmo")
    end
    if category == "tool" then
        set(result, "tool")
        set(result, "hasHandle")
        set(result, "canBeEquipped")
    end
    if category == "container_bag" then
        set(result, "container")
        set(result, "carriedContainer")
        set(result, "wearable")
        set(result, "hasCapacity")
        set(result, "canGetWet")
        set(result, "canBeDirty")
    end
    if category == "clothing_outer" or category == "clothing_inner" or category == "clothing_shoes" or category == "clothing_gloves" or category == "clothing_head" then
        set(result, "wearable")
        set(result, "clothing")
        set(result, "canGetWet")
        set(result, "waterSensitive")
        set(result, "canBeDirty")
        set(result, "canBeEquipped")
    end
    if category == "clothing_shoes" then set(result, "shoes") end
    if category == "clothing_gloves" then set(result, "gloves") end
    if category == "clothing_head" then set(result, "headwear") end
    if category == "light" then
        set(result, "electric")
        set(result, "drainable")
        set(result, "lightSource")
        set(result, "hasBattery")
        set(result, "canGetWet")
        set(result, "waterSensitive")
    end
    if category == "generic" or category == "junk" then set(result, "generic") end
    if category == "junk" then set(result, "junk") end

    return result
end

function Capabilities.hasAll(capabilities, required)
    if type(required) ~= "table" or #required == 0 then return true end
    if type(capabilities) ~= "table" then return false end
    for _, key in ipairs(required) do
        if key == "wearable_or_carried" then
            if capabilities.wearable ~= true and capabilities.carriedContainer ~= true then return false end
        elseif capabilities[key] ~= true then
            return false
        end
    end
    return true
end
