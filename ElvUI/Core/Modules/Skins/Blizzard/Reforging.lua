local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule('Skins')

local _G = _G
local hooksecurefunc = hooksecurefunc

local GetItemQualityColor = GetItemQualityColor
local GetReforgeItemInfo = GetReforgeItemInfo

local function UpdateItem()
	local button = _G.ReforgingFrame.ItemButton
	local _, icon, _, quality = GetReforgeItemInfo()

	button.IconTexture:SetTexture(icon)
	button.IconTexture:SetTexCoords()

	if icon and quality then
		local r, g, b = GetItemQualityColor(quality)
		E:SetForcedBorderColor(button, r, g, b)
	else
		local color = E.db.general.bordercolor
		E:ClearForcedBorderColor(button, color.r, color.g, color.b)
	end
end

local function LoadSkin()
	if not E.private.skins.blizzard.enable then return end

	local frame = _G.ReforgingFrame
	S:HandlePortraitFrame(frame)
	frame.FinishedGlow:StripTextures()
	frame.ButtonFrame:StripTextures()
	frame.RestoreMessage:SetTextColor(1, 1, 1)

	S:HandleButton(_G.ReforgingFrameRestoreButton, true)
	S:HandleButton(_G.ReforgingFrameReforgeButton, true)

	local button = frame.ItemButton
	button:StripTextures()
	button:SetTemplate()
	button:StyleButton()
	button.IconTexture:ClearAllPoints()
	button.IconTexture:SetInside()

	hooksecurefunc('ReforgingFrame_Update', UpdateItem)
end

S:AddCallbackForAddon('Blizzard_ReforgingUI', 'Skin_Reforging', LoadSkin)
