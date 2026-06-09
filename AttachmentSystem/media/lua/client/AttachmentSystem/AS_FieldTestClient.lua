require "AttachmentSystem/AS_Scan"
require "AttachmentSystem/AS_Appraisal"
require "AttachmentSystem/AS_Identity"
require "AttachmentSystem/AS_SafeMode"
require "AttachmentSystem/AS_Audit"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.FieldTest = AttachmentSystem.FieldTest or {}

local FieldTest = AttachmentSystem.FieldTest
local Utils = AttachmentSystem.Utils
local Config = AttachmentSystem.Config
local Appraisal = AttachmentSystem.Appraisal
local Identity = AttachmentSystem.Identity
local SafeMode = AttachmentSystem.SafeMode

local function passiveReveal(data, context)
    if Utils.getSandboxOption("EnablePassiveReveal") == false then return end
    local speed = Utils.getSandboxOption("PassiveRevealSpeed")
    local mult = speed == "Fast" and 1.5 or (speed == "Slow" and 0.5 or 1.0)
    local usage = data.usage or {}
    local uses = ((tonumber(usage.uses) or 0) + (tonumber(usage.hits) or 0)) * mult
    local hours = (tonumber(usage.hoursWorn) or 0) * mult
    local repairs = tonumber(usage.repairs) or 0
    local rain = tonumber(usage.rainExposure) or 0
    local overload = tonumber(usage.overloadEvents) or 0

    if data.knowledge == Config.Knowledge.Unknown and (uses >= 3 or hours >= 2) then
        data.knowledge = Config.Knowledge.LookedOver
    end
    if data.knowledge == Config.Knowledge.LookedOver and (uses >= 10 or hours >= 6 or repairs > 0 or rain >= 3 or overload >= 1) then
        data.knowledge = Config.Knowledge.FieldTested
        data.fieldTestNote = "Field use revealed basic behavior."
        Appraisal.revealHidden(data, repairs > 0 or rain >= 3)
    end
    if data.knowledge == Config.Knowledge.FieldTested and (uses >= 35 or hours >= 24) then
        data.knowledge = Config.Knowledge.Proven
        data.fieldTestNote = "Repeated use has proven it."
        Utils.addUnique(data.visibleTags, "Proven")
        Appraisal.revealHidden(data, true)
        AttachmentSystem.Generator.rebuildStats(data)
    end
    Identity.updateLifecycle(data)
end

local function markFieldUse(item, usageKey, amount)
    if Utils.getSandboxOption("EnableFieldTesting") == false then return end
    local data = AttachmentSystem.Generator.initialize(item, "field-test")
    if data == nil or data.disabledBySandbox == true then return end
    data.usage = data.usage or {}
    data.usage[usageKey] = (tonumber(data.usage[usageKey]) or 0) + (amount or 1)

    local uses = (tonumber(data.usage.uses) or 0) + (tonumber(data.usage.hits) or 0)
    passiveReveal(data, usageKey)
end

local function adaptationMultiplier(data)
    local speed = Utils.getSandboxOption("AdaptationSpeed")
    local base = tonumber(data.stats and data.stats.adaptationGainMult) or 1.0
    if speed == "Slow" then return base * 0.5 end
    if speed == "Fast" then return base * 1.5 end
    return base
end

local function updateAdaptation(data)
    if Utils.getSandboxOption("EnableAdaptation") == false then return end
    local mult = adaptationMultiplier(data)
    local hours = (tonumber(data.usage and data.usage.hoursWorn) or 0) * mult
    local uses = ((tonumber(data.usage and data.usage.uses) or 0) + (tonumber(data.usage and data.usage.hits) or 0)) * mult

    local target = Config.Adaptation.None
    if data.knowledge == Config.Knowledge.Proven and (hours >= 72 or uses >= 200) then
        target = Config.Adaptation.Trusted
    elseif hours >= 24 or uses >= 75 then
        target = Config.Adaptation.Familiar
    elseif hours >= 6 or uses >= 20 then
        target = Config.Adaptation.GettingUsed
    end

    if data.adaptation == target then return end

    AttachmentSystem.Generator.rebuildStats(data)
    data.adaptation = target

    if target == Config.Adaptation.Trusted then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.94
        data.stats.useTimeMult = (tonumber(data.stats.useTimeMult) or 1.0) * 0.95
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.94
        data.stats.reliabilityAdd = (tonumber(data.stats.reliabilityAdd) or 0) + 5
        Utils.addUnique(data.visibleTags, "Adapted")
    elseif target == Config.Adaptation.Familiar then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.96
        data.stats.useTimeMult = (tonumber(data.stats.useTimeMult) or 1.0) * 0.97
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.96
    elseif target == Config.Adaptation.GettingUsed then
        data.stats.equipTimeMult = (tonumber(data.stats.equipTimeMult) or 1.0) * 0.98
        data.stats.fatigueGainMult = (tonumber(data.stats.fatigueGainMult) or 1.0) * 0.98
    end
    Identity.updateLifecycle(data)
end

function FieldTest.markUse(item)
    markFieldUse(item, "uses", 1)
end

function FieldTest.markHit(item)
    markFieldUse(item, "hits", 1)
end

function FieldTest.onEveryOneMinute()
    if SafeMode.isEnabled("PassiveScan") == false then return end
    if getNumActivePlayers == nil or getSpecificPlayer == nil then return end
    local count = getNumActivePlayers()
    for index = 0, count - 1 do
        local playerObj = getSpecificPlayer(index)
        AttachmentSystem.Scan.playerWornItems(playerObj, "minute-worn-scan")
        AttachmentSystem.Scan.playerEquippedItems(playerObj, "minute-equipped-scan")
        local inventory = Utils.safeCall(playerObj, "getInventory")
        local items = Utils.safeCall(inventory, "getItems")
        local size = Utils.safeCall(items, "size")
        if tonumber(size) ~= nil then
            for itemIndex = 0, size - 1 do
                local item = Utils.safeCall(items, "get", itemIndex)
                if item then
                    local data = AttachmentSystem.Scan.item(item, "minute-scan")
                    if data and data.disabledBySandbox ~= true then
                        data.usage.hoursWorn = (tonumber(data.usage.hoursWorn) or 0) + (1 / 60)
                        local outside = Utils.safeCall(playerObj, "isOutside") == true
                        local raining = RainManager and RainManager.isRaining and RainManager.isRaining() == true
                        if outside and raining and data.capabilities and data.capabilities.canGetWet then
                            data.usage.rainExposure = (tonumber(data.usage.rainExposure) or 0) + (1 / 60)
                        end
                        local weight = tonumber(Utils.safeCall(inventory, "getCapacityWeight")) or 0
                        local capacity = tonumber(Utils.safeCall(inventory, "getMaxWeight")) or 0
                        if capacity > 0 and weight > capacity and data.category == "container_bag" then
                            data.usage.overloadEvents = (tonumber(data.usage.overloadEvents) or 0) + 1
                        end
                        updateAdaptation(data)
                        passiveReveal(data, "minute")
                    end
                end
            end
        end
    end
end

function FieldTest.onRefreshInventoryWindowContainers(inventoryPage, reason)
    if SafeMode.isEnabled("PassiveScan") == false then return end
    AttachmentSystem.Scan.inventoryPage(inventoryPage, "inventory-window-refresh")
end

function FieldTest.onEquip(character, item)
    if SafeMode.isEnabled("PassiveScan") == false then return end
    if item then
        AttachmentSystem.Scan.item(item, "equip")
    end
end

function FieldTest.onClothingUpdated(character)
    if SafeMode.isEnabled("PassiveScan") == false then return end
    AttachmentSystem.Scan.playerInventory(character, "clothing-updated")
end

function FieldTest.scanPlayer(playerObj, context)
    if SafeMode.isEnabled("PassiveScan") == false then return end
    AttachmentSystem.Scan.playerInventory(playerObj, context or "player-start-scan")
end

function FieldTest.onCreatePlayer(playerIndex, playerObj)
    FieldTest.scanPlayer(playerObj or (getSpecificPlayer and getSpecificPlayer(playerIndex)), "create-player-scan")
end

function FieldTest.onGameStart()
    AttachmentSystem.Audit.run()
    if getNumActivePlayers == nil or getSpecificPlayer == nil then return end
    for index = 0, getNumActivePlayers() - 1 do
        FieldTest.scanPlayer(getSpecificPlayer(index), "game-start-scan")
    end
end

local function findWeaponArg(...)
    local args = { ... }
    for _, value in ipairs(args) do
        if value and value.getModData and AttachmentSystem.Classify.classifyItem(value) then
            local category = AttachmentSystem.Classify.classifyItem(value)
            if category == "weapon_melee" or category == "weapon_firearm" then
                return value
            end
        end
    end
    return nil
end

function FieldTest.onWeaponHit(...)
    local weapon = findWeaponArg(...)
    if weapon then FieldTest.markHit(weapon) end
end

if Events then
    if Events.OnCreatePlayer then Events.OnCreatePlayer.Add(FieldTest.onCreatePlayer) end
    if Events.OnGameStart then Events.OnGameStart.Add(FieldTest.onGameStart) end
    if Events.EveryOneMinute then Events.EveryOneMinute.Add(FieldTest.onEveryOneMinute) end
    if Events.OnRefreshInventoryWindowContainers then Events.OnRefreshInventoryWindowContainers.Add(FieldTest.onRefreshInventoryWindowContainers) end
    if Events.OnEquipPrimary then Events.OnEquipPrimary.Add(FieldTest.onEquip) end
    if Events.OnEquipSecondary then Events.OnEquipSecondary.Add(FieldTest.onEquip) end
    if Events.OnClothingUpdated then Events.OnClothingUpdated.Add(FieldTest.onClothingUpdated) end
    if Events.OnWeaponHitCharacter then Events.OnWeaponHitCharacter.Add(FieldTest.onWeaponHit) end
    if Events.OnWeaponHitXp then Events.OnWeaponHitXp.Add(FieldTest.onWeaponHit) end
end
