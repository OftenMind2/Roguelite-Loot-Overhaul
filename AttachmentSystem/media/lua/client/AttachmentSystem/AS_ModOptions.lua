-- =============================================================================
-- AttachmentSystem Mod Options Integration
-- Exposes settings inside the game's main Options menu if ModOptions is active.
-- =============================================================================

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.ModOptions = AttachmentSystem.ModOptions or {}

local AS_ModOptions = AttachmentSystem.ModOptions
AS_ModOptions.settings = nil

local function initModOptions()
    if type(ModOptions) ~= "table" or not ModOptions.getInstance then return end
    
    print("AS: Registering Mod Options configuration panel...")
    local settings = ModOptions:getInstance("AttachmentSystem")
    AS_ModOptions.settings = settings
    
    -- Tooltip detail
    local tooltip = settings:addKey("TooltipDetail", "Compact")
    tooltip:setChoices({"Compact", "Detailed", "Debug"}, 1)
    tooltip:setText("Tooltip Detail Level", "How detailed should the item info card be?")
    
    -- Name Mode
    local nameMode = settings:addKey("GeneratedNamesMode", "TooltipOnly")
    nameMode:setChoices({"TooltipOnly", "Prefix", "FullRename"}, 1)
    nameMode:setText("Show Generated Names", "Controls dynamic name adjustments.")
    
    -- Nicknames
    local nicknames = settings:addKey("EnableNicknames", "False")
    nicknames:setChoices({"True", "False"}, 2)
    nicknames:setText("Enable Nicknames", "Allows items to get rare custom nicknames.")
    
    -- Debug Options
    local debugOpt = settings:addKey("Debug", "False")
    debugOpt:setChoices({"True", "False"}, 2)
    debugOpt:setText("Debug Mode", "Enable debug logs and context menu options.")
    
    print("AS: Mod Options registration completed successfully.")
end

Events.OnGameBoot.Add(initModOptions)
