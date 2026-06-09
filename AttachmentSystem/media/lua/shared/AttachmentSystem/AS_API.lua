-- =============================================================================
-- AttachmentSystem Developer API Framework
-- Exposes clean methods for other mods to add tags, items, makers, lines, etc.
-- =============================================================================

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.API = AttachmentSystem.API or {}

local API = AttachmentSystem.API
local Config = AttachmentSystem.Config

-- Safely verify that configuration exists
local function ensureConfig()
    if not AttachmentSystem.Config then
        AttachmentSystem.Config = {}
    end
    Config = AttachmentSystem.Config
    Config.Tags = Config.Tags or {}
    Config.Makers = Config.Makers or {}
    Config.Lines = Config.Lines or {}
    Config.Nicknames = Config.Nicknames or {}
    Config.SpecialProfiles = Config.SpecialProfiles or {}
    Config.ProfileOverrides = Config.ProfileOverrides or {}
    Config.Whitelist = Config.Whitelist or {}
    Config.Blacklist = Config.Blacklist or {}
    Config.TagNotes = Config.TagNotes or {}
end

--- Registers a new gameplay property tag.
--- @param tagId string Unique identifier for the tag (e.g. "MyCustomTag")
--- @param tagDef table Definition of the tag (kind, display, stats, categories, hidden, etc.)
function API.registerTag(tagId, tagDef)
    if not tagId or type(tagDef) ~= "table" then return false end
    ensureConfig()
    
    -- Insert into Tags configuration
    Config.Tags[tagId] = tagDef
    
    -- Store tag description note if provided
    if tagDef.note then
        Config.TagNotes[tagId] = tagDef.note
    end
    
    return true
end

--- Registers a new manufacturer/maker.
--- @param makerId string Unique identifier (e.g. "MyModMaker")
--- @param makerDef table Definition (display, weight, tags)
function API.registerMaker(makerId, makerDef)
    if not makerId or type(makerDef) ~= "table" then return false end
    ensureConfig()
    Config.Makers[makerId] = makerDef
    return true
end

--- Registers a new product line.
--- @param lineId string Unique identifier (e.g. "MyModLine")
--- @param lineDef table Definition (display, categories, weight)
function API.registerLine(lineId, lineDef)
    if not lineId or type(lineDef) ~= "table" then return false end
    ensureConfig()
    Config.Lines[lineId] = lineDef
    return true
end

--- Registers a new nickname.
--- @param nicknameId string Unique identifier
--- @param nicknameDef table Definition (display, categories, weight)
function API.registerNickname(nicknameId, nicknameDef)
    if not nicknameId or type(nicknameDef) ~= "table" then return false end
    ensureConfig()
    Config.Nicknames[nicknameId] = nicknameDef
    return true
end

--- Registers a specific item profile (like fire_axe, military_boots, etc.)
--- @param itemId string The full type name of the item (e.g. "Base.Axe")
--- @param profileDef table The profile definitions (maker, line, tags, salvageParts)
function API.registerSpecialProfile(itemId, profileDef)
    if not itemId or type(profileDef) ~= "table" then return false end
    ensureConfig()
    Config.SpecialProfiles[itemId] = profileDef
    return true
end

--- Overrides/customizes the eligibility parameters of a specific item type.
--- @param itemId string The full type name of the item (e.g. "Base.BaseballBat")
--- @param overrideDef table Custom overrides (category, familyProfile, specialProfile, attachmentMode, etc.)
function API.registerProfileOverride(itemId, overrideDef)
    if not itemId or type(overrideDef) ~= "table" then return false end
    ensureConfig()
    Config.ProfileOverrides[itemId] = overrideDef
    return true
end

--- Force-enables an item to participate in the Attachment System.
--- @param itemId string The full type name (e.g. "MyMod.CustomSword")
function API.registerWhitelistItem(itemId)
    if not itemId then return false end
    ensureConfig()
    Config.Whitelist[itemId] = true
    if Config.Blacklist[itemId] then
        Config.Blacklist[itemId] = nil
    end
    return true
end

--- Hard-excludes an item from participating in the Attachment System.
--- @param itemId string The full type name (e.g. "Base.Key1")
function API.registerBlacklistItem(itemId)
    if not itemId then return false end
    ensureConfig()
    Config.Blacklist[itemId] = true
    if Config.Whitelist[itemId] then
        Config.Whitelist[itemId] = nil
    end
    return true
end

require "AttachmentSystem/AS_JSONLoader"
require "AttachmentSystem/AS_Network"
