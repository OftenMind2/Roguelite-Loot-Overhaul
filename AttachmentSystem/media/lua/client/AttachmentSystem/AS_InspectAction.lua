require "AttachmentSystem/AS_Generator"
require "AttachmentSystem/AS_Appraisal"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Inspect = AttachmentSystem.Inspect or {}

local Inspect = AttachmentSystem.Inspect
local Utils = AttachmentSystem.Utils
local Config = AttachmentSystem.Config
local Tags = AttachmentSystem.Tags

local function playerSay(player, text)
    if player and player.Say then
        pcall(player.Say, player, tostring(text))
    elseif print then
        print("[AttachmentSystem] " .. tostring(text))
    end
end

local function pickInspectNote()
    return Utils.randomChoice(Config.InspectNotes) or "No obvious issue stands out."
end

local function revealOneHidden(data)
    if type(data.hiddenTags) ~= "table" or #data.hiddenTags == 0 then return nil end
    local tag = table.remove(data.hiddenTags, 1)
    data.revealedTags = data.revealedTags or {}
    data.knownFlaws = data.knownFlaws or {}
    Utils.addUnique(data.revealedTags, tag)
    Utils.addUnique(data.knownFlaws, tag)
    return tag
end

function AttachmentSystem.Inspect.inspect(player, item)
    if Utils.getSandboxOption("EnableInspection") == false then return false end
    return AttachmentSystem.Appraisal.appraise(player, item, "Manual")
end

local function inspectDuration(item)
    local data = AttachmentSystem.Generator.initialize(item, "inspect-duration")
    local add = data and data.stats and tonumber(data.stats.inspectDifficultyAdd) or 0
    return math.max(60, 150 + add)
end

if ISBaseTimedAction then
    ISAttachmentSystemInspectAction = ISBaseTimedAction:derive("ISAttachmentSystemInspectAction")

    function ISAttachmentSystemInspectAction:isValid()
        return self.item ~= nil
    end

    function ISAttachmentSystemInspectAction:update()
        if self.item and self.character and self.character.faceThisObject then
            local worldItem = self.item.getWorldItem and self.item:getWorldItem() or nil
            if worldItem then self.character:faceThisObject(worldItem) end
        end
    end

    function ISAttachmentSystemInspectAction:start()
        if self.setActionAnim then self:setActionAnim("Loot") end
    end

    function ISAttachmentSystemInspectAction:stop()
        ISBaseTimedAction.stop(self)
    end

    function ISAttachmentSystemInspectAction:perform()
        Inspect.inspect(self.character, self.item)
        ISBaseTimedAction.perform(self)
    end

    function ISAttachmentSystemInspectAction:new(character, item)
        local o = ISBaseTimedAction.new(self, character)
        o.item = item
        o.stopOnWalk = false
        o.stopOnRun = true
        o.maxTime = inspectDuration(item)
        return o
    end
end

function Inspect.queue(playerObj, item)
    if ISAttachmentSystemInspectAction and ISTimedActionQueue then
        ISTimedActionQueue.add(ISAttachmentSystemInspectAction:new(playerObj, item))
    else
        Inspect.inspect(playerObj, item)
    end
end
