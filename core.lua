local addonName, addon = ...

addon.defaults = {
    enabled = true,
    threshold = 400,
    duration = 5,
    delay = 30,
    font = "Friz Quadrata TT",
    fontSize = 96,
    alertX = 0,
    alertY = 150,
    minimapAngle = 90,
    sound = true,
    soundName = "Raid Warning",
    lowColor = { 1, 0.1, 0.1 },
    reloadColor = { 1, 0.82, 0 },
}

addon.builtinSounds = {
    ["Raid Warning"] = "Sound\\Interface\\RaidWarning.ogg",
    ["Level Up"] = "Sound\\Interface\\iLevelUp.ogg",
    ["Ready Check"] = "Sound\\Interface\\ReadyCheck.ogg",
    ["Map Ping"] = "Sound\\Interface\\MapPing.ogg",
    ["Alarm Clock"] = "Sound\\Interface\\AlarmClockWarning3.ogg",
}

local frame = CreateFrame("Frame")

function addon:InitDB()
    BearsLowArrowsDB = BearsLowArrowsDB or {}
    for key, value in pairs(self.defaults) do
        if BearsLowArrowsDB[key] == nil then
            BearsLowArrowsDB[key] = value
        end
    end
    if BearsLowArrowsDB.font:find("\\") then
        BearsLowArrowsDB.font = self.defaults.font
    end
    self.db = BearsLowArrowsDB
    self:ApplyAlertPosition()
end

function addon:GetLSM()
    return LibStub("LibSharedMedia-3.0", true)
end

function addon:GetFontList()
    local LSM = self:GetLSM()
    if LSM then
        return LSM:List("font")
    end
    return { self.defaults.font }
end

function addon:GetFontPath(name)
    local LSM = self:GetLSM()
    return LSM and LSM:Fetch("font", name, true) or STANDARD_TEXT_FONT
end

function addon:GetSoundList()
    local names, seen = {}, {}
    for name in pairs(self.builtinSounds) do
        seen[name] = true
        table.insert(names, name)
    end
    local LSM = self:GetLSM()
    if LSM then
        for _, name in ipairs(LSM:List("sound")) do
            if not seen[name] then
                seen[name] = true
                table.insert(names, name)
            end
        end
    end
    table.sort(names)
    return names
end

function addon:GetSoundPath(name)
    if self.builtinSounds[name] then
        return self.builtinSounds[name]
    end
    local LSM = self:GetLSM()
    return LSM and LSM:Fetch("sound", name, true) or nil
end

function addon:IsHunter()
    local _, class = UnitClass("player")
    return class == "HUNTER"
end

local AMMO_CLASS = 6
local AMMO_SUBCLASSES = { [1] = true, [2] = true, [3] = true }
local QUIVER_CLASS = 11
local RANGED_SLOT = INVSLOT_RANGED or 18
local AMMO_SLOT = INVSLOT_AMMO or 0
local REMINDER_SOUND_DELAY = 1
local ZONE_QUIET_SECONDS = 4

local function GetItemClass(itemID)
    local getInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local _, _, _, _, _, classID, subclassID = getInstant(itemID)
    return classID, subclassID
end

local function IsAmmo(itemID)
    local classID, subclassID = GetItemClass(itemID)
    return classID == AMMO_CLASS and AMMO_SUBCLASSES[subclassID] or false
end

local function IsQuiverBag(bag)
    local toInventoryID = (C_Container and C_Container.ContainerIDToInventoryID) or ContainerIDToInventoryID
    local itemID = GetInventoryItemID("player", toInventoryID(bag))
    if not itemID then
        return false
    end
    return (GetItemClass(itemID)) == QUIVER_CLASS
end

function addon:ScanQuivers()
    local total, quivers = 0, 0
    for bag = 1, (NUM_BAG_SLOTS or 4) do
        if IsQuiverBag(bag) then
            quivers = quivers + 1
            for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
                local info = C_Container.GetContainerItemInfo(bag, slot)
                if info and info.itemID and IsAmmo(info.itemID) then
                    total = total + (info.stackCount or 0)
                end
            end
        end
    end
    return total, quivers
end

function addon:GetRangedWeapon()
    local itemID = GetInventoryItemID and GetInventoryItemID("player", RANGED_SLOT)
    if not itemID then
        return nil
    end

    local getItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not getItemInfoInstant then
        return nil
    end

    local _, _, _, equipLoc, _, classID, subclassID = getItemInfoInstant(itemID)
    if equipLoc == "INVTYPE_THROWN" then
        return nil
    end

    local isRangedWeapon = equipLoc == "INVTYPE_RANGED" or equipLoc == "INVTYPE_RANGEDRIGHT"
    local subclasses = Enum and Enum.ItemWeaponSubclass or {}
    if not isRangedWeapon and Enum and Enum.ItemClass and Enum.ItemClass.Weapon and classID == Enum.ItemClass.Weapon then
        isRangedWeapon = subclassID == subclasses.Bows
            or subclassID == subclasses.Guns
            or subclassID == subclasses.Crossbow
    end

    if not isRangedWeapon then
        return nil
    end

    return {
        itemID = itemID,
        equipLoc = equipLoc,
        isGun = subclasses.Guns ~= nil and subclassID == subclasses.Guns,
    }
end

function addon:GetEquippedAmmoInfo()
    local itemID = GetInventoryItemID and GetInventoryItemID("player", AMMO_SLOT)
    if not itemID then
        return nil, nil
    end

    local getItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not getItemInfoInstant then
        return itemID, nil
    end

    local _, _, _, _, _, classID, subclassID = getItemInfoInstant(itemID)
    if classID ~= AMMO_CLASS then
        return itemID, nil
    end

    return itemID, subclassID
end

function addon:GetEquippedAmmoCount()
    if GetInventoryItemCount then
        return GetInventoryItemCount("player", AMMO_SLOT) or 0
    end

    local itemID = GetInventoryItemID and GetInventoryItemID("player", AMMO_SLOT)
    if not itemID then
        return 0
    end

    local info = C_Item and C_Item.GetItemInfo and C_Item.GetItemInfo(itemID)
    return (info and (info.stackCount or info.count)) or 1
end

function addon:GetBagAmmoSubclass()
    local getSlots = C_Container and C_Container.GetContainerNumSlots
    local getInfo = C_Container and C_Container.GetContainerItemInfo
    local getItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not (getSlots and getInfo and getItemInfoInstant) then
        return nil
    end

    for bag = 0, (NUM_BAG_SLOTS or 4) do
        for slot = 1, getSlots(bag) or 0 do
            local info = getInfo(bag, slot)
            if info and info.itemID then
                local _, _, _, _, _, classID, subclassID = getItemInfoInstant(info.itemID)
                if classID == AMMO_CLASS and AMMO_SUBCLASSES[subclassID] then
                    return subclassID
                end
            end
        end
    end

    return nil
end

function addon:HasAnyAmmoInBags()
    return self:GetBagAmmoSubclass() ~= nil
end

function addon:GetAmmoCount()
    return (self:ScanQuivers())
end

function addon:GetAmmoNoun()
    local weapon = self:GetRangedWeapon()
    if weapon then
        if weapon.isGun then
            return "Bullets"
        end
        return "Arrows"
    end

    local _, equippedSubclass = self:GetEquippedAmmoInfo()
    if equippedSubclass == 3 then
        return "Bullets"
    end
    if equippedSubclass == 2 then
        return "Arrows"
    end

    local bagSubclass = self:GetBagAmmoSubclass()
    if bagSubclass == 3 then
        return "Bullets"
    end

    return "Arrows"
end

function addon:IsMissingEquippedAmmo()
    if not (self.db.enabled and self:IsHunter()) then
        return nil
    end

    local weapon = self:GetRangedWeapon()
    if not weapon then
        return nil
    end

    if self:GetEquippedAmmoCount() > 0 then
        return nil
    end

    if not self:HasAnyAmmoInBags() then
        return nil
    end

    return "Equip " .. self:GetAmmoNoun()
end

function addon:GetAlertMessage()
    local count, quivers = self:ScanQuivers()
    local equipped = self:GetEquippedAmmoCount()
    local noun = self:GetAmmoNoun()
    local hasBagAmmo = self:HasAnyAmmoInBags()

    if count == 0 and equipped == 0 and not hasBagAmmo then
        return "Buy " .. noun, self.db.reloadColor
    end

    if quivers > 0 and count == 0 and (hasBagAmmo or equipped > 0) then
        local weapon = self:GetRangedWeapon()
        if weapon and weapon.isGun then
            return "RELOAD YOUR AMMO POUCH", self.db.reloadColor
        end
        return "RELOAD YOUR QUIVER", self.db.reloadColor
    end

    local missingAmmo = self:IsMissingEquippedAmmo()
    if missingAmmo then
        return missingAmmo, self.db.reloadColor
    end

    local displayCount = count
    if count == 0 and equipped > 0 then
        displayCount = equipped
    end

    return "LOW " .. string.upper(noun) .. ": " .. displayCount, self.db.lowColor
end

function addon:IsLow()
    if not (self.db.enabled and self:IsHunter()) then
        return false
    end
    if self:IsMissingEquippedAmmo() then
        return true
    end
    local count = self:GetAmmoCount()
    if count == 0 then
        return true
    end
    return count < self.db.threshold
end

function addon:IsZoneQuiet()
    return (self.soundMutedUntil or 0) > GetTime()
end

function addon:CancelReminderSound()
    if self.soundTimer then
        self.soundTimer:Cancel()
        self.soundTimer = nil
    end
end

function addon:ScheduleReminderSound()
    self:CancelReminderSound()
    self.soundTimer = C_Timer.NewTimer(REMINDER_SOUND_DELAY, function()
        addon.soundTimer = nil
        if not addon:IsZoneQuiet() and addon:IsLow() then
            addon:PlayAlertSound()
        end
    end)
end

function addon:Check()
    if not self.db then
        return
    end
    if self:IsLow() then
        if not self.cycleTimer then
            if self:IsZoneQuiet() then
                return
            end
            self:Remind()
        end
    elseif self.cycleTimer then
        self:StopReminders()
    end
end

function addon:Remind()
    if self.cycleTimer then
        self.cycleTimer:Cancel()
    end
    if not self:IsLow() then
        self:StopReminders()
        return
    end
    self:ShowAlertFor(self.db.duration)
    self:ScheduleReminderSound()
    local db = self.db
    self.cycleTimer = C_Timer.NewTimer(db.duration + db.delay, function()
        self:Remind()
    end)
end

function addon:StopReminders()
    if self.cycleTimer then
        self.cycleTimer:Cancel()
        self.cycleTimer = nil
    end
    if self.hideTimer then
        self.hideTimer:Cancel()
        self.hideTimer = nil
    end
    self:CancelReminderSound()
    self:HideAlert()
end

function addon:OnZoneChange()
    self.soundMutedUntil = GetTime() + ZONE_QUIET_SECONDS
    self:CancelReminderSound()
    C_Timer.After(ZONE_QUIET_SECONDS + 0.25, function()
        if addon.db then
            addon:Check()
        end
    end)
end

function addon:Test()
    self:CancelReminderSound()
    self:ShowAlertFor(self.db.duration)
    self:PlayAlertSound()
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ZONE_CHANGED")
frame:RegisterEvent("ZONE_CHANGED_INDOORS")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("UNIT_INVENTORY_CHANGED")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == addonName then
            addon:InitDB()
        end
    elseif event == "PLAYER_LOGIN" then
        addon:InitOptions()
        addon:InitMinimap()
        addon.soundMutedUntil = GetTime() + ZONE_QUIET_SECONDS
        C_Timer.NewTicker(2, function()
            addon:Check()
        end)
        addon:Check()
    elseif event == "PLAYER_ENTERING_WORLD"
        or event == "ZONE_CHANGED"
        or event == "ZONE_CHANGED_INDOORS"
        or event == "ZONE_CHANGED_NEW_AREA" then
        addon:OnZoneChange()
    elseif event == "UNIT_INVENTORY_CHANGED" and arg1 ~= "player" then
        return
    else
        addon:Check()
    end
end)
