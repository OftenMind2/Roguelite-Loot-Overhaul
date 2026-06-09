require "AttachmentSystem/AS_Generator"
require "AttachmentSystem/AS_Localization"
require "AttachmentSystem/AS_StatsDisplay"
require "AttachmentSystem/AS_Identity"
require "AttachmentSystem/AS_SafeMode"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Tooltip = AttachmentSystem.Tooltip or {}

local Tooltip = AttachmentSystem.Tooltip
local Utils = AttachmentSystem.Utils
local Tags = AttachmentSystem.Tags
local Origins = AttachmentSystem.Origins
local Loc = AttachmentSystem.Loc
local StatsDisplay = AttachmentSystem.StatsDisplay
local Identity = AttachmentSystem.Identity
local SafeMode = AttachmentSystem.SafeMode

local function detailMode()
    return tostring(Utils.getSandboxOption("TooltipDetail") or "Compact")
end

local function isDetailed()
    local mode = detailMode()
    return mode == "Detailed" or mode == "Debug"
end

local function isDebug()
    return detailMode() == "Debug" or Utils.getSandboxOption("ShowDebugInfo") == true
end

local function addLimitedStats(lines, tagKey, limitState)
    if limitState.limit <= 0 then return end
    local statLines = StatsDisplay.linesForTag(tagKey, isDebug())
    for _, line in ipairs(statLines) do
        if limitState.limit <= 0 then break end
        table.insert(lines, line)
        limitState.limit = limitState.limit - 1
    end
end

local function addBonusLines(lines, data)
    local statLimit = isDetailed() and 99 or 4
    local limitState = { limit = statLimit }
    local before = #lines

    local originDef = Origins.get(data.origin or "Storage")
    local originLines = StatsDisplay.linesForStats(originDef and originDef.stats, isDebug())
    for _, line in ipairs(originLines) do
        if limitState.limit <= 0 then break end
        if before == #lines then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Bonuses") .. ":") end
        table.insert(lines, line)
        limitState.limit = limitState.limit - 1
    end

    for _, tagKey in ipairs(data.visibleTags or {}) do
        if limitState.limit <= 0 then break end
        if before == #lines and #StatsDisplay.linesForTag(tagKey, isDebug()) > 0 then
            table.insert(lines, Loc.get("IGUI_AS_Tooltip_Bonuses") .. ":")
        end
        addLimitedStats(lines, tagKey, limitState)
    end
    for _, tagKey in ipairs(data.revealedTags or {}) do
        if limitState.limit <= 0 then break end
        if before == #lines and #StatsDisplay.linesForTag(tagKey, isDebug()) > 0 then
            table.insert(lines, Loc.get("IGUI_AS_Tooltip_Bonuses") .. ":")
        end
        addLimitedStats(lines, tagKey, limitState)
    end
end

local function knownFlawText(data)
    if type(data.knownFlaws) ~= "table" or #data.knownFlaws == 0 then return nil end
    return Tags.display(data.knownFlaws[1])
end

local function addDetailedLines(lines, data)
    if data.maker then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Maker") .. ": " .. Identity.displayMaker(data)) end
    if data.line then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Line") .. ": " .. Identity.displayLine(data)) end
    if data.currentQuality and data.potentialQuality and data.currentQuality ~= data.potentialQuality then
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_Potential") .. ": " .. Loc.rarityName(data.currentQuality) .. " -> " .. Loc.rarityName(data.potentialQuality))
    end
    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Adaptation") .. ": " .. Loc.adaptationName(data.adaptation or "None"))
    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Lifecycle") .. ": " .. Loc.lifecycleName(data.lifecycle or "Generated"))
    if data.inspectedNote then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Note") .. ": " .. tostring(data.inspectedNote)) end
    if data.fieldTestNote then table.insert(lines, Loc.get("IGUI_AS_Tooltip_FieldNote") .. ": " .. tostring(data.fieldTestNote)) end
    if data.nickname then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Nickname") .. ": " .. Identity.displayNickname(data)) end
    if type(data.salvageParts) == "table" and #data.salvageParts > 0 then
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_Salvage") .. ": " .. table.concat(data.salvageParts, ", "))
    end
    local flaw = knownFlawText(data)
    if flaw then table.insert(lines, Loc.get("IGUI_AS_Tooltip_Weakness") .. ": " .. flaw) end
    if Utils.getSandboxOption("ShowTagDescriptions") ~= false then
        for _, tagKey in ipairs(data.visibleTags or {}) do
            local note = Tags.note(tagKey)
            if note and note ~= "" then table.insert(lines, Tags.display(tagKey) .. ": " .. note) end
        end
        for _, tagKey in ipairs(data.revealedTags or {}) do
            local note = Tags.note(tagKey)
            if note and note ~= "" then table.insert(lines, Tags.display(tagKey) .. ": " .. note) end
        end
    end
end

local function linesForData(data)
    local lines = {}
    local visible = Tags.visibleDisplayList(data, isDetailed() and 99 or 3)

    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Attachment"))
    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Quality") .. ": " .. Loc.rarityName(data.displayRarity or data.rarity or "Common"))
    if #visible > 0 then
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_Tags") .. ": " .. table.concat(visible, " • "))
    end
    addBonusLines(lines, data)
    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Origin") .. ": " .. Loc.originName(data.origin or "Storage"))
    table.insert(lines, Loc.get("IGUI_AS_Tooltip_Known") .. ": " .. Loc.knowledgeName(data.knowledge or "Unknown"))

    if isDetailed() then
        addDetailedLines(lines, data)
    end

    if isDebug() then
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_DebugCategory") .. ": " .. tostring(data.category))
        table.insert(lines, "AS id: " .. tostring(data.id))
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_DebugHiddenFlaws") .. ": " .. table.concat(data.hiddenTags or {}, ", "))
        table.insert(lines, Loc.get("IGUI_AS_Tooltip_DebugStats") .. ": cond x" .. tostring(data.stats and data.stats.conditionLossMult) .. ", weight x" .. tostring(data.stats and data.stats.weightMult))
    end

    return lines
end

function AttachmentSystem.Tooltip.linesForItem(item)
    if SafeMode.isEnabled("Tooltips") == false then return nil end
    if item == nil then return nil end
    local data = AttachmentSystem.Generator.initialize(item, "tooltip-panel")
    if data == nil or data.disabledBySandbox == true then return nil end
    return linesForData(data)
end

function AttachmentSystem.Tooltip.render(item, tooltip)
    if SafeMode.isEnabled("Tooltips") == false then return end
    if item == nil or tooltip == nil then return end
    local lines = AttachmentSystem.Tooltip.linesForItem(item)
    if lines == nil or #lines == 0 then return end

    local y = 0
    local width = 240
    if tooltip.getHeight then
        local ok, current = pcall(tooltip.getHeight, tooltip)
        if ok and tonumber(current) then y = current + 4 end
    end
    if tooltip.getWidth then
        local ok, current = pcall(tooltip.getWidth, tooltip)
        if ok and tonumber(current) then width = math.max(width, current) end
    end
    if tooltip.setWidth then pcall(tooltip.setWidth, tooltip, math.max(width, 360)) end

    for index, line in ipairs(lines) do
        local r, g, b = 0.85, 0.85, 0.85
        if index == 1 then r, g, b = 0.60, 0.78, 1.0 end
        if tooltip.DrawText then
            local font = UIFont and UIFont.Small or nil
            local ok = false
            if font ~= nil then ok = pcall(tooltip.DrawText, tooltip, font, tostring(line), 5, y, r, g, b, 1) end
            if not ok then pcall(tooltip.DrawText, tooltip, tostring(line), 5, y, r, g, b, 1) end
        end
        y = y + 16
    end
    if tooltip.setHeight then pcall(tooltip.setHeight, tooltip, y + 4) end
end

function AttachmentSystem.Tooltip.installHook()
    return false
end

local function drawPanelLine(panel, text, x, y, r, g, b)
    if panel == nil or panel.drawText == nil then return end
    pcall(panel.drawText, panel, tostring(text), x, y, r or 0.85, g or 0.85, b or 0.85, 1)
end

function AttachmentSystem.Tooltip.renderPanel(panel)
    if SafeMode.isEnabled("Tooltips") == false or SafeMode.isEnabled("PanelTooltip") == false then return end
    if panel == nil or panel.item == nil then return end
    local lines = AttachmentSystem.Tooltip.linesForItem(panel.item)
    if lines == nil or #lines == 0 then return end

    local oldHeight = tonumber(panel.height) or 0
    local extraHeight = (#lines * 15) + 12
    local width = math.max(tonumber(panel.width) or 0, 380)

    if panel.setWidth then panel:setWidth(width) else panel.width = width end
    if panel.setHeight then panel:setHeight(oldHeight + extraHeight) else panel.height = oldHeight + extraHeight end

    if panel.drawRect then panel:drawRect(0, oldHeight, width, extraHeight, 0.78, 0, 0, 0) end
    if panel.drawRectBorder then panel:drawRectBorder(0, oldHeight, width, extraHeight, 1, 0.35, 0.35, 0.35) end

    local y = oldHeight + 6
    for index, line in ipairs(lines) do
        if index == 1 then
            drawPanelLine(panel, line, 8, y, 0.60, 0.78, 1.0)
        else
            drawPanelLine(panel, line, 8, y, 0.86, 0.86, 0.86)
        end
        y = y + 15
    end
end

function AttachmentSystem.Tooltip.installPanelHook()
    if SafeMode.isEnabled("PanelTooltip") == false then return end
    if ISToolTipInv and ISToolTipInv.render then
        if AttachmentSystem.Tooltip._installedPanelRender == ISToolTipInv.render then return end
        local oldRender = ISToolTipInv.render
        local installed = function(self)
            oldRender(self)
            AttachmentSystem.Tooltip.renderPanel(self)
        end
        AttachmentSystem.Tooltip._oldPanelRender = oldRender
        AttachmentSystem.Tooltip._installedPanelRender = installed
        ISToolTipInv.render = installed
    end
end

AttachmentSystem.Tooltip.installPanelHook()

if Events and Events.OnGameStart then
    Events.OnGameStart.Add(AttachmentSystem.Tooltip.installPanelHook)
end
