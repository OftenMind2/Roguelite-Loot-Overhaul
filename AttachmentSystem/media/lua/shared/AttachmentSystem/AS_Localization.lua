AttachmentSystem = AttachmentSystem or {}
AttachmentSystem.Loc = AttachmentSystem.Loc or {}

local Loc = AttachmentSystem.Loc

local fallbackEN = {
    IGUI_AS_Tooltip_Attachment = "Attachment",
    IGUI_AS_Tooltip_Identity = "Identity",
    IGUI_AS_Tooltip_Quality = "Quality",
    IGUI_AS_Tooltip_Tags = "Properties",
    IGUI_AS_Tooltip_Bonuses = "Bonuses",
    IGUI_AS_Tooltip_Origin = "Origin",
    IGUI_AS_Tooltip_Known = "Knowledge",
    IGUI_AS_Tooltip_Adaptation = "Adaptation",
    IGUI_AS_Tooltip_Lifecycle = "Lifecycle",
    IGUI_AS_Tooltip_Maker = "Maker",
    IGUI_AS_Tooltip_Line = "Line",
    IGUI_AS_Tooltip_Potential = "Potential",
    IGUI_AS_Tooltip_Nickname = "Nickname",
    IGUI_AS_Tooltip_Salvage = "Can be salvaged as",
    IGUI_AS_Tooltip_Note = "Note",
    IGUI_AS_Tooltip_FieldNote = "Field note",
    IGUI_AS_Tooltip_Weakness = "Weakness",
    IGUI_AS_Tooltip_DebugCategory = "Category",
    IGUI_AS_Tooltip_DebugHiddenFlaws = "Hidden",
    IGUI_AS_Tooltip_DebugStats = "Stats",
    ContextMenu_AS_Submenu = "Attachment System",
    ContextMenu_AS_AppraiseItem = "Appraise item",
    ContextMenu_AS_WorkbenchAppraise = "Workbench appraisal",
    ContextMenu_AS_RepairReveal = "Check after repair",
    ContextMenu_AS_DebugPrintData = "AS: Print Data",
    ContextMenu_AS_DebugRevealAll = "AS: Reveal All",
    ContextMenu_AS_DebugRerollItem = "AS: Reroll Item",
    ContextMenu_AS_DebugClearData = "AS: Clear Item Data",
    ContextMenu_AS_DebugForceRare = "AS: Force Rare",
    ContextMenu_AS_DebugForceHiddenFlaw = "AS: Force Hidden Flaw",
    ContextMenu_AS_DebugForceHiddenStrength = "AS: Force Hidden Strength",
    ContextMenu_AS_DebugExportRegistry = "AS: Export Item Registry",
    ContextMenu_AS_DebugPrintLootStats = "AS: Print Loot Stats",
    ContextMenu_AS_DebugValidateLocalization = "AS: Validate Localization",
    ContextMenu_AS_DebugRunAudit = "AS: Run Full Audit",
    IGUI_AS_None = "None",
    IGUI_AS_Repair_MaterialSaved = "Repaired with precision! Material conserved.",
}

local fallbackRU = {
    IGUI_AS_Tooltip_Attachment = "Attachment",
    IGUI_AS_Tooltip_Identity = "Модель",
    IGUI_AS_Tooltip_Quality = "Качество",
    IGUI_AS_Tooltip_Tags = "Свойства",
    IGUI_AS_Tooltip_Bonuses = "Бонусы",
    IGUI_AS_Tooltip_Origin = "Происхождение",
    IGUI_AS_Tooltip_Known = "Изученность",
    IGUI_AS_Tooltip_Adaptation = "Привычка",
    IGUI_AS_Tooltip_Lifecycle = "Статус",
    IGUI_AS_Tooltip_Maker = "Производитель",
    IGUI_AS_Tooltip_Line = "Серия",
    IGUI_AS_Tooltip_Potential = "Потенциал",
    IGUI_AS_Tooltip_Nickname = "Прозвище",
    IGUI_AS_Tooltip_Salvage = "Можно разобрать на",
    IGUI_AS_Tooltip_Note = "Заметка",
    IGUI_AS_Tooltip_FieldNote = "Полевой тест",
    IGUI_AS_Tooltip_Weakness = "Слабость",
    IGUI_AS_Tooltip_DebugCategory = "Категория",
    IGUI_AS_Tooltip_DebugHiddenFlaws = "Скрыто",
    IGUI_AS_Tooltip_DebugStats = "Статы",
    ContextMenu_AS_Submenu = "Attachment System",
    ContextMenu_AS_AppraiseItem = "Оценить предмет",
    ContextMenu_AS_WorkbenchAppraise = "Точная оценка",
    ContextMenu_AS_RepairReveal = "Проверить после ремонта",
    ContextMenu_AS_DebugPrintData = "AS: Print Data",
    ContextMenu_AS_DebugRevealAll = "AS: Reveal All",
    ContextMenu_AS_DebugRerollItem = "AS: Reroll Item",
    ContextMenu_AS_DebugClearData = "AS: Clear Item Data",
    ContextMenu_AS_DebugForceRare = "AS: Force Rare",
    ContextMenu_AS_DebugForceHiddenFlaw = "AS: Force Hidden Flaw",
    ContextMenu_AS_DebugForceHiddenStrength = "AS: Force Hidden Strength",
    ContextMenu_AS_DebugExportRegistry = "AS: Export Item Registry",
    ContextMenu_AS_DebugPrintLootStats = "AS: Print Loot Stats",
    ContextMenu_AS_DebugValidateLocalization = "AS: Validate Localization",
    ContextMenu_AS_DebugRunAudit = "AS: Run Full Audit",
    IGUI_AS_None = "Нет",
    IGUI_AS_Repair_MaterialSaved = "Отремонтировано с высокой точностью! Материал сохранен.",

    IGUI_AS_Rarity_Worn = "Изношенный",
    IGUI_AS_Rarity_Common = "Обычный",
    IGUI_AS_Rarity_Good = "Хороший",
    IGUI_AS_Rarity_Rare = "Редкий",
    IGUI_AS_Rarity_Exceptional = "Исключительный",
    IGUI_AS_Rarity_Unique = "Уникальный",
    IGUI_AS_Rarity_Risky = "Рискованный",

    IGUI_AS_Knowledge_Unknown = "Не проверен",
    IGUI_AS_Knowledge_LookedOver = "Осмотрен бегло",
    IGUI_AS_Knowledge_Inspected = "Осмотрен",
    IGUI_AS_Knowledge_FieldTested = "Проверен в деле",
    IGUI_AS_Knowledge_Proven = "Проверенный",

    IGUI_AS_Adaptation_None = "Нет",
    IGUI_AS_Adaptation_GettingUsed = "Привыкаешь",
    IGUI_AS_Adaptation_Familiar = "Знакомый",
    IGUI_AS_Adaptation_Trusted = "Надёжный",

    IGUI_AS_Lifecycle_Generated = "Найден",
    IGUI_AS_Lifecycle_Handled = "В руках",
    IGUI_AS_Lifecycle_Tested = "Проверен",
    IGUI_AS_Lifecycle_Proven = "Доказал себя",
    IGUI_AS_Lifecycle_Trusted = "Надёжный",
    IGUI_AS_Lifecycle_Named = "Именной",

    IGUI_AS_Origin_Storage = "Со склада",
    IGUI_AS_Origin_CorpseWorn = "С трупа",
    IGUI_AS_Origin_GarageKept = "Из гаража",
    IGUI_AS_Origin_RoadWorn = "Дорожный",
    IGUI_AS_Origin_Military = "Военный",
    IGUI_AS_Origin_Domestic = "Домашний",
    IGUI_AS_Origin_Neglected = "Запущенный",
    IGUI_AS_Origin_Improvised = "Самодельный",
    IGUI_AS_Origin_WellKept = "Ухоженный",
    IGUI_AS_Origin_FireDamaged = "После пожара",

    IGUI_AS_Stat_ConditionLoss = "Износ",
    IGUI_AS_Stat_UseTime = "Скорость действия",
    IGUI_AS_Stat_EquipTime = "Надевание",
    IGUI_AS_Stat_AccessTime = "Доступ",
    IGUI_AS_Stat_EnduranceCost = "Выносливость",
    IGUI_AS_Stat_FatigueGain = "Усталость",
    IGUI_AS_Stat_Weight = "Вес",
    IGUI_AS_Stat_RepairCost = "Стоимость ремонта",
    IGUI_AS_Stat_RepairSuccess = "Шанс ремонта",
    IGUI_AS_Stat_WetnessGain = "Намокание",
    IGUI_AS_Stat_DryingTime = "Сушка",
    IGUI_AS_Stat_Noise = "Шум",
    IGUI_AS_Stat_Comfort = "Комфорт",
    IGUI_AS_Stat_Reliability = "Надёжность",
    IGUI_AS_Stat_HiddenDefectChance = "Риск скрытого дефекта",
    IGUI_AS_Stat_AdaptationGain = "Привыкание",
    IGUI_AS_Stat_InspectDifficulty = "Сложность осмотра",
    IGUI_AS_Stat_FieldRevealChance = "Шанс раскрытия",
    IGUI_AS_Stat_Damage = "Урон",
    IGUI_AS_Stat_SwingTime = "Скорость удара",
    IGUI_AS_Stat_RecoveryTime = "Восстановление",
    IGUI_AS_Stat_KnockdownChance = "Сбивание",
    IGUI_AS_Stat_FumbleChance = "Неловкость",
    IGUI_AS_Stat_JamChance = "Осечки",
    IGUI_AS_Stat_AimTime = "Прицеливание",
    IGUI_AS_Stat_Accuracy = "Точность",
    IGUI_AS_Stat_Capacity = "Вместимость",
    IGUI_AS_Stat_BatteryUse = "Расход батареи",
    IGUI_AS_Stat_LightRadius = "Свет",
    IGUI_AS_Stat_HeatPenalty = "Жара",
    IGUI_AS_Stat_ColdProtection = "Холод",
    IGUI_AS_Stat_ScratchDefense = "Защита от царапин",
    IGUI_AS_Stat_BiteDefense = "Защита от укусов",
    IGUI_AS_Stat_FootProtection = "Защита стопы",
    IGUI_AS_Stat_HandProtection = "Защита рук",
    IGUI_AS_Stat_SlipRisk = "Скольжение",
}

local tagRU = {
    Reliable = "Надёжный", Maintained = "Обслуженный", Repairable = "Ремонтопригодный", Lightweight = "Лёгкий",
    Heavy = "Тяжёлый", Comfortable = "Удобный", Stiff = "Жёсткий", WornTag = "Потрёпанный", Dirty = "Грязный",
    Damp = "Сырой", Suspicious = "Подозрительный", HighPotential = "Высокий потенциал", BadRepair = "Плохой ремонт",
    Handmade = "Самодельный", Proven = "Проверенный", Adapted = "Привычный", Clean = "Чистый", Oily = "Масляный",
    Rugged = "Крепкий", Fragile = "Хрупкий", Reinforced = "Усиленный", Unstable = "Нестабильный",
    GoodRepair = "Хороший ремонт", Sooty = "Закопчённый", Dry = "Сухой", Damaged = "Повреждённый", Dusty = "Пыльный",
    SharpEdge = "Острая кромка", Dull = "Тупой", Balanced = "Сбалансированный", HeavyHit = "Тяжёлый удар",
    LightSwing = "Лёгкий замах", StrongHandle = "Крепкая рукоять", LooseGrip = "Слабый хват", HiddenCrack = "Скрытая трещина",
    BadBalance = "Плохой баланс", CleanMechanism = "Чистый механизм", BadBolt = "Плохой затвор",
    HardRecoil = "Жёсткая отдача", SmoothAction = "Плавный ход", WornBarrel = "Изношенный ствол", GoodFit = "Хорошая посадка",
    BadGunsmithing = "Плохая оружейная работа", DryStored = "Хранился сухо", Organized = "Организованный",
    QuickAccess = "Быстрый доступ", Deep = "Глубокий", Spacious = "Вместительный", Waterproof = "Водостойкий",
    WeakStraps = "Слабые ремни", GoodFitBag = "Удобная посадка", ForeignAdjustment = "Чужая подгонка",
    TornSeam = "Разошедшийся шов", ReinforcedBottom = "Усиленное дно", BrokenIn = "Разношенный",
    HardSole = "Жёсткая подошва", StrongSole = "Крепкая подошва", Slippery = "Скользкий", Leaky = "Протекает",
    FastDrying = "Быстро сохнет", Quiet = "Тихий", UnevenWear = "Неравномерный износ", Breathable = "Дышащий",
    Warm = "Тёплый", DenseFabric = "Плотная ткань", SoftFabric = "Мягкая ткань", BadZipper = "Плохая молния",
    GoodZipper = "Хорошая молния", ReinforcedStitching = "Усиленная строчка", ForeignFitCloth = "Чужая посадка",
    HiddenTear = "Скрытый надрыв", FlexibleFit = "Свободный крой", ReinforcedKnees = "Усиленные колени",
    LooseHem = "Свободный край", WornSeat = "Потёртое сиденье", HiddenPocket = "Скрытый карман",
    GoodCore = "Хорошая основа", TrueBalance = "Истинный баланс", DryInterior = "Сухая внутренняя часть",
    BetterStitching = "Крепкая строчка", StrongFrame = "Крепкий каркас", StrongGrip = "Крепкий хват",
    ThickLeather = "Толстая кожа", ThinGloves = "Тонкие перчатки", WetHands = "Промокают", TornFinger = "Порванный палец",
    SnugFit = "Плотная посадка", WarmLining = "Тёплая подкладка", SunFaded = "Выцвел", LooseBand = "Слабый обод",
    ThinCrown = "Тонкий верх", Precise = "Точный", Rough = "Грубый", Rusty = "Ржавый", GoodSteel = "Хорошая сталь",
    PoorlySharpened = "Плохо заточен", Craftsman = "Мастеровой", Bright = "Яркий", Efficient = "Экономичный",
    BadContact = "Плохой контакт", CleanContacts = "Чистые контакты", WaterResistant = "Влагостойкий",
    CrackedCase = "Треснувший корпус", WeakBatteryCap = "Слабая крышка батареи",
    IntactCircuit = "Целая схема", DeadBattery = "Севшая батарея", Salvageable = "На детали",
    Sterile = "Стерильный", CleanMedical = "Чистый", DirtyMedical = "Грязный", DampMedical = "Сырой",
    Sealed = "Запечатанный", DamagedPackage = "Повреждённая упаковка", Expired = "Просроченный",
    DryPages = "Сухие страницы", WetPages = "Мокрые страницы", OwnerNotes = "Заметки владельца",
    TornPages = "Порванные страницы", WellPreserved = "Хорошо сохранился", SootyPages = "Закопчённые страницы",
    StainedPages = "Пятна на страницах", Calibrated = "Откалиброванный", PoorFitPart = "Плохая подгонка",
    SparePart = "Запасная деталь", Scuffed = "Потёртый", Intact = "Целый", Cracked = "Треснувший",
    UsefulParts = "Полезные детали", OwnerMarked = "С меткой владельца", SmoothInk = "Плавные чернила",
    FadingInk = "Выцветающие чернила", FirmClip = "Крепкая клипса", BentTip = "Погнутый наконечник",
    Fresh = "Свежий", Stale = "Несвежий", SealedFood = "Запечатанный", Bruised = "Помятый",
}

local tagDescRU = {
    Waterproof = "Лучше переносит сырость.", Organized = "Предметы внутри быстрее доставать.",
    WeakStraps = "Скрытый риск при перегрузе.", HighPotential = "Может стать лучше после ремонта.",
    BadRepair = "Старый плохой ремонт может подвести.", StrongHandle = "Рукоять держится лучше.",
    LooseGrip = "Хват может подвести.", FastDrying = "Сохнет быстрее.",
    Warm = "Лучше в холод, хуже в жару.", Breathable = "Лучше в жару, хуже в холод.",
    DenseFabric = "Немного лучше защищает от царапин.", SoftFabric = "Удобнее, но хуже защищает.",
    BetterStitching = "Строчка крепче, чем кажется.", HiddenPocket = "Полезный карман заметен после проверки.",
    DryInterior = "Внутри суше, чем снаружи.", StrongFrame = "Лучше держит нагрузку.",
    Bright = "Светит дальше, но быстрее ест батарею.", Efficient = "Экономит батарею, но свет слабее.",
    BadContact = "Может подвести в плохих условиях.", CleanMechanism = "Меньше риск осечки.",
}

local function isRussian()
    if getCore then
        local ok, core = pcall(getCore)
        if ok and core and core.getOptionLanguageName then
            local okLang, value = pcall(core.getOptionLanguageName, core)
            local language = okLang and string.lower(tostring(value)) or ""
            return string.find(language, "ru", 1, true) ~= nil or string.find(language, "рус", 1, true) ~= nil
        end
    end
    return true
end

local function currentFallback()
    return isRussian() and fallbackRU or fallbackEN
end

local function dynamicFallback(key)
    if AttachmentSystem.Config == nil then return nil end
    local tagId = string.match(tostring(key), "^IGUI_AS_Tag_(.+)$")
    if tagId and AttachmentSystem.Config.Tags and AttachmentSystem.Config.Tags[tagId] then
        if isRussian() then return tagRU[tagId] or "Свойство" end
        return AttachmentSystem.Config.Tags[tagId].display or tagId
    end
    local tagDescId = string.match(tostring(key), "^IGUI_AS_TagDesc_(.+)$")
    if tagDescId then
        if isRussian() then return tagDescRU[tagDescId] or "" end
        return AttachmentSystem.Config.TagNotes and AttachmentSystem.Config.TagNotes[tagDescId] or ""
    end
    local originId = string.match(tostring(key), "^IGUI_AS_Origin_(.+)$")
    if originId and AttachmentSystem.Config.Origins and AttachmentSystem.Config.Origins[originId] then
        if isRussian() then return fallbackRU[key] or originId end
        return AttachmentSystem.Config.Origins[originId].display or originId
    end

    local makerId = string.match(tostring(key), "^IGUI_AS_Maker_(.+)$")
    if makerId and AttachmentSystem.Config.Makers and AttachmentSystem.Config.Makers[makerId] then
        if isRussian() then
            local makersRU = {
                BluegrassOutdoor = "Bluegrass Outdoor",
                WestPointSurplus = "West Point Surplus",
                MuldraughToolworks = "Muldraugh Toolworks",
                RiversideOutfitters = "Riverside Outfitters",
                RosewoodDomestic = "Rosewood Domestic",
                BlackridgeIndustrial = "Blackridge Industrial",
                HarlanSons = "Harlan & Sons",
                RedLanternElectronics = "Red Lantern Electronics",
                AshfordSalvage = "Ashford Salvage",
                KnoxCountySupply = "Knox County Supply"
            }
            return makersRU[makerId] or AttachmentSystem.Config.Makers[makerId].display or makerId
        end
        return AttachmentSystem.Config.Makers[makerId].display or makerId
    end

    local lineId = string.match(tostring(key), "^IGUI_AS_Line_(.+)$")
    if lineId and AttachmentSystem.Config.Lines and AttachmentSystem.Config.Lines[lineId] then
        if isRussian() then
            local linesRU = {
                RidgeRunner = "Ridge Runner",
                LongHaul = "Long Haul",
                IronSole = "Iron Sole",
                Workline = "Workline",
                Floodbeam = "Floodbeam",
                Summerweight = "Summerweight",
                OldSteel = "Old Steel",
                CountyPack = "County Pack",
                Stormlamp = "Stormlamp",
                FieldEdge = "Field Edge"
            }
            return linesRU[lineId] or AttachmentSystem.Config.Lines[lineId].display or lineId
        end
        return AttachmentSystem.Config.Lines[lineId].display or lineId
    end

    local nicknameId = string.match(tostring(key), "^IGUI_AS_Nickname_(.+)$")
    if nicknameId and AttachmentSystem.Config.Nicknames and AttachmentSystem.Config.Nicknames[nicknameId] then
        if isRussian() then
            local nicknamesRU = {
                LongHaul = "Long Haul",
                OldReliable = "Старый вояка",
                RainKeeper = "Хранитель дождя",
                SecondSkin = "Вторая кожа",
                QuietStep = "Бесшумный шаг",
                Workhorse = "Рабочая лошадка"
            }
            return nicknamesRU[nicknameId] or AttachmentSystem.Config.Nicknames[nicknameId].display or nicknameId
        end
        return AttachmentSystem.Config.Nicknames[nicknameId].display or nicknameId
    end

    local simpleId = string.match(tostring(key), "^IGUI_AS_Rarity_(.+)$")
        or string.match(tostring(key), "^IGUI_AS_Knowledge_(.+)$")
        or string.match(tostring(key), "^IGUI_AS_Adaptation_(.+)$")
        or string.match(tostring(key), "^IGUI_AS_Lifecycle_(.+)$")
    return simpleId
end

function Loc.get(key)
    if key == nil then return "" end
    if getText then
        local ok, value = pcall(getText, key)
        if ok and value ~= nil and value ~= key then return value end
    end
    local fb = currentFallback()
    return fb[key] or fallbackEN[key] or dynamicFallback(key) or tostring(key)
end

function Loc.isRussian()
    return isRussian()
end

function Loc.getOrFallback(key, defaultValue)
    local value = Loc.get(key)
    if value == nil or value == "" or value == key then
        return defaultValue or tostring(key)
    end
    return value
end

function Loc.tagName(tagId) return Loc.getOrFallback("IGUI_AS_Tag_" .. tostring(tagId), tostring(tagId)) end
function Loc.tagDescription(tagId) return Loc.getOrFallback("IGUI_AS_TagDesc_" .. tostring(tagId), "") end
function Loc.originName(originId) return Loc.getOrFallback("IGUI_AS_Origin_" .. tostring(originId), tostring(originId)) end
function Loc.rarityName(rarityId) return Loc.getOrFallback("IGUI_AS_Rarity_" .. tostring(rarityId), tostring(rarityId)) end
function Loc.knowledgeName(knowledgeId) return Loc.getOrFallback("IGUI_AS_Knowledge_" .. tostring(knowledgeId), tostring(knowledgeId)) end
function Loc.adaptationName(adaptationId) return Loc.getOrFallback("IGUI_AS_Adaptation_" .. tostring(adaptationId), tostring(adaptationId)) end
function Loc.makerName(makerId) return Loc.getOrFallback("IGUI_AS_Maker_" .. tostring(makerId), tostring(makerId)) end
function Loc.lineName(lineId) return Loc.getOrFallback("IGUI_AS_Line_" .. tostring(lineId), tostring(lineId)) end
function Loc.nicknameName(nicknameId) return Loc.getOrFallback("IGUI_AS_Nickname_" .. tostring(nicknameId), tostring(nicknameId)) end
function Loc.lifecycleName(lifecycleId) return Loc.getOrFallback("IGUI_AS_Lifecycle_" .. tostring(lifecycleId), tostring(lifecycleId)) end
