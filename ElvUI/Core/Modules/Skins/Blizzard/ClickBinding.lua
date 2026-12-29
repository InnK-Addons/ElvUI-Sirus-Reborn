local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')

local _G = _G
local ipairs = ipairs
local hooksecurefunc = hooksecurefunc

local function HandleLine(line)
	if not line.DeleteButton then return end

	if not line.Icon:GetAtlas() then
		line.Icon:SetTexCoords()
	end

	if line.isSkinned then return end
	line.isSkinned = true

	line.Background:SetAlpha(0)
	line.FrameHighlight:SetAlpha(0)
	line:CreateBackdrop('Transparent')
	line.backdrop:Point('TOPLEFT', 1, -1)
	line.backdrop:Point('BOTTOMRIGHT', -1, 1)
	S:HandleButtonHighlight(line)

	line.IconHolder = CreateFrame('Frame', nil, line)
	line.IconHolder:SetOutside(line.Icon)
	line.IconHolder:SetTemplate()
	line.IconHolder:SetBackdropColor(0, 0, 0, 0)

	S:HandleButton(line.DeleteButton)
end

local function UpdateLines(scrollBox)
	scrollBox:ForEachFrame(HandleLine)
end

local function LoadSkin()
	if not E.private.skins.blizzard.enable then return end

	local frame = _G.ClickBindingFrame
	S:HandlePortraitFrame(frame)
	S:HandleSirusTutorialButton(frame.TutorialButton)

	frame.ScrollBoxBackground:Hide()
	frame.ScrollBox:CreateBackdrop('Transparent')
	S:HandleSirusScrollBar(frame.ScrollBar)

	for _, button in ipairs({ frame.SaveButton, frame.AddBindingButton, frame.ResetButton }) do
		S:HandleButton(button)
	end

	S:HandleCheckBox(frame.EnableMouseoverCastCheckbox)
	S:HandleDropDownBox(frame.MouseoverCastKeyDropdown)

	S:HandlePortraitFrame(frame.TutorialFrame)
	frame.TutorialFrame.Tutorial:SetAtlas('clickcast-background-tutorial', true)

	hooksecurefunc(frame.ScrollBox, 'Update', UpdateLines)
	UpdateLines(frame.ScrollBox)
end

S:AddCallbackForAddon('Blizzard_ClickBindingUI', 'Skin_ClickBinding', LoadSkin)
