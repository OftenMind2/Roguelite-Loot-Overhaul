AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.SafeMode = AttachmentSystem.SafeMode or {}

local SafeMode = AttachmentSystem.SafeMode

SafeMode.flags = SafeMode.flags or {
    Tooltips = true,
    LegacyTooltipFallback = false,
    PanelTooltip = true,
    P1Identity = true,
    Appraisal = true,
    PassiveScan = true,
    DebugActions = true,
    Effects = true,
    AuditAutoSafeMode = true,
}

SafeMode.disabledReasons = SafeMode.disabledReasons or {}

function SafeMode.isEnabled(feature)
    if feature == nil then return true end
    return SafeMode.flags[feature] ~= false
end

function SafeMode.disable(feature, reason)
    if feature == nil then return end
    SafeMode.flags[feature] = false
    SafeMode.disabledReasons[feature] = reason or "disabled"
    if print then
        print("[AttachmentSystem][SafeMode] disabled " .. tostring(feature) .. ": " .. tostring(reason or "disabled"))
    end
end

function SafeMode.enable(feature)
    if feature == nil then return end
    SafeMode.flags[feature] = true
    SafeMode.disabledReasons[feature] = nil
end

function SafeMode.reason(feature)
    return SafeMode.disabledReasons[feature]
end
