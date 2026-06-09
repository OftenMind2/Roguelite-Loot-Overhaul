-- =============================================================================
-- AttachmentSystem JSON Configuration Loader
-- Reads and parses configuration tags, makers, lines, nicknames, etc.
-- =============================================================================

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.JSONLoader = AttachmentSystem.JSONLoader or {}

local JSONLoader = AttachmentSystem.JSONLoader
local API = AttachmentSystem.API

local function parseJSON(str)
    if not str or str == "" then return nil end
    local success, result = pcall(function()
        if json and json.parse then
            return json.parse(str)
        elseif dkjson and dkjson.decode then
            return dkjson.decode(str)
        elseif json and json.decode then
            return json.decode(str)
        end
        return nil
    end)
    if success then return result end
    return nil
end

function JSONLoader.loadConfig()
    print("AS: Starting JSON Config Loader...")
    
    local reader = nil
    local successOpen, errOpen = pcall(function()
        reader = getModFileReader("AttachmentSystem", "media/config_tags.json", false)
    end)
    
    if not successOpen or not reader then
        print("AS: Warning - Could not open media/config_tags.json (error: " .. tostring(errOpen) .. ")")
        return false
    end
    
    local lines = {}
    local successRead, errRead = pcall(function()
        local line = reader:readLine()
        while line ~= nil do
            table.insert(lines, line)
            line = reader:readLine()
        end
        reader:close()
    end)
    
    if not successRead then
        print("AS: Error reading media/config_tags.json: " .. tostring(errRead))
        pcall(function() reader:close() end)
        return false
    end
    
    local jsonStr = table.concat(lines, "\n")
    local data = parseJSON(jsonStr)
    if not data then
        print("AS: Error parsing media/config_tags.json JSON. Please check JSON syntax.")
        return false
    end
    
    -- Register tags
    local registeredTags = 0
    if data.tags then
        for tagId, tagDef in pairs(data.tags) do
            if API.registerTag(tagId, tagDef) then
                registeredTags = registeredTags + 1
            end
        end
    end
    
    -- Register makers
    local registeredMakers = 0
    if data.makers then
        for makerId, makerDef in pairs(data.makers) do
            if API.registerMaker(makerId, makerDef) then
                registeredMakers = registeredMakers + 1
            end
        end
    end
    
    -- Register lines
    local registeredLines = 0
    if data.lines then
        for lineId, lineDef in pairs(data.lines) do
            if API.registerLine(lineId, lineDef) then
                registeredLines = registeredLines + 1
            end
        end
    end
    
    -- Register nicknames
    local registeredNicknames = 0
    if data.nicknames then
        for nickId, nickDef in pairs(data.nicknames) do
            if API.registerNickname(nickId, nickDef) then
                registeredNicknames = registeredNicknames + 1
            end
        end
    end
    
    -- Register special profiles
    local registeredProfiles = 0
    if data.specialProfiles then
        for itemId, profileDef in pairs(data.specialProfiles) do
            if API.registerSpecialProfile(itemId, profileDef) then
                registeredProfiles = registeredProfiles + 1
            end
        end
    end
    
    -- Register profile overrides
    local registeredOverrides = 0
    if data.profileOverrides then
        for itemId, overrideDef in pairs(data.profileOverrides) do
            if API.registerProfileOverride(itemId, overrideDef) then
                registeredOverrides = registeredOverrides + 1
            end
        end
    end
    
    -- Register whitelisted items
    local registeredWhitelist = 0
    if data.whitelist then
        for _, itemId in ipairs(data.whitelist) do
            if API.registerWhitelistItem(itemId) then
                registeredWhitelist = registeredWhitelist + 1
            end
        end
    end
    
    -- Register blacklisted items
    local registeredBlacklist = 0
    if data.blacklist then
        for _, itemId in ipairs(data.blacklist) do
            if API.registerBlacklistItem(itemId) then
                registeredBlacklist = registeredBlacklist + 1
            end
        end
    end
    
    print(string.format("AS: JSON Loader finished. Tags: %d, Makers: %d, Lines: %d, Nicknames: %d, Profiles: %d, Overrides: %d, Whitelist: %d, Blacklist: %d",
        registeredTags, registeredMakers, registeredLines, registeredNicknames, registeredProfiles, registeredOverrides, registeredWhitelist, registeredBlacklist))
    return true
end

-- Run loader early
if Events and Events.OnGameBoot then
    Events.OnGameBoot.Add(JSONLoader.loadConfig)
else
    -- Fallback or direct execution if events table not ready
    JSONLoader.loadConfig()
end
