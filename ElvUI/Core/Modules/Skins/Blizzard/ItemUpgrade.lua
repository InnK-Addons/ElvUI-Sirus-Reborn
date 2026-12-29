local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')

local _G = _G
local ipairs = ipairs

local function HandleItemButton(button)
	button:SetTemplate('Transparent')
	S:HandleButtonHighlight(button.HighlightTexture)
	button.HighlightTexture:SetInside(button)

	local iconFrame = button.IconFrame
	iconFrame:SetFrameLevel(button:GetFrameLevel() + 2)
	iconFrame:CreateBackdrop()
	iconFrame.Icon:SetTexCoords()
	S:HandleIconBorder(iconFrame.IconBorder, iconFrame.backdrop)

	local specIcon = iconFrame.SpecIcon
	specIcon:CreateBackdrop()
	specIcon.Texture:SetTexCoords()
	specIcon.IconBorder:SetAlpha(0)
end

local function HandlePagingFrame(frame)
	S:HandleNextPrevButton(frame.BackButton, 'up')
	S:HandleNextPrevButton(frame.NextPageButton, 'right')
	S:HandleNextPrevButton(frame.PrevPageButton, 'left')
end

local function LoadSkin()
	if not E.private.skins.blizzard.enable then return end

	local frame = _G.ItemUpgradeFrame
	S:HandlePortraitFrame(frame)
	S:HandleSirusTutorialButton(frame.TutorialButton)

	local slot = frame.UpgradeItemButton
	slot.ButtonFrame:SetAlpha(0)
	slot:SetFrameLevel(frame:GetFrameLevel() + 2)
	slot:CreateBackdrop()
	slot.icon:SetTexCoords()
	S:HandleIconBorder(slot.IconBorder, slot.backdrop)

	S:HandleButton(frame.UpgradeButton)
	frame.UpgradeCostFrame.BGTex:SetAlpha(0)

	for _, tooltip in ipairs({ frame.LeftItemPreviewFrame, frame.RightItemPreviewFrame, frame.ItemHoverPreviewFrame }) do
		tooltip:SetTemplate('Transparent')
	end

	HandlePagingFrame(frame.LeftPagingFrame)
	HandlePagingFrame(frame.RightPagingFrame)

	for _, list in ipairs({ frame.LeftItemsListPreviewFrame, frame.RightItemsListPreviewFrame }) do
		for _, button in ipairs(list.Buttons) do
			HandleItemButton(button)
		end
	end
end

S:AddCallbackForAddon('Blizzard_ItemUpgradeUI', 'Skin_ItemUpgrade', LoadSkin)
