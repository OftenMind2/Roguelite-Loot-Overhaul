require "AttachmentSystem/AS_Tags"
require "AttachmentSystem/AS_Localization"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.StatsDisplay = AttachmentSystem.StatsDisplay or {}

local StatsDisplay = AttachmentSystem.StatsDisplay
local Utils = AttachmentSystem.Utils
local Config = AttachmentSystem.Config
local Loc = AttachmentSystem.Loc
local Tags = AttachmentSystem.Tags

local function mode()
    return tostring(Utils.getSandboxOption("ShowStatNumbers") or "Compact")
end

local function formatSigned(value, unit)
    value = tonumber(value) or 0
    local sign = value > 0 and "+" or ""
    return sign .. tostring(value) .. (unit or "")
end

local function percentFromMult(value)
    value = tonumber(value) or 1.0
    return math.floor(((value - 1.0) * 100) + (value >= 1.0 and 0.5 or -0.5))
end

local function displayValue(stat, value)
    if string.sub(stat, -4) == "Mult" then
        return formatSigned(percentFromMult(value), "%")
    end
    return formatSigned(value, "")
end

function AttachmentSystem.StatsDisplay.linesForTag(tagKey, includeRaw)
    local currentMode = mode()
    if currentMode == "Off" then return {} end

    local def = Tags.get(tagKey)
    if def == nil or type(def.playerFacingStats) ~= "table" then return {} end

    local result = {}
    local limit = 99
    for _, row in ipairs(def.playerFacingStats) do
        local stat = row.stat
        local label = Loc.getOrFallback(row.labelKey, stat)
        table.insert(result, label .. ": " .. displayValue(stat, row.value))
        if currentMode == "Debug" or includeRaw == true then
            table.insert(result, tostring(stat) .. " = " .. tostring(row.value))
        end
        if #result >= limit then break end
    end
    return result
end

function AttachmentSystem.StatsDisplay.linesForStats(stats, includeRaw)
    local currentMode = mode()
    if currentMode == "Off" or type(stats) ~= "table" then return {} end
    local rows = {}
    for stat, value in pairs(stats) do
        local labelKey = Config.StatLabels and Config.StatLabels[stat]
        if labelKey and type(value) == "number" then
            table.insert(rows, { stat = stat, labelKey = labelKey, value = value })
        end
    end
    table.sort(rows, function(a, b) return tostring(a.stat) < tostring(b.stat) end)
    local result = {}
    for _, row in ipairs(rows) do
        local label = Loc.getOrFallback(row.labelKey, row.stat)
        table.insert(result, label .. ": " .. displayValue(row.stat, row.value))
        if currentMode == "Debug" or includeRaw == true then
            table.insert(result, tostring(row.stat) .. " = " .. tostring(row.value))
        end
    end
    return result
end
