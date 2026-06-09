-- =============================================================================
-- AttachmentSystem Debug UI Panel
-- Custom collapsable panel to view stats and dynamically edit tags.
-- =============================================================================

require "ISUI/ISCollapsableWindow"
require "ISUI/ISLabel"
require "ISUI/ISButton"
require "ISUI/ISRichTextPanel"
require "ISUI/ISListBox"

ISAttachmentSystemDebugUI = ISCollapsableWindow:derive("ISAttachmentSystemDebugUI")

function ISAttachmentSystemDebugUI:new(x, y, width, height, player, item)
    local o = ISCollapsableWindow.new(self, x, y, width, height)
    o.player = player
    o.item = item
    o.title = "Attachment System - Debug UI"
    o.resizable = true
    o.minimumWidth = 400
    o.minimumHeight = 450
    return o
end

function ISAttachmentSystemDebugUI:initialise()
    ISCollapsableWindow.initialise(self)
end

function ISAttachmentSystemDebugUI:createChildren()
    ISCollapsableWindow.createChildren(self)
    
    local th = self:titleBarHeight()
    local y = th + 10
    
    -- Item Name label
    self.itemNameLabel = ISLabel:new(15, y, 18, "Item: " .. tostring(self.item:getDisplayName()), 1, 1, 1, 1, UIFont.Medium, true)
    self.itemNameLabel:initialise()
    self:addChild(self.itemNameLabel)
    
    y = y + 25
    
    -- Rarity and Quality info
    local data = AttachmentSystem.ModData.get(self.item) or {}
    local infoStr = string.format("Rarity: %s  |  Quality: %s  |  Category: %s", tostring(data.rarity or "None"), tostring(data.currentQuality or "None"), tostring(data.category or "None"))
    self.itemInfoLabel = ISLabel:new(15, y, 16, infoStr, 0.9, 0.9, 0.9, 1, UIFont.Small, true)
    self.itemInfoLabel:initialise()
    self:addChild(self.itemInfoLabel)
    
    y = y + 25
    
    -- Active Multipliers section
    self.statsLabel = ISLabel:new(15, y, 16, "Active JVM Multipliers / Stats:", 1, 1, 1, 1, UIFont.Small, true)
    self.statsLabel:initialise()
    self:addChild(self.statsLabel)
    
    y = y + 20
    
    -- A rich text panel to display stats
    self.statsPanel = ISRichTextPanel:new(15, y, self.width - 30, 80)
    self.statsPanel:initialise()
    self.statsPanel.background = true
    self.statsPanel.backgroundColor = {r=0, g=0, b=0, a=0.5}
    self.statsPanel.borderColor = {r=0.4, g=0.4, b=0.4, a=1}
    self:addChild(self.statsPanel)
    
    y = y + 90
    
    -- Active Tags & Available Tags label
    self.tagsSectionLabel = ISLabel:new(15, y, 16, "Active Tags (Double-click item in list to remove):", 1, 1, 1, 1, UIFont.Small, true)
    self.tagsSectionLabel:initialise()
    self:addChild(self.tagsSectionLabel)
    
    y = y + 20
    
    -- Active Tags List
    self.tagsList = ISListBox:new(15, y, self.width - 30, 100)
    self.tagsList:initialise()
    self.tagsList:setAnchorRight(true)
    self.tagsList.onDeviceDoubleLeftClick = self.onDoubleLeftClickTag
    self:addChild(self.tagsList)
    
    y = y + 110
    
    -- Bottom Action Buttons
    local btnWidth = (self.width - 40) / 2
    
    self.btnAppraise = ISButton:new(15, y, btnWidth, 25, "Appraise (Roll)", self, self.onAppraise)
    self.btnAppraise:initialise()
    self:addChild(self.btnAppraise)
    
    self.btnRevealAll = ISButton:new(25 + btnWidth, y, btnWidth, 25, "Reveal All Tags", self, self.onRevealAll)
    self.btnRevealAll:initialise()
    self:addChild(self.btnRevealAll)
    
    y = y + 30
    
    self.btnReroll = ISButton:new(15, y, btnWidth, 25, "Reroll Item", self, self.onReroll)
    self.btnReroll:initialise()
    self:addChild(self.btnReroll)
    
    self.btnForceRare = ISButton:new(25 + btnWidth, y, btnWidth, 25, "Force Rare", self, self.onForceRare)
    self.btnForceRare:initialise()
    self:addChild(self.btnForceRare)
    
    y = y + 30
    
    self.btnClear = ISButton:new(15, y, btnWidth, 25, "Clear Mod Data", self, self.onClear)
    self.btnClear:initialise()
    self:addChild(self.btnClear)
    
    self.btnToggleTag = ISButton:new(25 + btnWidth, y, btnWidth, 25, "Add Tag...", self, self.onAddTagMenu)
    self.btnToggleTag:initialise()
    self:addChild(self.btnToggleTag)
    
    self:updateData()
end

function ISAttachmentSystemDebugUI:updateData()
    if not self.item then return end
    
    local data = AttachmentSystem.ModData.get(self.item) or {}
    
    -- Update info label
    local infoStr = string.format("Rarity: %s  |  Quality: %s  |  Category: %s", tostring(data.rarity or "None"), tostring(data.currentQuality or "None"), tostring(data.category or "None"))
    self.itemInfoLabel:setName(infoStr)
    
    -- Stats text
    local statsText = ""
    if data.stats then
        local parts = {}
        for statName, val in pairs(data.stats) do
            if val ~= 1.0 and val ~= 0 then
                table.insert(parts, string.format(" <rgb:0,1,0>%s: <rgb:1,1,1>%s", tostring(statName), tostring(val)))
            end
        end
        if #parts > 0 then
            statsText = table.concat(parts, " <br/> ")
        else
            statsText = "No active multipliers/stats (Default base values apply)."
        end
    else
        statsText = "Item has no initialized stats."
    end
    self.statsPanel.text = statsText
    self.statsPanel:paginate()
    
    -- Active Tags
    self.tagsList:clear()
    local activeTags = {}
    if data.visibleTags then
        for _, tag in ipairs(data.visibleTags) do
            table.insert(activeTags, { name = tag, kind = "Visible" })
        end
    end
    if data.revealedTags then
        for _, tag in ipairs(data.revealedTags) do
            table.insert(activeTags, { name = tag, kind = "Revealed" })
        end
    end
    if data.hiddenTags then
        for _, tag in ipairs(data.hiddenTags) do
            table.insert(activeTags, { name = tag, kind = "Hidden" })
        end
    end
    
    for _, tagInfo in ipairs(activeTags) do
        local displayName = string.format("%s (%s)", tostring(tagInfo.name), tostring(tagInfo.kind))
        self.tagsList:addItem(displayName, tagInfo.name)
    end
end

function ISAttachmentSystemDebugUI:onAppraise()
    AttachmentSystem.Appraisal.appraise(self.player, self.item, "Debug")
    self:updateData()
end

function ISAttachmentSystemDebugUI:onRevealAll()
    AttachmentSystem.Debug.revealAll(self.item)
    self:updateData()
end

function ISAttachmentSystemDebugUI:onReroll()
    AttachmentSystem.Debug.reroll(self.item)
    self:updateData()
end

function ISAttachmentSystemDebugUI:onForceRare()
    AttachmentSystem.Debug.forceRare(self.item)
    self:updateData()
end

function ISAttachmentSystemDebugUI:onClear()
    AttachmentSystem.Debug.clearData(self.item)
    self:updateData()
end

function ISAttachmentSystemDebugUI:onDoubleLeftClickTag(itemSelected)
    local tagName = itemSelected
    local data = AttachmentSystem.ModData.get(self.item)
    if tagName and data then
        AttachmentSystem.Utils.listRemove(data.visibleTags, tagName)
        AttachmentSystem.Utils.listRemove(data.revealedTags, tagName)
        AttachmentSystem.Utils.listRemove(data.hiddenTags, tagName)
        AttachmentSystem.Utils.listRemove(data.hiddenFlaws, tagName)
        AttachmentSystem.Utils.listRemove(data.hiddenStrengths, tagName)
        AttachmentSystem.Generator.rebuildStats(data)
        AttachmentSystem.Effects.rebuildEffects(self.item)
        self:updateData()
    end
end

function ISAttachmentSystemDebugUI:onAddTagMenu()
    local context = ISContextMenu.get(0, getMouseX(), getMouseY())
    if not context then return end
    
    local data = AttachmentSystem.ModData.get(self.item)
    if not data then return end
    
    -- Filter and sort tags for usability
    local sortedTags = {}
    for tagName, _ in pairs(AttachmentSystem.Config.Tags or {}) do
        table.insert(sortedTags, tagName)
    end
    table.sort(sortedTags)
    
    context:addOption("Add Tag...", nil, function()
        local subMenu = context:getNew(context)
        context:addSubMenu(context.subOption, subMenu)
        for _, tagName in ipairs(sortedTags) do
            subMenu:addOption(tagName, self, function()
                data.visibleTags = data.visibleTags or {}
                AttachmentSystem.Utils.addUnique(data.visibleTags, tagName)
                AttachmentSystem.Generator.rebuildStats(data)
                AttachmentSystem.Effects.rebuildEffects(self.item)
                self:updateData()
            end)
        end
    end)
end
