local defaults = {
    knownAlpha = 0.25,
    filteredAlpha = 0.1,
    countCompanionsAtLeastOne = true,
    resetFilterOnVendorOpen = true,
    hideEmptyCategories = true,
}

local function InitSettings()
    if not VendorFilterDB then
        VendorFilterDB = {}
    end

    for k, v in pairs(defaults) do
        if VendorFilterDB[k] == nil then
            VendorFilterDB[k] = v
        end
    end
end

local addonName = ...
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")

frame:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" and name == addonName then
        InitSettings()

        local panel = CreateFrame("Frame", "VendorFilterOptionsPanel", UIParent)
        panel.name = "Vendor Filter"

        -- Optional lifecycle hooks (can be empty or customized)
        panel.okay = function() end
        panel.cancel = function() end
        panel.OnDefault = function() end
        panel.OnRefresh = function() end

        -- Register with the new Settings system
        local canvasCategory, layout = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        local finalCategory = Settings.RegisterAddOnCategory(canvasCategory)
        panel.settingsCategory = finalCategory


        local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
        title:SetPoint("TOPLEFT", 16, -16)
        title:SetText("Vendor Filter Settings")

        -- Create the Known Alpha label
        local knownValueLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")

        -- Known Alpha Slider
        local knownSlider = CreateFrame("Slider", nil, panel, "OptionsSliderTemplate")
        knownSlider:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -30)
        knownSlider:SetMinMaxValues(0, 1)
        knownSlider:SetValueStep(0.05)
        knownSlider:SetObeyStepOnDrag(true)
        knownSlider:SetWidth(200)
        knownSlider:SetValue(VendorFilterDB.knownAlpha)
        knownSlider:SetScript("OnValueChanged", function(self, value)
            VendorFilterDB.knownAlpha = value
            knownValueLabel:SetText(string.format("%.2f", value))
            -- preview:SetAlpha(value)
        end)
        knownSlider.Text:SetText("Known Item Alpha")

        -- Set the label
        knownValueLabel:SetPoint("LEFT", knownSlider, "RIGHT", 10, 0)
        knownValueLabel:SetText(string.format("%.2f", VendorFilterDB.knownAlpha))

        -- Create the Filtered Alpha label
        local filteredValueLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")

        -- Filtered Alpha Slider
        local filteredSlider = CreateFrame("Slider", nil, panel, "OptionsSliderTemplate")
        filteredSlider:SetPoint("TOPLEFT", knownSlider, "BOTTOMLEFT", 0, -40)
        filteredSlider:SetMinMaxValues(0, 1)
        filteredSlider:SetValueStep(0.05)
        filteredSlider:SetObeyStepOnDrag(true)
        filteredSlider:SetWidth(200)
        filteredSlider:SetValue(VendorFilterDB.filteredAlpha)
        filteredSlider:SetScript("OnValueChanged", function(self, value)
            VendorFilterDB.filteredAlpha = value
            filteredValueLabel:SetText(string.format("%.2f", value))
            -- preview2:SetAlpha(value)
        end)
        filteredSlider.Text:SetText("Filtered Item Alpha")

        -- Set the label
        filteredValueLabel:SetPoint("LEFT", filteredSlider, "RIGHT", 10, 0)
        filteredValueLabel:SetText(string.format("%.2f", VendorFilterDB.filteredAlpha))

        -- Companion Count Toggle
        local companionToggle = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        companionToggle:SetPoint("TOPLEFT", filteredSlider, "BOTTOMLEFT", 0, -40)
        companionToggle.Text:SetText("Consider companion items as collected if 1/3 known - uncheck to require all 3/3 collected")
        companionToggle:SetChecked(VendorFilterDB.countCompanionsAtLeastOne)
        companionToggle:SetScript("OnClick", function(self)
            VendorFilterDB.countCompanionsAtLeastOne = self:GetChecked()
        end)

        -- Reset Filter on Vendor Open Toggle
        local resetToggle = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        resetToggle:SetPoint("TOPLEFT", companionToggle, "BOTTOMLEFT", 0, -20)
        resetToggle.Text:SetText("Reset filter to 'Show All' when visiting a vendor")
        resetToggle:SetChecked(VendorFilterDB.resetFilterOnVendorOpen)

        resetToggle:SetScript("OnClick", function(self)
            VendorFilterDB.resetFilterOnVendorOpen = self:GetChecked()
        end)

        -- Hide Empty Categories Toggle
        local emptyToggle = CreateFrame("CheckButton", nil, panel, "InterfaceOptionsCheckButtonTemplate")
        emptyToggle:SetPoint("TOPLEFT", resetToggle, "BOTTOMLEFT", 0, -20)
        emptyToggle.Text:SetText("Hide Empty Categories in Vendor Filter Menu")
        emptyToggle:SetChecked(VendorFilterDB.hideEmptyCategories)

        emptyToggle:SetScript("OnClick", function(self)
            VendorFilterDB.hideEmptyCategories = self:GetChecked()
        end)


        -- Discord Invite Button


        -- Label for Discord

        local discordFrame = CreateFrame("Frame", "VendorFilterDiscordFrame", UIParent, "BackdropTemplate")
        discordFrame:SetFrameStrata("TOOLTIP")
        discordFrame:SetBackdropColor(0, 0, 0, 0.9)
        discordFrame:SetSize(400, 100)
        discordFrame:SetPoint("CENTER")
        discordFrame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 32,
            insets = { left = 8, right = 8, top = 8, bottom = 8 }
        })
        discordFrame:Hide()

        local discordLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
        discordLabel:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 20, 20)
        discordLabel:SetText("Join our Discord:")

        -- Button to open popup
        local discordButton = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
        discordButton:SetPoint("LEFT", discordLabel, "RIGHT", 10, 0)
        discordButton:SetText("Open")
        discordButton:SetWidth(60)
        discordButton:SetScript("OnClick", function()
            StaticPopup_Show("VENDORFILTER_DISCORD")
        end)


        -- Close button
        local closeButton = CreateFrame("Button", nil, discordFrame, "UIPanelCloseButton")
        closeButton:SetPoint("TOPRIGHT", discordFrame, "TOPRIGHT", -5, -5)

        -- Title
        local title = discordFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        title:SetPoint("TOP", 0, -20)
        title:SetText("Join our Discord")

        -- EditBox with the link
        local editBox = CreateFrame("EditBox", nil, discordFrame, "InputBoxTemplate")
        editBox:SetSize(360, 20)
        editBox:SetPoint("CENTER")
        editBox:SetAutoFocus(false)
        editBox:SetText("https://discord.gg/m22vvVZEqR")
        editBox:SetCursorPosition(0)
        editBox:HighlightText()

        -- Make it selectable on click
        editBox:SetScript("OnMouseUp", function(self)
            self:SetFocus()
            self:HighlightText()
        end)

        -- Show the frame when button is clicked
        discordButton:SetScript("OnClick", function()
            discordFrame:Show()
        end)
    end
end)






SLASH_VENDORFILTER1 = "/vf"

SlashCmdList["VENDORFILTER"] = function(msg)
    local VendorFilterVersion = "2.2.3"
    msg = msg:lower()

    if msg == "version" then
        print("|cffffd100VendorFilter|r version: " .. VendorFilterVersion)
    else
        print("|cffffd100VendorFilter|r usage:")
        print("  /vf version  - Show addon version")
    end
end