

local hideEmptyCategories = true
local availableFilters = {}
local _, class = UnitClass("player")

local CLASS_ARMOR = {
    WARRIOR = "Plate",
    PALADIN = "Plate",
    DEATHKNIGHT = "Plate",
    DEMONHUNTER = "Leather",
    ROGUE = "Leather",
    MONK = "Leather",
    DRUID = "Leather",
    HUNTER = "Mail",
    SHAMAN = "Mail",
    EVOKER = "Mail",
    MAGE = "Cloth",
    PRIEST = "Cloth",
    WARLOCK = "Cloth",
}

local ARMOR_TYPES = {
    ["Cloth"] = true,
    ["Leather"] = true,
    ["Mail"] = true,
    ["Plate"] = true,
}

local preferredArmor = CLASS_ARMOR[class]

local function ScanVendor()
    wipe(availableFilters)  -- Clear previous scan

    for i = 1, GetMerchantNumItems() do
        local itemLink = GetMerchantItemLink(i)
        if itemLink then
            local itemType, itemSubType, _, equipSlot = select(6, GetItemInfo(itemLink))
            
            local nonEquipSlots = {
                ["INVTYPE_NON_EQUIP_IGNORE"] = true,
                ["INVTYPE_BAG"] = true,
                ["INVTYPE_TABARD"] = true,
                ["INVTYPE_RELIC"] = true,
                ["INVTYPE_HOLDABLE"] = true,  -- optional
            }

            local slotLabels = {
                ["INVTYPE_HEAD"] = "Head",
                ["INVTYPE_NECK"] = "Neck",
                ["INVTYPE_SHOULDER"] = "Shoulder",
                ["INVTYPE_CLOAK"] = "Back",
                ["INVTYPE_CHEST"] = "Chest",
                ["INVTYPE_WAIST"] = "Waist",
                ["INVTYPE_LEGS"] = "Legs",
                ["INVTYPE_FEET"] = "Feet",
                ["INVTYPE_WRIST"] = "Wrist",
                ["INVTYPE_HAND"] = "Hands",
                ["INVTYPE_FINGER"] = "Rings",
                ["INVTYPE_TRINKET"] = "Trinkets",
                ["INVTYPE_WEAPON"] = "Weapons",
                ["INVTYPE_2HWEAPON"] = "Weapons",
                ["INVTYPE_WEAPONMAINHAND"] = "Weapons",
                ["INVTYPE_WEAPONOFFHAND"] = "Weapons",
                ["INVTYPE_RANGED"] = "Weapons",
                ["INVTYPE_SHIELD"] = "Weapons",
                ["INVTYPE_HOLDABLE"] = "Weapons",
            }




            local label = slotLabels[equipSlot]

            if equipSlot and not nonEquipSlots[equipSlot] and label then
                    availableFilters["Equipable"] = true
                    availableFilters[label] = true
            elseif VF.IsMount(itemLink) then
                availableFilters["Mounts"] = true
            elseif itemType == "Recipe" then
                availableFilters["Patterns"] = true     
                local profession = VF.GetProfessionFromTooltip(itemLink)
                if profession then
                    availableFilters[profession] = true
                end
            elseif VF.IsPet(itemLink) then
                availableFilters["Pets"] = true
            elseif VF.IsToy(itemLink) then
                availableFilters["Toys"] = true
            elseif VF.IsAnyCosmetic(itemLink) then
                availableFilters["Cosmetic Items"] = true
            elseif VF.IsDecorItem(itemLink) then
                availableFilters["Decor"] = true
            end
        end
    end
end



local filterType = "All"

-- Create dropdown menu
local dropdown = CreateFrame("Frame", "VendorFilterDropdown", MerchantFrame, "UIDropDownMenuTemplate")
dropdown:SetPoint("TOPLEFT", MerchantFrame, "TOPLEFT", 30, -30)
UIDropDownMenu_SetWidth(dropdown, 90)
UIDropDownMenu_SetText(dropdown, "Show All")

local function UpdateDropdownLabel()
    local label = filterType or "All"
    if label == "Cosmetic Items" then
        label = "Cosmetics"
    end
    dropdown.Text:SetText(label)
end

local function SetFilter(self, arg1)
    filterType = arg1
    UpdateDropdownLabel()
    MerchantFrame_Update()
end

local function SectionSpacer()
    local info = UIDropDownMenu_CreateInfo()
    info.text = " " -- blank line
    info.notCheckable = true
    info.disabled = true
    UIDropDownMenu_AddButton(info)
end

local function SectionHeader(title)
    local info = UIDropDownMenu_CreateInfo()
    info.text = title
    info.isTitle = true
    info.notCheckable = true
    info.disabled = true
    UIDropDownMenu_AddButton(info)
end

local function SectionEmptyMessage(message)
    local info = UIDropDownMenu_CreateInfo()
    info.text = message
    info.notCheckable = true
    info.disabled = true
    UIDropDownMenu_AddButton(info)
end

UIDropDownMenu_Initialize(dropdown, function(self, level)

        if level ~= 1 then return end
 
        local numCollectibleItems = 0
        local numEquipItems = 0
        local numProfItems = 0

        for _, label in ipairs(VF.Collectibles) do
            if availableFilters[label] then
                numCollectibleItems = numCollectibleItems + 1
            end
        end

        for _, label in ipairs(VF.equipableSlot) do
            if availableFilters[label] then
                numEquipItems = numEquipItems + 1
            end
        end

        for _, profession in ipairs(VF.professionLabels) do
            if availableFilters[profession] then
                numProfItems = numProfItems + 1
            end
        end


        if (numEquipItems > 0) then
            -- Only show Options if there are equipable items at the vendor
            SectionHeader("Options")
            -- Checkbox: Show All Armor Types
            local info = UIDropDownMenu_CreateInfo()
            info.text = "Include All Armor Types"
            info.keepShownOnClick = true          -- keeps dropdown open when clicked
            info.isNotRadio = true                -- makes it a checkbox, not a radio button
            info.checked = VendorFilterDB.showAllArmor or false

            info.tooltipTitle = "Armor Types"
            info.tooltipText = "\nChecking this will show all armor types - Cloth, Leather, Mail, Plate.   \n\nOtherwise, only the preferred armor type for your class will be shown."
            info.tooltipOnButton = true   -- required to show tooltip on hover

            info.func = function(self)
                VendorFilterDB.showAllArmor = not VendorFilterDB.showAllArmor
                MerchantFrame_Update()
            end

            UIDropDownMenu_AddButton(info, level)

            SectionSpacer()
        end
        SectionHeader("Filters")
        -- Show All option
        local info = UIDropDownMenu_CreateInfo()
        label = "Show All"
        info.text = label
        info.arg1 = label
        info.func = SetFilter
        info.checked = (filterType == label)

        info.tooltipTitle = "Show All"
        info.tooltipText = "\nNo Filters Applied.  This shows all items at the vendor.  \n\nUse the filters below to show only specific types of items, such as mounts, pets, toys, or specific equipment slots.  \n\nKnown items will always be faded out based on your settings."
        info.tooltipOnButton = true   -- required to show tooltip on hover

        UIDropDownMenu_AddButton(info, level)


        -- Collectibles
        if (numCollectibleItems > 0) then
            SectionSpacer()
            SectionHeader("Collectibles")
        elseif (hideEmptyCategories == false) then
            SectionSpacer()
            SectionHeader("Collectibles")
            SectionEmptyMessage("None At Vendor")
        end

        for _, label in ipairs(VF.Collectibles) do
            if availableFilters[label] then
                local info = UIDropDownMenu_CreateInfo()
                info.text = label
                info.arg1 = label
                info.func = SetFilter
                info.checked = (filterType == label)
                UIDropDownMenu_AddButton(info, level)
            end
        end
    


        -- Equipment
        if (numEquipItems > 0) then
            SectionSpacer()
            SectionHeader("Equipment")
        elseif (hideEmptyCategories == false) then
            SectionSpacer()
            SectionHeader("Equipment")
            SectionEmptyMessage("None At Vendor")
        end

        for _, label in ipairs(VF.equipableSlot) do
            if availableFilters[label] then
                local info = UIDropDownMenu_CreateInfo()
                info.text = label
                info.arg1 = label
                info.func = SetFilter
                info.checked = (filterType == label)
                UIDropDownMenu_AddButton(info, level)
            end
        end





        -- Patterns / Recipes
        if (numProfItems > 0) then
            SectionSpacer()
            SectionHeader("Patterns / Recipes")
        elseif (hideEmptyCategories == false) then
            SectionSpacer()
            SectionHeader("Patterns / Recipes")
            SectionEmptyMessage("None At Vendor")
        end

        for _, profession in ipairs(VF.professionLabels) do
            if availableFilters[profession] then
                local info = UIDropDownMenu_CreateInfo()
                info.text = profession
                info.arg1 = profession
                info.func = SetFilter
                info.checked = (filterType == profession)
                UIDropDownMenu_AddButton(info, level)
            end
        end
    


    --end
end)



-- Reuse the scanner frame created in VendorFilter_Detections.lua
local scanner = VendorFilterScanner

local function IsAlreadyKnown(itemLink)
    scanner:ClearLines()
    scanner:SetHyperlink(itemLink)

    for i = 1, scanner:NumLines() do
        local line = _G["VendorFilterScannerTextLeft" .. i]
        if line and line:GetText() then
            local text = line:GetText()
            local lower = text:lower()

            -- Toys, spells, etc.
            if text == ITEM_SPELL_KNOWN then
                return true
            end

            if lower:find("already known") then
                return true
            end

            -- Decor Items
            if VF.IsDecorItem(itemLink) then
                if text:find("Owned", 1, true) then
                    return true
                end
            end



            -- Pets: must be at least 1 collected
            local currentCount, maxCount = text:match("^Collected %((%d+)/(%d+)%)$")
            if currentCount and maxCount then
                currentCount = tonumber(currentCount)
                maxCount = tonumber(maxCount)

                if VendorFilterDB.countCompanionsAtLeastOne then
                    return currentCount > 0
                else
                    return currentCount == maxCount
                end
            end
        end
    end

    return false
end


local professionList = {
    ["Alchemy"] = true,
    ["Blacksmithing"] = true,
    ["Cooking"] = true,
    ["Enchanting"] = true,
    ["Engineering"] = true,
    ["Inscription"] = true,
    ["Jewelcrafting"] = true,
    ["Leatherworking"] = true,
    ["Tailoring"] = true,
}


local function ResetMerchantButtons()
    for i = 1, MERCHANT_ITEMS_PER_PAGE do
        local button = _G["MerchantItem" .. i]
        if button then
            button:Show()
            button:SetAlpha(1)
        end
    end
end


-- Hook vendor update
hooksecurefunc("MerchantFrame_Update", function()
    C_Timer.After(0.05, function()

        local isBuyMode = (MerchantFrame.selectedTab == 1)

        if not isBuyMode then
            ResetMerchantButtons()
            return
        end


        for i = 1, MERCHANT_ITEMS_PER_PAGE do
            local button = _G["MerchantItem" .. i]
            local index = i + (MerchantFrame.page - 1) * MERCHANT_ITEMS_PER_PAGE
            local itemLink = GetMerchantItemLink(index)
            local itemType, itemSubType, _, equipSlot = select(6, GetItemInfo(itemLink or ""))

            if button and itemLink then

                local matches = true
                if filterType == "Mounts" then
                    matches = VF.IsMount(itemLink)
                elseif filterType == "Pets" then
                    matches = VF.IsPet(itemLink)
                elseif filterType == "Toys" then
                    matches = VF.IsToy(itemLink)
                elseif filterType == "Cosmetic Items" then
                    matches = VF.IsAnyCosmetic(itemLink)
                elseif filterType == "Decor" then
                    matches = VF.IsDecorItem(itemLink)
                elseif filterType == "Head" then
                    matches = VF.IsHead(itemLink)
                elseif filterType == "Back" then
                    matches = VF.IsBack(itemLink)
                elseif filterType == "Chest" then
                    matches = VF.IsChest(itemLink)
                elseif filterType == "Shoulder" then
                    matches = VF.IsShoulder(itemLink)			
                elseif filterType == "Waist" then
                    matches = VF.IsWaist(itemLink)			
                elseif filterType == "Hands" then
                    matches = VF.IsHands(itemLink)			
                elseif filterType == "Legs" then
                    matches = VF.IsLegs(itemLink)			
                elseif filterType == "Feet" then
                    matches = VF.IsFeet(itemLink)		
                elseif filterType == "Neck" then
                    matches = VF.IsNeck(itemLink)
                elseif filterType == "Wrist" then
                    matches = VF.IsWrist(itemLink)
                elseif filterType == "Rings" then
                    matches = VF.IsFinger(itemLink)  
                elseif filterType == "Trinkets" then
                    matches = VF.IsTrinket(itemLink)  
                elseif filterType == "Weapons" then
                    matches = VF.IsWeapon(itemLink)
                elseif professionList[filterType] then
                    matches = (VF.GetProfessionFromTooltip(itemLink) == filterType)
                end

                if VendorFilterDB.showAllArmor then
                    matches = matches and true
                elseif itemSubType == preferredArmor then
                    matches = matches and true
                elseif equipSlot == "INVTYPE_CLOAK" then
                    matches = matches and true
                elseif ARMOR_TYPES[itemSubType] then
                        matches = false
                end
 
                button:Show()

                -- Icon and button alpha
                if matches then
                    local known = IsAlreadyKnown(itemLink)

                    if (known) then
                        button:SetAlpha(VendorFilterDB.knownAlpha)
                    else
                        button:SetAlpha(1.0)
                    end

                    if button.icon then
                        button.icon:SetDesaturated(known)
                    end

                else
                    button:SetAlpha(VendorFilterDB.filteredAlpha)
                    if button.icon then
                        button.icon:SetDesaturated(true)
                    end
                end
            end
        end
    end)
end)


local f = CreateFrame("Frame")
f:RegisterEvent("GOSSIP_CLOSED")
f:SetScript("OnEvent", function()
    if MerchantFrame:IsShown() then
        MerchantFrame_Update()
    end
end)


local merchantFrame = CreateFrame("Frame")
merchantFrame:RegisterEvent("MERCHANT_SHOW")
merchantFrame:SetScript("OnEvent", function()
    if VendorFilterDB.resetFilterOnVendorOpen then
        SetFilter(nil, "Show All")
    end

    hideEmptyCategories = VendorFilterDB.hideEmptyCategories
    
    C_Timer.After(0.25, function()
        ScanVendor()
        UIDropDownMenu_Initialize(VendorFilterDropdown, InitializeDropdown)
    end)
end)


