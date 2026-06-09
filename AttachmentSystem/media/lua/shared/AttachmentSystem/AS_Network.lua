-- =============================================================================
-- AttachmentSystem Multiplayer Synchronization
-- Handles client-to-server and server-to-client network messages.
-- =============================================================================

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Network = AttachmentSystem.Network or {}

local Network = AttachmentSystem.Network
local Utils = AttachmentSystem.Utils
local Appraisal = AttachmentSystem.Appraisal

local function findItemByUniqueID(player, uniqueID)
    if not player or not uniqueID then return nil end
    local inv = player:getInventory()
    if not inv then return nil end
    
    -- Try direct lookup
    if inv.getItemById then
        local item = inv:getItemById(uniqueID)
        if item then return item end
    end
    
    -- Fallback: scan inventory items
    local items = inv:getItems()
    if items then
        local size = items:size()
        for i = 0, size - 1 do
            local item = items:get(i)
            if item and (item:getUniqueID() == uniqueID or item:getID() == uniqueID) then
                return item
            end
        end
    end
    
    -- Check hand items
    local primary = player:getPrimaryHandItem()
    if primary and (primary:getUniqueID() == uniqueID or primary:getID() == uniqueID) then return primary end
    local secondary = player:getSecondaryHandItem()
    if secondary and (secondary:getUniqueID() == uniqueID or secondary:getID() == uniqueID) then return secondary end
    
    return nil
end

-- Client functions
function Network.sendAppraiseItem(player, item, mode)
    if isClient() then
        local id = item:getUniqueID() or item:getID()
        sendClientCommand(player, "AttachmentSystem", "appraiseItem", {
            itemUniqueID = id,
            mode = mode
        })
        return true
    end
    return false
end

function Network.sendRebuildItem(player, item)
    if isClient() then
        local id = item:getUniqueID() or item:getID()
        sendClientCommand(player, "AttachmentSystem", "rebuildItem", {
            itemUniqueID = id
        })
        return true
    end
    return false
end

function Network.sendRepairReveal(player, item)
    if isClient() then
        local id = item:getUniqueID() or item:getID()
        sendClientCommand(player, "AttachmentSystem", "repairRevealItem", {
            itemUniqueID = id
        })
        return true
    end
    return false
end

-- Server Command Handler
local function onClientCommand(module, command, player, args)
    if module ~= "AttachmentSystem" then return end
    
    if command == "appraiseItem" then
        local itemID = args.itemUniqueID
        local mode = args.mode
        local item = findItemByUniqueID(player, itemID)
        if item then
            local success = Appraisal.appraise(player, item, mode)
            if success then
                local data = AttachmentSystem.ModData.get(item)
                item:transmitModData()
                
                -- Send sync command back to client
                sendServerCommand(player, "AttachmentSystem", "syncAppraisalResult", {
                    itemUniqueID = itemID,
                    inspectedNote = data.inspectedNote,
                    success = true
                })
            else
                sendServerCommand(player, "AttachmentSystem", "syncAppraisalResult", {
                    itemUniqueID = itemID,
                    success = false
                })
            end
        end
    elseif command == "repairRevealItem" then
        local itemID = args.itemUniqueID
        local item = findItemByUniqueID(player, itemID)
        if item then
            local success = Appraisal.repairReveal(player, item)
            if success then
                local data = AttachmentSystem.ModData.get(item)
                item:transmitModData()
                sendServerCommand(player, "AttachmentSystem", "syncAppraisalResult", {
                    itemUniqueID = itemID,
                    inspectedNote = data.inspectedNote,
                    success = true
                })
            end
        end
    elseif command == "rebuildItem" then
        local itemID = args.itemUniqueID
        local item = findItemByUniqueID(player, itemID)
        if item then
            AttachmentSystem.Effects.rebuildEffects(item)
            item:transmitModData()
            sendServerCommand(player, "AttachmentSystem", "syncRebuild", {
                itemUniqueID = itemID
            })
        end
    end
end

-- Client Command Handler
local function onServerCommand(module, command, args)
    if module ~= "AttachmentSystem" then return end
    
    local player = getPlayer()
    if command == "syncAppraisalResult" then
        local itemID = args.itemUniqueID
        local item = findItemByUniqueID(player, itemID)
        if item then
            AttachmentSystem.Effects.rebuildEffects(item)
            if args.inspectedNote and player then
                player:Say(args.inspectedNote)
            end
        end
    elseif command == "syncRebuild" then
        local itemID = args.itemUniqueID
        local item = findItemByUniqueID(player, itemID)
        if item then
            AttachmentSystem.Effects.rebuildEffects(item)
        end
    end
end

-- Register Listeners
if isServer() then
    Events.OnClientCommand.Add(onClientCommand)
elseif isClient() then
    Events.OnServerCommand.Add(onServerCommand)
end
