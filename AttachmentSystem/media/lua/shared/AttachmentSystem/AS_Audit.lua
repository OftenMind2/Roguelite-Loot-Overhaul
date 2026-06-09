require "AttachmentSystem/AS_Tags"
require "AttachmentSystem/AS_Localization"
require "AttachmentSystem/AS_SafeMode"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Audit = AttachmentSystem.Audit or {}

local Audit = AttachmentSystem.Audit
local Config = AttachmentSystem.Config
local Tags = AttachmentSystem.Tags
local Loc = AttachmentSystem.Loc
local SafeMode = AttachmentSystem.SafeMode

local function add(report, level, code, message)
    table.insert(report.items, { level = level, code = code, message = message })
    if level == "critical" then report.critical = report.critical + 1 end
    if level == "warning" then report.warnings = report.warnings + 1 end
end

local function locExists(key)
    local value = Loc.get(key)
    return value ~= nil and value ~= "" and value ~= key
end

local function checkLocalization(report)
    local keys = {
        "IGUI_AS_Tooltip_Attachment",
        "IGUI_AS_Tooltip_Quality",
        "IGUI_AS_Tooltip_Tags",
        "IGUI_AS_Tooltip_Bonuses",
        "IGUI_AS_Tooltip_Origin",
        "IGUI_AS_Tooltip_Known",
        "ContextMenu_AS_Submenu",
        "ContextMenu_AS_DebugRunAudit",
    }
    for _, key in ipairs(keys) do
        if not locExists(key) then
            add(report, "warning", "missing-loc", "Missing localization: " .. tostring(key))
        end
    end
end

local function checkTagCoverage(report)
    local categories = {
        "weapon_melee",
        "weapon_firearm",
        "container_bag",
        "clothing_outer",
        "clothing_inner",
        "clothing_shoes",
        "clothing_gloves",
        "clothing_head",
        "tool",
        "light",
    }
    for _, category in ipairs(categories) do
        local fallback = Config.CategoryFallbackTags and Config.CategoryFallbackTags[category]
        if type(fallback) ~= "table" or #fallback == 0 then
            add(report, "critical", "missing-fallback-tags", "No fallback tags for " .. tostring(category))
        else
            local valid = 0
            for _, tagKey in ipairs(fallback) do
                if Config.Tags[tagKey] ~= nil then valid = valid + 1 end
            end
            if valid == 0 then
                add(report, "critical", "invalid-fallback-tags", "Fallback tags do not exist for " .. tostring(category))
            end
        end
    end
end

local function checkTagSchema(report)
    for tagKey, def in pairs(Config.Tags or {}) do
        if def.hidden == true and def.kind ~= "hidden" and def.kind ~= "hiddenStrength" then
            add(report, "warning", "hidden-kind", "Hidden tag has non-hidden kind: " .. tostring(tagKey))
        end
        if def.displayNameKey == nil then
            Tags.get(tagKey)
        end
        if Tags.get(tagKey).displayNameKey == nil then
            add(report, "warning", "missing-tag-display-key", "No display key for " .. tostring(tagKey))
        end
        if def.stats and Tags.get(tagKey).playerFacingStats == nil then
            add(report, "warning", "missing-facing-stats", "No player-facing stats for " .. tostring(tagKey))
        end
    end
end

local function checkSafeMode(report)
    if SafeMode.isEnabled("LegacyTooltipFallback") ~= false then
        add(report, "critical", "legacy-tooltip-enabled", "Legacy tooltip fallback is enabled.")
    end
end

function Audit.run()
    local report = { critical = 0, warnings = 0, items = {} }
    checkLocalization(report)
    checkTagCoverage(report)
    checkTagSchema(report)
    checkSafeMode(report)

    if report.critical > 0 and SafeMode.isEnabled("AuditAutoSafeMode") ~= false then
        SafeMode.disable("Effects", "audit critical failures")
        SafeMode.disable("P1Identity", "audit critical failures")
        SafeMode.disable("Appraisal", "audit critical failures")
    end
    Audit.lastReport = report
    return report
end

function Audit.hasCriticalFailures()
    local report = Audit.lastReport or Audit.run()
    return report.critical > 0
end

function Audit.printReport()
    local report = Audit.run()
    if print then
        print("[AttachmentSystem][Audit] critical=" .. tostring(report.critical) .. " warnings=" .. tostring(report.warnings))
        for _, item in ipairs(report.items) do
            print("[AttachmentSystem][Audit][" .. tostring(item.level) .. "] " .. tostring(item.code) .. ": " .. tostring(item.message))
        end
    end
    return report
end
