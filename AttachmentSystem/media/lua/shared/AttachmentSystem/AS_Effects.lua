require "AttachmentSystem/AS_ModData"
require "AttachmentSystem/AS_Identity"
require "AttachmentSystem/AS_SafeMode"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Effects = AttachmentSystem.Effects or {}

local Effects = AttachmentSystem.Effects
local Utils = AttachmentSystem.Utils
local SafeMode = AttachmentSystem.SafeMode

local function saveOriginal(data, key, value)
    data.original = data.original or {}
    if data.original[key] == nil then
        data.original[key] = value
    end
end

--- Restores all JVM properties back to their original values before modifications.
function Effects.restoreOriginals(item, data)
    if item == nil or data == nil or type(data.original) ~= "table" then return end
    local orig = data.original
    
    if orig.name and item.setName then
        pcall(item.setName, item, orig.name)
        if item.setCustomName then pcall(item.setCustomName, item, false) end
    end
    if orig.actualWeight and item.setActualWeight then
        pcall(item.setActualWeight, item, orig.actualWeight)
    end
    if orig.lightDistance and item.setLightDistance then
        pcall(item.setLightDistance, item, orig.lightDistance)
    end
    if orig.capacity and item.setCapacity then
        pcall(item.setCapacity, item, orig.capacity)
    end
    if orig.minDamage and item.setMinDamage then
        pcall(item.setMinDamage, item, orig.minDamage)
    end
    if orig.maxDamage and item.setMaxDamage then
        pcall(item.setMaxDamage, item, orig.maxDamage)
    end
    if orig.swingTime and item.setSwingTime then
        pcall(item.setSwingTime, item, orig.swingTime)
    end
    if orig.minimumSwingTime and item.setMinimumSwingTime then
        pcall(item.setMinimumSwingTime, item, orig.minimumSwingTime)
    end
    if orig.knockdownMod and item.setKnockdownMod then
        pcall(item.setKnockdownMod, item, orig.knockdownMod)
    end
    if orig.knockbackPower and item.setKnockbackPower then
        pcall(item.setKnockbackPower, item, orig.knockbackPower)
    end
    if orig.jamGunChance and item.setJamGunChance then
        pcall(item.setJamGunChance, item, orig.jamGunChance)
    end
    if orig.aimingTime and item.setAimingTime then
        pcall(item.setAimingTime, item, orig.aimingTime)
    end
    if orig.hitChance and item.setHitChance then
        pcall(item.setHitChance, item, orig.hitChance)
    end
    if orig.scratchDefense and item.setScratchDefense then
        pcall(item.setScratchDefense, item, orig.scratchDefense)
    end
    if orig.biteDefense and item.setBiteDefense then
        pcall(item.setBiteDefense, item, orig.biteDefense)
    end
    if orig.insulation and item.setInsulation then
        pcall(item.setInsulation, item, orig.insulation)
    end
    if orig.conditionLowerChance and item.setConditionLowerChance then
        pcall(item.setConditionLowerChance, item, orig.conditionLowerChance)
    end
end

local function buildDisplayName(data, item)
    local baseName = data.original and data.original.name
    if baseName == nil or baseName == "" then
        baseName = Utils.safeCall(item, "getDisplayName") or Utils.safeCall(item, "getName") or Utils.safeCall(item, "getType") or "Item"
        saveOriginal(data, "name", baseName)
    end
    if AttachmentSystem.Identity and AttachmentSystem.Identity.buildName then
        return AttachmentSystem.Identity.buildName(data, item)
    end
    return tostring(data.displayRarity or data.rarity or "Common") .. " " .. tostring(baseName)
end

function Effects.applyDisplayName(item, data)
    if item == nil or data == nil then return end
    if item.setName == nil then return end

    local currentLang = "EN"
    if AttachmentSystem.Loc and AttachmentSystem.Loc.isRussian and AttachmentSystem.Loc.isRussian() then
        currentLang = "RU"
    end
    if data.language ~= currentLang then
        data.nameApplied = false
        data.language = currentLang
    end

    if data.nameApplied == true then return end
    local mode = Utils.getSandboxOption("GeneratedNamesMode") or Utils.getSandboxOption("EnableGeneratedNames") or "TooltipOnly"
    if mode ~= "FullRename" then
        local originalName = data.original and data.original.name
        if originalName and item.setName then
            pcall(item.setName, item, originalName)
            if item.setCustomName then pcall(item.setCustomName, item, false) end
        end
        data.nameApplied = false
        return
    end

    local name = buildDisplayName(data, item)
    local ok, err = pcall(item.setName, item, name)
    if not ok then
        Utils.debug("setName failed: " .. tostring(err))
        return
    end
    if item.setCustomName then
        pcall(item.setCustomName, item, true)
    end
    data.nameApplied = true
end

function Effects.rebuildEffects(item)
    local data = AttachmentSystem.ModData.get(item)
    if data == nil or type(data.stats) ~= "table" then return end
    
    -- Restore original properties before re-applying modified stats
    Effects.restoreOriginals(item, data)
    
    data.effectsApplied = false
    data.nameApplied = false
    Effects.applySafe(item, data)
end

function Effects.applySafe(item, data)
    if item == nil or data == nil then return end
    if Utils.isCategoryEnabled(data.category) == false then return end

    Effects.applyDisplayName(item, data)
    if SafeMode.isEnabled("Effects") == false then return end

    if data.effectsApplied == true then return end

    local stats = data.stats or {}

    -- 1. Weight Multiplier
    local weightMult = tonumber(stats.weightMult) or 1.0
    if weightMult ~= 1.0 and item.setActualWeight then
        local originalActual = Utils.safeCall(item, "getActualWeight")
        if tonumber(originalActual) ~= nil then
            saveOriginal(data, "actualWeight", originalActual)
            local ok, err = pcall(item.setActualWeight, item, math.max(0.01, originalActual * weightMult))
            if not ok then Utils.debug("setActualWeight failed: " .. tostring(err)) end
        end
    end

    -- 2. Light Radius Multiplier
    local lightMult = tonumber(stats.lightRadiusMult) or 1.0
    if lightMult ~= 1.0 and item.setLightDistance then
        local originalLight = Utils.safeCall(item, "getLightDistance")
        if tonumber(originalLight) ~= nil then
            saveOriginal(data, "lightDistance", originalLight)
            local ok, err = pcall(item.setLightDistance, item, math.max(0, originalLight * lightMult))
            if not ok then Utils.debug("setLightDistance failed: " .. tostring(err)) end
        end
    end

    -- 3. Container Capacity Multiplier
    local capacityMult = tonumber(stats.capacityMult) or 1.0
    if capacityMult ~= 1.0 and item.setCapacity then
        local originalCapacity = Utils.safeCall(item, "getCapacity")
        if tonumber(originalCapacity) ~= nil then
            saveOriginal(data, "capacity", originalCapacity)
            local ok, err = pcall(item.setCapacity, item, math.max(1, math.floor(originalCapacity * capacityMult)))
            if not ok then Utils.debug("setCapacity failed: " .. tostring(err)) end
        end
    end

    -- 4. Melee Weapon Damage Multiplier
    local damageMult = tonumber(stats.damageMult) or 1.0
    if damageMult ~= 1.0 and item.setMinDamage and item.setMaxDamage then
        local originalMin = Utils.safeCall(item, "getMinDamage")
        local originalMax = Utils.safeCall(item, "getMaxDamage")
        if originalMin and originalMax then
            saveOriginal(data, "minDamage", originalMin)
            saveOriginal(data, "maxDamage", originalMax)
            pcall(item.setMinDamage, item, originalMin * damageMult)
            pcall(item.setMaxDamage, item, originalMax * damageMult)
        end
    end

    -- 5. Melee Weapon Swing Speed Multiplier
    local swingTimeMult = tonumber(stats.swingTimeMult) or 1.0
    if swingTimeMult ~= 1.0 and item.setSwingTime and item.setMinimumSwingTime then
        local originalSwing = Utils.safeCall(item, "getSwingTime")
        local originalMinSwing = Utils.safeCall(item, "getMinimumSwingTime")
        if originalSwing and originalMinSwing then
            saveOriginal(data, "swingTime", originalSwing)
            saveOriginal(data, "minimumSwingTime", originalMinSwing)
            pcall(item.setSwingTime, item, originalSwing * swingTimeMult)
            pcall(item.setMinimumSwingTime, item, originalMinSwing * swingTimeMult)
        end
    end

    -- 6. Knockdown / Knockback Chance Add
    local knockdownChanceAdd = tonumber(stats.knockdownChanceAdd) or 0
    if knockdownChanceAdd ~= 0 then
        if item.setKnockdownMod then
            local originalKnockdown = Utils.safeCall(item, "getKnockdownMod")
            if originalKnockdown then
                saveOriginal(data, "knockdownMod", originalKnockdown)
                pcall(item.setKnockdownMod, item, originalKnockdown + knockdownChanceAdd)
            end
        end
        if item.setKnockbackPower then
            local originalKnockback = Utils.safeCall(item, "getKnockbackPower")
            if originalKnockback then
                saveOriginal(data, "knockbackPower", originalKnockback)
                pcall(item.setKnockbackPower, item, originalKnockback + (knockdownChanceAdd / 10.0))
            end
        end
    end

    -- 7. Firearm Jam Chance Add
    local jamChanceAdd = tonumber(stats.jamChanceAdd) or 0
    if jamChanceAdd ~= 0 and item.setJamGunChance then
        local originalJam = Utils.safeCall(item, "getJamGunChance")
        if originalJam then
            saveOriginal(data, "jamGunChance", originalJam)
            pcall(item.setJamGunChance, item, math.max(0.0, originalJam + jamChanceAdd))
        end
    end

    -- 8. Firearm Aiming Time Multiplier
    local aimTimeMult = tonumber(stats.aimTimeMult) or 1.0
    if aimTimeMult ~= 1.0 and item.setAimingTime then
        local originalAim = Utils.safeCall(item, "getAimingTime")
        if originalAim then
            saveOriginal(data, "aimingTime", originalAim)
            pcall(item.setAimingTime, item, math.max(1, math.floor(originalAim * aimTimeMult)))
        end
    end

    -- 9. Firearm Accuracy Multiplier
    local accuracyMult = tonumber(stats.accuracyMult) or 1.0
    if accuracyMult ~= 1.0 and item.setHitChance then
        local originalHit = Utils.safeCall(item, "getHitChance")
        if originalHit then
            saveOriginal(data, "hitChance", originalHit)
            pcall(item.setHitChance, item, math.max(1, math.floor(originalHit * accuracyMult)))
        end
    end

    -- 10. Scratch Defense Add
    local scratchDefenseAdd = tonumber(stats.scratchDefenseAdd) or 0
    if scratchDefenseAdd ~= 0 and item.setScratchDefense then
        local originalScratch = Utils.safeCall(item, "getScratchDefense")
        if originalScratch then
            saveOriginal(data, "scratchDefense", originalScratch)
            pcall(item.setScratchDefense, item, math.max(0.0, originalScratch + scratchDefenseAdd))
        end
    end

    -- 11. Bite Defense Add
    local biteDefenseAdd = tonumber(stats.biteDefenseAdd) or 0
    if biteDefenseAdd ~= 0 and item.setBiteDefense then
        local originalBite = Utils.safeCall(item, "getBiteDefense")
        if originalBite then
            saveOriginal(data, "biteDefense", originalBite)
            pcall(item.setBiteDefense, item, math.max(0.0, originalBite + biteDefenseAdd))
        end
    end

    -- 12. Cold Protection Add (Insulation in PZ is between 0.0 and 1.0)
    local coldProtectionAdd = tonumber(stats.coldProtectionAdd) or 0
    if coldProtectionAdd ~= 0 and item.setInsulation then
        local originalInsulation = Utils.safeCall(item, "getInsulation")
        if originalInsulation then
            saveOriginal(data, "insulation", originalInsulation)
            pcall(item.setInsulation, item, math.max(0.0, math.min(1.0, originalInsulation + (coldProtectionAdd / 100.0))))
        end
    end

    -- 13. Condition Loss Multiplier (modifies JVM ConditionLowerChance)
    local conditionLossMult = tonumber(stats.conditionLossMult) or 1.0
    if conditionLossMult ~= 1.0 and item.setConditionLowerChance then
        local originalChance = Utils.safeCall(item, "getConditionLowerChance")
        if originalChance and originalChance > 0 then
            saveOriginal(data, "conditionLowerChance", originalChance)
            pcall(item.setConditionLowerChance, item, math.max(1, math.floor(originalChance / conditionLossMult)))
        end
    end

    data.effectsApplied = true
end
