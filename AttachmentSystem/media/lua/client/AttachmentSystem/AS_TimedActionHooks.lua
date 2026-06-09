-- =============================================================================
-- AttachmentSystem Timed Actions Hooks (Client-Only)
-- Hooks client-side timed actions to apply dynamic stats for speed, repair, and transfer.
-- =============================================================================

AttachmentSystem = AttachmentSystem or {}
local Utils = AttachmentSystem.Utils
local Loc = AttachmentSystem.Loc

-- 1. ISInventoryTransferAction Hook: accessTimeMult
Events.OnGameBoot.Add(function()
    if ISInventoryTransferAction then
        local original_new = ISInventoryTransferAction.new
        function ISInventoryTransferAction.new(self, character, item, srcContainer, destContainer, time)
            local o = original_new(self, character, item, srcContainer, destContainer, time)
            if o and o.item then
                local mult = 1.0
                
                -- Check item being transferred
                local itemData = AttachmentSystem.ModData.get(o.item)
                if itemData and itemData.stats and itemData.stats.accessTimeMult then
                    mult = mult * itemData.stats.accessTimeMult
                end
                
                -- Check source container
                if srcContainer and srcContainer.getContainingItem then
                    local parentItem = srcContainer:getContainingItem()
                    if parentItem then
                        local pData = AttachmentSystem.ModData.get(parentItem)
                        if pData and pData.stats and pData.stats.accessTimeMult then
                            mult = mult * pData.stats.accessTimeMult
                        end
                    end
                end
                
                -- Check destination container
                if destContainer and destContainer.getContainingItem then
                    local parentItem = destContainer:getContainingItem()
                    if parentItem then
                        local pData = AttachmentSystem.ModData.get(parentItem)
                        if pData and pData.stats and pData.stats.accessTimeMult then
                            mult = mult * pData.stats.accessTimeMult
                        end
                    end
                end
                
                if mult ~= 1.0 then
                    o.maxTime = math.max(1, math.floor(o.maxTime * mult))
                end
            end
            return o
        end
    end

    -- 2. FixingManager Hook: repairSuccessAdd
    if FixingManager then
        local original_getRepairChance = FixingManager.getRepairChance
        function FixingManager.getRepairChance(character, fixing, item)
            local chance = original_getRepairChance(character, fixing, item)
            local data = AttachmentSystem.ModData.get(item)
            if data and data.stats and data.stats.repairSuccessAdd then
                chance = chance + data.stats.repairSuccessAdd
            end
            return math.max(0, math.min(100, chance))
        end
    end

    -- 3. ISRepairAction Hook: repairCostMult
    if ISRepairAction then
        local original_perform = ISRepairAction.perform
        function ISRepairAction.perform(self)
            local item = self.item
            local data = AttachmentSystem.ModData.get(item)
            local skipConsume = false
            if data and data.stats and data.stats.repairCostMult then
                local roll = math.random()
                if roll > data.stats.repairCostMult then
                    skipConsume = true
                end
            end
            
            local fixingItem = self.fixingItem
            local container = fixingItem and fixingItem:getContainer()
            
            original_perform(self)
            
            if skipConsume and fixingItem and container then
                -- Return the item to container
                container:AddItem(fixingItem)
                if self.character and self.character.Say then
                    self.character:Say(Loc.get("IGUI_AS_Repair_MaterialSaved"))
                end
            end
        end
    end

    -- 4. ISEquipWeaponAction Hook: equipTimeMult
    if ISEquipWeaponAction then
        local original_equip_new = ISEquipWeaponAction.new
        function ISEquipWeaponAction.new(self, character, item, time, primary, twoHands)
            local o = original_equip_new(self, character, item, time, primary, twoHands)
            if o and o.item then
                local data = AttachmentSystem.ModData.get(o.item)
                if data and data.stats and data.stats.equipTimeMult then
                    o.maxTime = math.max(1, math.floor(o.maxTime * data.stats.equipTimeMult))
                end
            end
            return o
        end
    end

    -- 5. ISWearClothingAction Hook: equipTimeMult for clothing
    if ISWearClothingAction then
        local original_wear_new = ISWearClothingAction.new
        function ISWearClothingAction.new(self, character, item, time)
            local o = original_wear_new(self, character, item, time)
            if o and o.item then
                local data = AttachmentSystem.ModData.get(o.item)
                if data and data.stats and data.stats.equipTimeMult then
                    o.maxTime = math.max(1, math.floor(o.maxTime * data.stats.equipTimeMult))
                end
            end
            return o
        end
    end
end)
