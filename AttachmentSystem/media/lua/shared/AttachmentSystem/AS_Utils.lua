require "AttachmentSystem/AS_Config"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Utils = AttachmentSystem.Utils or {}

local Utils = AttachmentSystem.Utils
local Config = AttachmentSystem.Config

function Utils.deepCopy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local result = {}
    seen[value] = result
    for k, v in pairs(value) do
        result[Utils.deepCopy(k, seen)] = Utils.deepCopy(v, seen)
    end
    return result
end

function Utils.safeCall(obj, methodName, ...)
    if obj == nil or methodName == nil then return nil end
    local method = obj[methodName]
    if type(method) ~= "function" then return nil end
    local ok, result = pcall(method, obj, ...)
    if ok then return result end
    Utils.debug("method failed: " .. tostring(methodName) .. " / " .. tostring(result))
    return nil
end

function Utils.isInstance(obj, className)
    if obj == nil or className == nil then return false end
    if type(instanceof) == "function" then
        local ok, result = pcall(instanceof, obj, className)
        if ok then return result == true end
    end
    return false
end

function Utils.lower(value)
    if value == nil then return "" end
    return string.lower(tostring(value))
end

function Utils.containsText(value, needle)
    value = Utils.lower(value)
    needle = Utils.lower(needle)
    return value ~= "" and needle ~= "" and string.find(value, needle, 1, true) ~= nil
end

function Utils.listContains(list, value)
    if type(list) ~= "table" then return false end
    for _, item in ipairs(list) do
        if item == value then return true end
    end
    return false
end

function Utils.addUnique(list, value)
    if value == nil or Utils.listContains(list, value) then return false end
    table.insert(list, value)
    return true
end

function Utils.removeValue(list, value)
    if type(list) ~= "table" then return end
    for index = #list, 1, -1 do
        if list[index] == value then
            table.remove(list, index)
        end
    end
end

function Utils.weightedPick(rows)
    if type(rows) ~= "table" then return nil end
    local total = 0
    for _, row in ipairs(rows) do
        total = total + math.max(0, tonumber(row.weight) or 0)
    end
    if total <= 0 then return rows[1] end
    local roll = ZombRand and (ZombRand(total) + 1) or math.random(total)
    local cursor = 0
    for _, row in ipairs(rows) do
        cursor = cursor + math.max(0, tonumber(row.weight) or 0)
        if roll <= cursor then return row end
    end
    return rows[#rows]
end

function Utils.rollPercent(chance)
    chance = tonumber(chance) or 0
    if chance <= 0 then return false end
    if chance >= 100 then return true end
    local roll = ZombRand and ZombRand(100) or math.random(0, 99)
    return roll < chance
end

function Utils.randomChoice(list)
    if type(list) ~= "table" or #list == 0 then return nil end
    local index = ZombRand and (ZombRand(#list) + 1) or math.random(#list)
    return list[index]
end

function Utils.mergeStats(target, source)
    if type(target) ~= "table" or type(source) ~= "table" then return target end
    for key, value in pairs(source) do
        local base = target[key]
        if type(value) == "number" then
            if key:sub(-4) == "Mult" then
                target[key] = (tonumber(base) or 1.0) * value
            else
                target[key] = (tonumber(base) or 0) + value
            end
        else
            target[key] = value
        end
    end
    return target
end

function Utils.makeId(item)
    local fullType = Utils.safeCall(item, "getFullType") or Utils.safeCall(item, "getType") or "UnknownItem"
    local timePart = tostring(getTimestamp and getTimestamp() or os.time())
    local roll = tostring(ZombRand and ZombRand(1000000000) or math.random(1, 1000000000))
    return tostring(fullType) .. ":" .. timePart .. ":" .. roll
end

function Utils.getSandboxOption(name)
    if AttachmentSystem.ModOptions and AttachmentSystem.ModOptions.settings then
        local value = AttachmentSystem.ModOptions.settings:getValue(name)
        if value ~= nil then
            if value == "True" or value == true then return true end
            if value == "False" or value == false then return false end
            return value
        end
    end
    local defaults = Config.SandboxDefaults
    local fallback = defaults and defaults[name]
    if SandboxVars and SandboxVars.AttachmentSystem and SandboxVars.AttachmentSystem[name] ~= nil then
        return SandboxVars.AttachmentSystem[name]
    end
    if getSandboxOptions then
        local ok, options = pcall(getSandboxOptions)
        if ok and options then
            local option = Utils.safeCall(options, "getOptionByName", "AttachmentSystem." .. name)
            if option then
                local value = Utils.safeCall(option, "getValue")
                if value ~= nil then return Utils.normalizeSandboxOption(name, value) end
            end
        end
    end
    return fallback
end

function Utils.normalizeSandboxOption(name, value)
    local numeric = tonumber(value)
    if numeric == nil then return value end
    if name == "TooltipDetail" then
        return ({ "Compact", "Detailed", "Debug" })[numeric] or "Compact"
    end
    if name == "ShowStatNumbers" then
        return ({ "Off", "Compact", "Detailed", "Debug" })[numeric] or "Compact"
    end
    if name == "GeneratedNamesMode" or name == "EnableGeneratedNames" then
        return ({ "TooltipOnly", "Prefix", "FullRename" })[numeric] or "TooltipOnly"
    end
    if name == "ManualAppraisalMode" or name == "EnableManualAppraisal" then
        return ({ "Disabled", "SubmenuOnly", "DebugOnly" })[numeric] or "SubmenuOnly"
    end
    if name == "BadTagFrequency" or name == "HiddenPropertyFrequency" or name == "HiddenDefectFrequency" then
        return ({ "Soft", "Normal", "Harsh" })[numeric] or "Normal"
    end
    if name == "AdaptationSpeed" or name == "PassiveRevealSpeed" then
        return ({ "Slow", "Normal", "Fast" })[numeric] or "Normal"
    end
    return value
end

function Utils.debug(message)
    local enabled = false
    if Config and Config.SandboxDefaults then
        enabled = Utils.getSandboxOption("Debug") == true
    end
    if enabled and print then
        print("[AttachmentSystem] " .. tostring(message))
    end
end

function Utils.isCategoryEnabled(category)
    if category == "medical" then return Utils.getSandboxOption("AffectMedical") == true end
    if category == "ammo" then return Utils.getSandboxOption("AffectAmmo") == true end
    if category == "food" then return Utils.getSandboxOption("AffectFood") == true end
    if category == "generic" or category == "junk" or category == "stationery" or category == "misc_electronic" then
        return Utils.getSandboxOption("AffectGeneric") == true
    end
    if category == "literature" or category == "map" then return Utils.getSandboxOption("AffectLiterature") == true end
    if category == "container_bag" then return Utils.getSandboxOption("AffectBags") ~= false end
    if category == "tool" then return Utils.getSandboxOption("AffectTools") ~= false end
    if category == "light" then return Utils.getSandboxOption("AffectLights") ~= false end
    if category == "weapon_melee" or category == "weapon_firearm" or category == "weapon_part" then
        return Utils.getSandboxOption("AffectWeapons") ~= false
    end
    if category == "clothing_outer" or category == "clothing_inner" or category == "clothing_shoes" or category == "clothing_gloves" or category == "clothing_head" then
        return Utils.getSandboxOption("AffectClothing") ~= false
    end
    return true
end

function Utils.isStackableOrConsumable(item)
    if item == nil then return true end

    local category = Utils.lower(Utils.safeCall(item, "getCategory"))
    local fullType = Utils.lower(Utils.safeCall(item, "getFullType"))
    local typeName = Utils.lower(Utils.safeCall(item, "getType"))
    local joined = category .. " " .. fullType .. " " .. typeName

    if Utils.safeCall(item, "isCanBandage") == true then return true end
    if Utils.safeCall(item, "isAlcoholic") == true then return true end
    if Utils.safeCall(item, "isFood") == true then return true end
    if Utils.isInstance(item, "Food") then return true end

    if tonumber(Utils.safeCall(item, "getCount")) and tonumber(Utils.safeCall(item, "getCount")) > 1 then return true end
    if tonumber(Utils.safeCall(item, "getUses")) and tonumber(Utils.safeCall(item, "getUses")) > 1 then return true end
    if tonumber(Utils.safeCall(item, "getDrainableUsesInt")) and tonumber(Utils.safeCall(item, "getDrainableUsesInt")) > 1 then return true end

    if Utils.containsText(category, "food") or Utils.containsText(category, "ammo") then return true end
    if Utils.containsText(joined, "bullet") or Utils.containsText(joined, "round") or Utils.containsText(joined, "ammo") or Utils.containsText(joined, "magazine") then return true end
    if Utils.containsText(joined, "money") or Utils.containsText(joined, "receipt") or Utils.containsText(joined, "sheetpaper") then return true end
    if Utils.containsText(joined, "pop") or Utils.containsText(joined, "beer") or Utils.containsText(joined, "water") then return true end

    return false
end
