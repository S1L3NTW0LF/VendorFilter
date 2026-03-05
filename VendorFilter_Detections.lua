-- VendorFilter_Detections.lua
-- Detection functions for various item types

-- Decor Detection
function VF.IsDecorItem(itemLink)
    return C_Item.IsDecorItem(itemLink)
end

-- Mount detection
function VF.IsMount(itemLink)
    local itemType, itemSubType = select(6, GetItemInfo(itemLink))
    return itemType == "Miscellaneous" and itemSubType == "Mount"
end

-- Pet detection
function VF.IsPet(itemLink)
    local itemID = GetItemInfoInstant(itemLink)
    if itemID then
        local speciesID = C_PetJournal.GetPetInfoByItemID(itemID)
        return speciesID ~= nil
    end
    return false
end

-- Toy detection
function VF.IsToy(itemLink)
    local itemID = GetItemInfoInstant(itemLink)
    if itemID then
        local toyName = C_ToyBox.GetToyInfo(itemID)
        return toyName ~= nil
    end
    return false
end

-- Cosmetic detection
function VF.IsCosmetic(itemLink)
    local itemType, itemSubType = select(6, GetItemInfo(itemLink))
    return itemType == "Armor" and itemSubType == "Cosmetic"
end

-- Ensemble detection
function VF.IsEnsembleItem(itemLink)
    return VF.IsEnsemble(itemLink)
end

-- Head gear detection
function VF.IsHead(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_HEAD"
end

-- Neck gear detection
function VF.IsNeck(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_NECK"
end

--- Back gear detection
function VF.IsBack(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_CLOAK"
end

-- Chest gear detection
function VF.IsChest(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_CHEST"
end

-- Shoulder gear detection
function VF.IsShoulder(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_SHOULDER"
end

-- Legs gear detection
function VF.IsLegs(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_LEGS"
end

-- Feet gear detection
function VF.IsFeet(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_FEET"
end

-- Hands gear detection
function VF.IsHands(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_HAND"
end

-- Waist gear detection
function VF.IsWaist(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_WAIST"
end

-- Wrist gear detection
function VF.IsWrist(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_WRIST"
end

-- Finger gear detection
function VF.IsFinger(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_FINGER"
end

-- Trinket gear detection
function VF.IsTrinket(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    return equipLoc == "INVTYPE_TRINKET"
end

-- Any cosmetic detection (either cosmetic armor or ensemble)
function VF.IsAnyCosmetic(itemLink)
    return VF.IsCosmetic(itemLink) or VF.IsEnsemble(itemLink)
end

-- Weapon detection (1H, 2H, Ranged, Offhand, Shield, Holdable)
function VF.IsWeapon(itemLink)
    local equipLoc = select(9, GetItemInfo(itemLink))
    local weaponTypes = {
        INVTYPE_WEAPON = true,
        INVTYPE_2HWEAPON = true,
        INVTYPE_WEAPONMAINHAND = true,
        INVTYPE_WEAPONOFFHAND = true,
        INVTYPE_RANGED = true,
        INVTYPE_SHIELD = true,
        INVTYPE_HOLDABLE = true,
    }
    return weaponTypes[equipLoc] or false
end


local scanner = CreateFrame("GameTooltip", "VendorFilterScanner", nil, "GameTooltipTemplate")
scanner:SetOwner(WorldFrame, "ANCHOR_NONE")

function VF.IsEnsemble(itemLink)
    if not itemLink then return false end

    local itemType, itemSubType = select(6, GetItemInfo(itemLink))
    --if itemType ~= "Container" then return false end

    -- Scan tooltip for the word "Ensemble"
    scanner:ClearLines()
    scanner:SetHyperlink(itemLink)

    for i = 1, scanner:NumLines() do
        local line = _G["VendorFilterScannerTextLeft" .. i]
        if line and line:GetText() and line:GetText():find("Ensemble") then
            return true
        end
        if line and line:GetText() and line:GetText():find("Collect the appearances") then
            return true
        end
    end

    return false
end


function VF.GetProfessionFromTooltip(itemLink)
    local scanner = CreateFrame("GameTooltip", "VFTooltipScanner", nil, "GameTooltipTemplate")
    scanner:SetOwner(WorldFrame, "ANCHOR_NONE")
    scanner:ClearLines()
    scanner:SetHyperlink(itemLink)

    for i = 1, scanner:NumLines() do
        local text = _G["VFTooltipScannerTextLeft"..i]:GetText()
        if text then
            -- Match common profession phrases
            for _, prof in ipairs(VF.professionLabels) do
                if string.find(text, prof) then
                    return prof
                end
            end
        end
    end
end
