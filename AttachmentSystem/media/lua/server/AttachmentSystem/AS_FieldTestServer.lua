require "AttachmentSystem/AS_Scan"

AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Server = AttachmentSystem.Server or {}

function AttachmentSystem.Server.onFillContainer(roomType, containerType, container)
    AttachmentSystem.Scan.container(container, "loot-fill")
end

if Events and Events.OnFillContainer then
    Events.OnFillContainer.Add(AttachmentSystem.Server.onFillContainer)
end
