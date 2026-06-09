require "AttachmentSystem/AS_Generator"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Scan = AttachmentSystem.Scan or {}

local Scan = AttachmentSystem.Scan
local Utils = AttachmentSystem.Utils

local scanCache = setmetatable({}, { __mode = "k" })

function Scan.item(item, context)
    if item == nil or item.getModData == nil then return nil end
    
    local cached = scanCache[item]
    local data = AttachmentSystem.ModData.get(item)
    if cached and data and data.initialized == true and data.effectsApplied == true then
        if cached.adaptation == data.adaptation and cached.knowledge == data.knowledge then
            return data
        end
    end

    data = AttachmentSystem.Generator.initialize(item, context or "scan")
    if data then
        scanCache[item] = {
            adaptation = data.adaptation,
            knowledge = data.knowledge
        }
    end
    return data
end

function Scan.itemList(items, context)
    local count = 0
    if items == nil then return count end

    local size = Utils.safeCall(items, "size")
    if tonumber(size) ~= nil then
        for index = 0, size - 1 do
            if Scan.item(Utils.safeCall(items, "get", index), context) ~= nil then
                count = count + 1
            end
        end
        return count
    end

    if type(items) == "table" then
        for _, item in ipairs(items) do
            if Scan.item(item, context) ~= nil then
                count = count + 1
            end
        end
    end

    return count
end

function Scan.container(container, context)
    if container == nil then return 0 end
    return Scan.itemList(Utils.safeCall(container, "getItems"), context or "container-scan")
end

function Scan.playerInventory(playerObj, context)
    if playerObj == nil then return 0 end
    local count = Scan.container(Utils.safeCall(playerObj, "getInventory"), context or "player-inventory-scan")
    count = count + Scan.playerWornItems(playerObj, context or "player-worn-scan")
    count = count + Scan.playerEquippedItems(playerObj, context or "player-equipped-scan")
    return count
end

function Scan.playerEquippedItems(playerObj, context)
    if playerObj == nil then return 0 end
    local count = 0
    local primary = Utils.safeCall(playerObj, "getPrimaryHandItem")
    local secondary = Utils.safeCall(playerObj, "getSecondaryHandItem")
    if primary and Scan.item(primary, context or "player-equipped-scan") ~= nil then count = count + 1 end
    if secondary and secondary ~= primary and Scan.item(secondary, context or "player-equipped-scan") ~= nil then count = count + 1 end
    return count
end

function Scan.playerWornItems(playerObj, context)
    if playerObj == nil then return 0 end
    local count = 0
    local wornItems = Utils.safeCall(playerObj, "getWornItems")
    local size = Utils.safeCall(wornItems, "size")
    if tonumber(size) ~= nil then
        for index = 0, size - 1 do
            local worn = Utils.safeCall(wornItems, "get", index)
            local item = Utils.safeCall(worn, "getItem") or worn
            if item and Scan.item(item, context or "player-worn-scan") ~= nil then
                count = count + 1
            end
        end
    end
    return count
end

function Scan.inventoryPage(inventoryPage, context)
    if inventoryPage == nil then return 0 end
    local count = 0
    local backpacks = inventoryPage.backpacks
    if type(backpacks) == "table" then
        for _, backpack in ipairs(backpacks) do
            local inventory = backpack and (backpack.inventory or backpack.inv)
            count = count + Scan.container(inventory, context or "inventory-page-scan")
        end
    end
    return count
end
