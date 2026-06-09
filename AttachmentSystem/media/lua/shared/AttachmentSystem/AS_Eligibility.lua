require "AttachmentSystem/AS_Capabilities"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Eligibility = AttachmentSystem.Eligibility or {}

local Eligibility = AttachmentSystem.Eligibility
local Utils = AttachmentSystem.Utils
local Classify = AttachmentSystem.Classify
local Capabilities = AttachmentSystem.Capabilities

local supportedFull = {
    weapon_melee = true,
    weapon_firearm = true,
    container_bag = true,
    clothing_outer = true,
    clothing_inner = true,
    clothing_shoes = true,
    clothing_gloves = true,
    clothing_head = true,
    tool = true,
    light = true,
    weapon_part = true,
}

local function sandboxAllows(category)
    if Utils.getSandboxOption("EnableAttachmentSystem") == false then return false end
    if category == "medical" then return Utils.getSandboxOption("AffectMedical") == true end
    if category == "ammo" then return Utils.getSandboxOption("AffectAmmo") == true end
    if category == "food" then return Utils.getSandboxOption("AffectFood") == true end
    if category == "generic" or category == "junk" or category == "stationery" or category == "misc_electronic" then
        return Utils.getSandboxOption("AffectGeneric") == true
    end
    if category == "container_bag" then return Utils.getSandboxOption("AffectBags") ~= false end
    if category == "tool" then return Utils.getSandboxOption("AffectTools") ~= false end
    if category == "light" then return Utils.getSandboxOption("AffectLights") ~= false end
    if category == "weapon_melee" or category == "weapon_firearm" or category == "weapon_part" then
        if category == "weapon_firearm" and Utils.getSandboxOption("AffectFirearms") == false then return false end
        return Utils.getSandboxOption("AffectWeapons") ~= false
    end
    if category == "clothing_outer" or category == "clothing_inner" or category == "clothing_shoes" or category == "clothing_gloves" or category == "clothing_head" then
        return Utils.getSandboxOption("AffectClothing") ~= false
    end
    return false
end

local function fullTypeOf(item)
    return Utils.lower(Utils.safeCall(item, "getFullType") or Utils.safeCall(item, "getType") or "")
end

local function isHardExcludedText(item, category)
    local fullType = fullTypeOf(item)
    local categoryText = Utils.lower(Utils.safeCall(item, "getCategory"))
    local joined = fullType .. " " .. categoryText

    if category == "food" or category == "medical" or category == "junk" or category == "stationery" then return true end
    if category == "literature" or category == "map" or category == "generic" or category == "misc_electronic" then return true end
    if Utils.containsText(joined, "ammo") or Utils.containsText(joined, "bullet") or Utils.containsText(joined, "round") then return true end
    if Utils.containsText(joined, "nail") or Utils.containsText(joined, "screw") or Utils.containsText(joined, "seed") then return true end
    if Utils.containsText(joined, "key") or Utils.containsText(joined, "keyring") then return true end
    if Utils.containsText(joined, "money") or Utils.containsText(joined, "receipt") or Utils.containsText(joined, "paper") then return true end
    if Utils.containsText(joined, "thread") or Utils.containsText(joined, "twine") or Utils.containsText(joined, "wire") then return true end

    return false
end

local function familyFor(item, category)
    local fullType = fullTypeOf(item)
    if Utils.containsText(fullType, "fireaxe") then return "axe", "fire_axe" end
    if Utils.containsText(fullType, "axe") then return "axe", nil end
    if Utils.containsText(fullType, "kitchenknife") then return "knife", "kitchen_knife" end
    if Utils.containsText(fullType, "knife") then return "knife", nil end
    if Utils.containsText(fullType, "hammer") then return "hammer", "hammer" end
    if Utils.containsText(fullType, "duffel") then return "duffel_bag", "duffel_bag" end
    if Utils.containsText(fullType, "hikingbag") or Utils.containsText(fullType, "hiking") then return "hiking_bag", "hiking_bag" end
    if Utils.containsText(fullType, "militaryboots") or (Utils.containsText(fullType, "military") and Utils.containsText(fullType, "boot")) then return "boots", "military_boots" end
    if Utils.containsText(fullType, "boot") then return "boots", nil end
    if Utils.containsText(fullType, "shoe") or Utils.containsText(fullType, "sneaker") then return "sneakers", nil end
    if Utils.containsText(fullType, "beret") or Utils.containsText(fullType, "hat") or Utils.containsText(fullType, "cap") or Utils.containsText(fullType, "helmet") then return "headwear", nil end
    if Utils.containsText(fullType, "jacket") then return "jacket", "leather_jacket" end
    if category == "weapon_firearm" then return "firearm", "firearm" end
    if Utils.containsText(fullType, "flashlight") or Utils.containsText(fullType, "torch") then return "flashlight", "flashlight" end
    return category, nil
end

local function applyOverrides(item, result)
    local fullType = Utils.safeCall(item, "getFullType") or Utils.safeCall(item, "getType") or ""
    local override = AttachmentSystem.Config.ProfileOverrides and AttachmentSystem.Config.ProfileOverrides[fullType]
    if override then
        result.category = override.category or result.category
        result.familyProfile = override.familyProfile or result.familyProfile
        result.specialProfile = override.specialProfile or result.specialProfile
        result.attachmentMode = override.attachmentMode or result.attachmentMode
        result.eligibleMode = override.eligibleMode or result.eligibleMode
    end
    if AttachmentSystem.Config.Blacklist and AttachmentSystem.Config.Blacklist[fullType] == true then
        result.eligible = false
        result.attachmentMode = "Excluded"
        result.eligibleMode = "Excluded"
        result.whyExcluded = "blacklist"
        return result
    end
    if AttachmentSystem.Config.Whitelist and AttachmentSystem.Config.Whitelist[fullType] then
        result.eligible = true
        result.attachmentMode = "FullAttachment"
        result.eligibleMode = "FullAttachment"
        result.whyExcluded = nil
        return result
    end
    return result
end

function AttachmentSystem.Eligibility.evaluate(item)
    local result = {
        eligible = false,
        attachmentMode = "Excluded",
        eligibleMode = "Excluded",
        category = "generic",
        capabilities = {},
        whyExcluded = nil,
    }

    if item == nil then
        result.whyExcluded = "nil-item"
        return result
    end

    local category = Classify.classifyItem(item)
    local capabilities = Capabilities.forItem(item, category)
    local familyProfile, specialProfile = familyFor(item, category)
    result.category = category
    result.capabilities = capabilities
    result.familyProfile = familyProfile
    result.specialProfile = specialProfile
    applyOverrides(item, result)
    if result.whyExcluded == "blacklist" then return result end
    category = result.category

    if isHardExcludedText(item, category) then
        result.whyExcluded = "excluded-category"
        return result
    end

    if (capabilities.stackable == true or Utils.isStackableOrConsumable(item) == true) and supportedFull[category] ~= true then
        result.whyExcluded = "stackable"
        return result
    end

    if supportedFull[category] ~= true then
        result.whyExcluded = "unsupported-category"
        return result
    end

    if sandboxAllows(category) ~= true then
        result.whyExcluded = "disabled-by-sandbox"
        return result
    end

    result.eligible = true
    result.attachmentMode = "FullAttachment"
    result.eligibleMode = "FullAttachment"
    result.whyExcluded = nil
    return applyOverrides(item, result)
end
