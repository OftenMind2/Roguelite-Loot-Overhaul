require "AttachmentSystem/AS_Utils"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Classify = AttachmentSystem.Classify or {}

local Classify = AttachmentSystem.Classify
local Utils = AttachmentSystem.Utils

local function hasFirearmSignals(item)
    if Utils.safeCall(item, "isRanged") == true then return true end
    if Utils.safeCall(item, "getAmmoType") then return true end
    if Utils.safeCall(item, "getMagazineType") then return true end
    if tonumber(Utils.safeCall(item, "getMaxAmmo")) and tonumber(Utils.safeCall(item, "getMaxAmmo")) > 0 then return true end
    local scriptItem = Utils.safeCall(item, "getScriptItem")
    if Utils.safeCall(scriptItem, "isRanged") == true then return true end
    if Utils.safeCall(scriptItem, "getAmmoType") then return true end
    local fullType = Utils.lower(Utils.safeCall(item, "getFullType"))
    local category = Utils.lower(Utils.safeCall(item, "getCategory"))
    return Utils.containsText(fullType, "firearm") or Utils.containsText(category, "firearm") or Utils.containsText(category, "gun")
end

local function bodyLocation(item)
    local body = Utils.safeCall(item, "getBodyLocation")
    if body == nil then
        local scriptItem = Utils.safeCall(item, "getScriptItem")
        body = Utils.safeCall(scriptItem, "getBodyLocation")
    end
    return Utils.lower(body)
end

local function classifyClothing(item)
    local body = bodyLocation(item)
    local category = Utils.lower(Utils.safeCall(item, "getCategory"))
    local typeName = Utils.lower(Utils.safeCall(item, "getType"))
    local fullType = Utils.lower(Utils.safeCall(item, "getFullType"))
    local joined = body .. " " .. category .. " " .. typeName .. " " .. fullType

    if Utils.containsText(joined, "shoe") or Utils.containsText(joined, "boot") or Utils.containsText(joined, "feet") then
        return "clothing_shoes"
    end
    if Utils.containsText(joined, "glove") or Utils.containsText(joined, "hands") then
        return "clothing_gloves"
    end
    if Utils.containsText(joined, "hat") or Utils.containsText(joined, "cap") or Utils.containsText(joined, "helmet") or Utils.containsText(joined, "beret") or Utils.containsText(joined, "head") or Utils.containsText(joined, "mask") then
        return "clothing_head"
    end
    if Utils.containsText(joined, "jacket") or Utils.containsText(joined, "coat") or Utils.containsText(joined, "torso") or Utils.containsText(joined, "outer") then
        return "clothing_outer"
    end
    return "clothing_inner"
end

local function classifyDrainable(item)
    local joined = Utils.lower((Utils.safeCall(item, "getFullType") or "") .. " " .. (Utils.safeCall(item, "getType") or "") .. " " .. (Utils.safeCall(item, "getCategory") or ""))
    if Utils.safeCall(item, "canEmitLight") == true or Utils.safeCall(item, "isTorchCone") == true then
        return "light"
    end
    if Utils.containsText(joined, "flashlight") or Utils.containsText(joined, "torch") or Utils.containsText(joined, "battery") or Utils.containsText(joined, "lamp") then
        return "light"
    end
    if Utils.containsText(joined, "bandage") or Utils.containsText(joined, "firstaid") or Utils.containsText(joined, "medical") or Utils.containsText(joined, "pills") then
        return "medical"
    end
    return "generic"
end

local function classifyByText(joined)
    if Utils.containsText(joined, "ammo") or Utils.containsText(joined, "bullet") or Utils.containsText(joined, "round") or Utils.containsText(joined, "cartridge") then
        return "ammo"
    end
    if Utils.containsText(joined, "pen") or Utils.containsText(joined, "pencil") or Utils.containsText(joined, "marker") or Utils.containsText(joined, "crayon") then
        return "stationery"
    end
    if Utils.containsText(joined, "phone") or Utils.containsText(joined, "radio") or Utils.containsText(joined, "cdplayer") or Utils.containsText(joined, "discman") or Utils.containsText(joined, "remote") then
        return "misc_electronic"
    end
    if Utils.containsText(joined, "food") or Utils.containsText(joined, "hotdog") or Utils.containsText(joined, "tomato") or Utils.containsText(joined, "lettuce") or Utils.containsText(joined, "meat") or Utils.containsText(joined, "pop") or Utils.containsText(joined, "beer") then
        return "food"
    end
    if Utils.containsText(joined, "money") or Utils.containsText(joined, "receipt") or Utils.containsText(joined, "straw") or Utils.containsText(joined, "empty") or Utils.containsText(joined, "sponge") or Utils.containsText(joined, "cloth") then
        return "junk"
    end
    return nil
end

local function isMinorPseudoWeapon(item)
    local scriptItem = Utils.safeCall(item, "getScriptItem")
    local joined = Utils.lower((Utils.safeCall(item, "getFullType") or "") .. " " .. (Utils.safeCall(item, "getType") or "") .. " " .. (Utils.safeCall(item, "getDisplayCategory") or "") .. " " .. (Utils.safeCall(scriptItem, "getDisplayCategory") or ""))
    if classifyByText(joined) ~= nil then return true end
    local maxDamage = tonumber(Utils.safeCall(item, "getMaxDamage")) or 0
    local minDamage = tonumber(Utils.safeCall(item, "getMinDamage")) or 0
    local conditionMax = tonumber(Utils.safeCall(item, "getConditionMax")) or 0
    return maxDamage > 0 and maxDamage <= 0.4 and minDamage <= 0.2 and conditionMax <= 5
end

function AttachmentSystem.Classify.classifyItem(item)
    if item == nil then return "generic" end

    local scriptItem = Utils.safeCall(item, "getScriptItem")
    local scriptType = Utils.lower(Utils.safeCall(scriptItem, "getType"))

    local earlyJoined = Utils.lower((Utils.safeCall(item, "getFullType") or "") .. " " .. (Utils.safeCall(item, "getType") or "") .. " " .. (Utils.safeCall(item, "getCategory") or "") .. " " .. scriptType .. " " .. (Utils.safeCall(scriptItem, "getDisplayCategory") or ""))
    local textCategory = classifyByText(earlyJoined)
    if textCategory ~= nil then return textCategory end

    if Utils.isInstance(item, "WeaponPart") then return "weapon_part" end
    if Utils.isInstance(item, "MapItem") then return "map" end
    if Utils.isInstance(item, "Literature") then return "literature" end
    if Utils.isInstance(item, "InventoryContainer") then return "container_bag" end
    if Utils.isInstance(item, "Clothing") then return classifyClothing(item) end
    if Utils.isInstance(item, "HandWeapon") then
        if isMinorPseudoWeapon(item) then return "junk" end
        if hasFirearmSignals(item) then return "weapon_firearm" end
        return "weapon_melee"
    end
    if Utils.isInstance(item, "DrainableComboItem") then return classifyDrainable(item) end

    if scriptType == "weaponpart" then return "weapon_part" end
    if scriptType == "map" then return "map" end
    if scriptType == "literature" then return "literature" end
    if scriptType == "container" then return "container_bag" end
    if scriptType == "clothing" then return classifyClothing(item) end
    if scriptType == "weapon" then
        if isMinorPseudoWeapon(item) then return "junk" end
        if hasFirearmSignals(item) then return "weapon_firearm" end
        return "weapon_melee"
    end
    if scriptType == "drainable" then return classifyDrainable(item) end

    local category = Utils.lower(Utils.safeCall(item, "getCategory"))
    local typeName = Utils.lower(Utils.safeCall(item, "getType"))
    local fullType = Utils.lower(Utils.safeCall(item, "getFullType"))
    local displayCategory = Utils.lower(Utils.safeCall(scriptItem, "getDisplayCategory"))
    local joined = category .. " " .. typeName .. " " .. fullType .. " " .. scriptType .. " " .. displayCategory
    local fallbackTextCategory = classifyByText(joined)
    if fallbackTextCategory ~= nil then return fallbackTextCategory end

    if Utils.containsText(category, "weapon") then
        if hasFirearmSignals(item) then return "weapon_firearm" end
        return "weapon_melee"
    end
    if Utils.containsText(category, "container") or Utils.containsText(joined, "bag") or Utils.containsText(joined, "backpack") then return "container_bag" end
    if Utils.containsText(category, "clothing") then return classifyClothing(item) end
    if Utils.containsText(joined, "map") then return "map" end
    if Utils.containsText(category, "literature") or Utils.containsText(joined, "book") or Utils.containsText(joined, "magazine") then return "literature" end
    if Utils.containsText(joined, "flashlight") or Utils.containsText(joined, "torch") then return "light" end
    if Utils.containsText(joined, "bandage") or Utils.containsText(joined, "medical") or Utils.containsText(joined, "pills") then return "medical" end
    if Utils.containsText(category, "tool") or Utils.containsText(joined, "hammer") or Utils.containsText(joined, "screwdriver") then return "tool" end

    Utils.debug("unknown classification for " .. tostring(Utils.safeCall(item, "getFullType") or Utils.safeCall(item, "getType") or item))
    return "generic"
end
