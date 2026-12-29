local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

--Lua functions
local _G = _G
local ipairs = ipairs
local next = next
--WoW API / Variables
local hooksecurefunc = hooksecurefunc

local function HandleSettingsButton(button)
	if button and not button.isSkinned then
		S:HandleButton(button, true)
	end
end

local function HandleIconButton(button)
	button.Background:SetAlpha(0)
	button:SetTemplate()
end

local function HandleSettingsRow(frame)
	if frame.Controls then
		for _, control in next, frame.Controls do
			if control.Buttons then
				for _, button in next, control.Buttons do
					HandleSettingsButton(button)
				end
			end
		end
	end

	if frame.isSkinned then return end
	frame.isSkinned = true

	if frame.Checkbox then
		S:HandleCheckBox(frame.Checkbox)
		S:ClearSirusBackdropFill(frame.Checkbox)
	end

	local stepper = frame.SliderWithSteppers
	if stepper then
		local slider = stepper.Slider
		slider:ClearAllPoints()
		slider:Point("LEFT", 19, 0)
		slider:Point("RIGHT", -19, 0)
		S:HandleSliderFrame(slider)

		S:HandleNextPrevButton(stepper.Back, "left", nil, true)
		S:HandleNextPrevButton(stepper.Forward, "right", nil, true)
		stepper.Back:Size(16)
		stepper.Forward:Size(16)
	end

	local control = frame.Control
	if control and control.Dropdown then
		HandleIconButton(control.Dropdown)

		if control.IncrementButton then HandleIconButton(control.IncrementButton) end
		if control.DecrementButton then HandleIconButton(control.DecrementButton) end
	end

	HandleSettingsButton(frame.Button)
end

local function HandleCategoryRow(frame)
	if frame.isSkinned then return end
	frame.isSkinned = true

	if frame.Background and frame.Label then
		frame.Background:SetAlpha(0)
		frame:SetTemplate("Transparent")
	end
end

local function UpdateSettingsList(scrollBox)
	scrollBox:ForEachFrame(HandleSettingsRow)
end

local function UpdateCategoryList(scrollBox)
	scrollBox:ForEachFrame(HandleCategoryRow)
end

S:AddCallbackForAddon("Blizzard_Settings_Shared", "Skin_Blizzard_Settings", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.blizzardOptions then return end

	local panel = _G.SettingsPanel
	panel:StripTextures()
	panel.Bg:StripTextures()
	panel:CreateBackdrop("Transparent")

	S:HandleCloseButton(panel.ClosePanelButton)
	S:HandleEditBox(panel.SearchBox)

	for _, tab in next, { panel.GameTab, panel.AddOnsTab } do
		S:HandleTab(tab)
		tab.Left:SetAlpha(0)
		tab.Right:SetAlpha(0)
		tab.Middle:SetAlpha(0)
	end

	HandleSettingsButton(panel.CloseButton)
	HandleSettingsButton(panel.ApplyButton)

	local categoryList = panel.CategoryList
	categoryList:CreateBackdrop("Transparent")
	categoryList.backdrop:Point("BOTTOMRIGHT", 10, -1)
	S:HandleSirusScrollBar(categoryList.ScrollBar)
	hooksecurefunc(categoryList.ScrollBox, "Update", UpdateCategoryList)
	UpdateCategoryList(categoryList.ScrollBox)

	local settingsList = panel.Container.SettingsList
	panel.Container:CreateBackdrop("Transparent")
	HandleSettingsButton(settingsList.Header.DefaultsButton)
	S:HandleSirusScrollBar(settingsList.ScrollBar)
	hooksecurefunc(settingsList.ScrollBox, "Update", UpdateSettingsList)
	UpdateSettingsList(settingsList.ScrollBox)
end)

S:AddCallback("Skin_BlizzardOptions", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.blizzardOptions then return end

	-- Chat Config
	ChatConfigFrame:StripTextures()
	ChatConfigFrame.Header:StripTextures()
	ChatConfigFrame:SetTemplate("Transparent")
	ChatConfigCategoryFrame:SetTemplate("Transparent")
	ChatConfigBackgroundFrame:SetTemplate("Transparent")

	ChatConfigChatSettingsClassColorLegend:SetTemplate("Transparent")
	ChatConfigChannelSettingsClassColorLegend:SetTemplate("Transparent")

	ChatConfigCombatSettingsFilters:SetTemplate("Transparent")

	S:HandleSirusScrollBar(ChatConfigCombatSettingsFilters.ScrollBar)

	S:HandleButton(ChatConfigCombatSettingsFiltersDeleteButton)
	S:HandleButton(ChatConfigCombatSettingsFiltersAddFilterButton)
	S:HandleButton(ChatConfigCombatSettingsFiltersCopyFilterButton)

	ChatConfigCombatSettingsFiltersDeleteButton:Point("TOPRIGHT", ChatConfigCombatSettingsFilters, "BOTTOMRIGHT", 0, -1)
	ChatConfigCombatSettingsFiltersAddFilterButton:Point("RIGHT", ChatConfigCombatSettingsFiltersDeleteButton, "LEFT", -1, 0)
	ChatConfigCombatSettingsFiltersCopyFilterButton:Point("RIGHT", ChatConfigCombatSettingsFiltersAddFilterButton, "LEFT", -1, 0)

	S:HandleNextPrevButton(ChatConfigMoveFilterUpButton)
	ChatConfigMoveFilterUpButton:Size(26)
	ChatConfigMoveFilterUpButton:Point("TOPLEFT", ChatConfigCombatSettingsFilters, "BOTTOMLEFT", 3, -1)
	ChatConfigMoveFilterUpButton:SetHitRectInsets(0, 0, 0, 0)

	S:HandleNextPrevButton(ChatConfigMoveFilterDownButton)
	ChatConfigMoveFilterDownButton:Size(26)
	ChatConfigMoveFilterDownButton:Point("LEFT", ChatConfigMoveFilterUpButton, "RIGHT", 1, 0)
	ChatConfigMoveFilterDownButton:SetHitRectInsets(0, 0, 0, 0)

	CombatConfigColorsHighlighting:StripTextures()
	CombatConfigColorsColorizeUnitName:StripTextures()
	CombatConfigColorsColorizeSpellNames:StripTextures()

	CombatConfigColorsColorizeDamageNumber:StripTextures()
	CombatConfigColorsColorizeDamageSchool:StripTextures()
	CombatConfigColorsColorizeEntireLine:StripTextures()

	S:HandleEditBox(CombatConfigSettingsNameEditBox)

	S:HandleButton(CombatConfigSettingsSaveButton)

	local combatCheckboxes = {
		"CombatConfigColorsHighlightingLine",
		"CombatConfigColorsHighlightingAbility",
		"CombatConfigColorsHighlightingDamage",
		"CombatConfigColorsHighlightingSchool",
		"CombatConfigColorsColorizeUnitNameCheck",
		"CombatConfigColorsColorizeSpellNamesCheck",
		"CombatConfigColorsColorizeSpellNamesSchoolColoring",
		"CombatConfigColorsColorizeDamageNumberCheck",
		"CombatConfigColorsColorizeDamageNumberSchoolColoring",
		"CombatConfigColorsColorizeDamageSchoolCheck",
		"CombatConfigColorsColorizeEntireLineCheck",
		"CombatConfigFormattingShowTimeStamp",
		"CombatConfigFormattingShowBraces",
		"CombatConfigFormattingUnitNames",
		"CombatConfigFormattingSpellNames",
		"CombatConfigFormattingItemNames",
		"CombatConfigFormattingFullText",
		"CombatConfigSettingsShowQuickButton",
		"CombatConfigSettingsSolo",
		"CombatConfigSettingsParty",
		"CombatConfigSettingsRaid"
	}
	for i = 1, #combatCheckboxes do
		S:HandleCheckBox(_G[combatCheckboxes[i]])
	end

	for i = 1, 5 do
		local tab = _G["CombatConfigTab"..i]

		tab:StripTextures()
		tab:CreateBackdrop("Default", true)
		tab.backdrop:Point("TOPLEFT", 1, -10)
		tab.backdrop:Point("BOTTOMRIGHT", -1, 2)

		tab:HookScript("OnEnter", S.SetModifiedBackdrop)
		tab:HookScript("OnLeave", S.SetOriginalBackdrop)
	end

	S:HandleButton(ChatConfigFrameDefaultButton)
	S:HandleButton(ChatConfigFrame.RedockButton)
	S:HandleButton(CombatLogDefaultButton)
	S:HandleButton(ChatConfigFrameCancelButton)
	S:HandleButton(ChatConfigFrameOkayButton)

	ChatConfigFrameDefaultButton:Width(125)
	ChatConfigFrameDefaultButton:Point("BOTTOMLEFT", 12, 8)
	ChatConfigFrame.RedockButton:Point("BOTTOMLEFT", ChatConfigFrameDefaultButton, "BOTTOMRIGHT", 1, 0)

	ChatConfigFrameCancelButton:Point("BOTTOMRIGHT", -1, 8)

	S:HandleColorSwatch(CombatConfigColorsColorizeSpellNamesColorSwatch)
	S:HandleColorSwatch(CombatConfigColorsColorizeDamageNumberColorSwatch)

	hooksecurefunc("ChatConfig_CreateCheckboxes", function(frame, checkBoxTable, checkBoxTemplate)
		frame:SetTemplate("Transparent")

		local checkBoxNameString = frame:GetName().."CheckBox"
		local checkBoxName, checkbox

		for index in ipairs(checkBoxTable) do
			checkBoxName = checkBoxNameString..index
			checkbox = _G[checkBoxName]

			if not checkbox.backdrop then
				checkbox:StripTextures()
				checkbox:CreateBackdrop()
				checkbox.backdrop:Point("TOPLEFT", 3, -1)
				checkbox.backdrop:Point("BOTTOMRIGHT", -3, 1)
				checkbox.backdrop:OffsetFrameLevel(1, checkbox:GetParent())

				S:HandleCheckBox(_G[checkBoxName.."Check"])

				if checkBoxTemplate == "ChatConfigCheckBoxWithSwatchTemplate" or checkBoxTemplate == "ChatConfigCheckBoxWithSwatchAndClassColorTemplate" then
					if checkBoxTemplate == "ChatConfigCheckBoxWithSwatchAndClassColorTemplate" then
						S:HandleCheckBox(_G[checkBoxName.."ColorClasses"])
					end

					S:HandleColorSwatch(_G[checkBoxName.."ColorSwatch"])
				end
			end
		end
	end)

	hooksecurefunc("ChatConfig_CreateTieredCheckboxes", function(frame, checkBoxTable)
		local checkBoxNameString = frame:GetName().."CheckBox"
		local checkBoxName

		for index, value in ipairs(checkBoxTable) do
			checkBoxName = checkBoxNameString..index

			if _G[checkBoxName] then
				S:HandleCheckBox(_G[checkBoxName])

				if value.subTypes then
					local subCheckBox

					for i in ipairs(value.subTypes) do
						subCheckBox = _G[checkBoxName.."_"..i]

						if subCheckBox then
							S:HandleCheckBox(subCheckBox)
						end
					end
				end
			end
		end
	end)

	hooksecurefunc("ChatConfig_CreateColorSwatches", function(frame, swatchTable)
		frame:SetTemplate("Transparent")

		local nameString = frame:GetName().."Swatch"
		local swatch

		for index in ipairs(swatchTable) do
			swatch = _G[nameString..index]

			if not swatch.backdrop then
				swatch:StripTextures()
				swatch:CreateBackdrop()
				swatch.backdrop:Point("TOPLEFT", 3, -1)
				swatch.backdrop:Point("BOTTOMRIGHT", -3, 1)
				swatch.backdrop:OffsetFrameLevel(1, swatch:GetParent())

				S:HandleColorSwatch(_G[nameString..index.."ColorSwatch"])
			end
		end
	end)
end)