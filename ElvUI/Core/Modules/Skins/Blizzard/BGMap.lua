local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

local _G = _G
local next = next
local hooksecurefunc = hooksecurefunc

S:AddCallbackForAddon("Blizzard_BattlefieldMap", "Skin_Blizzard_BattlefieldMap", function()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.bgmap then return end

	local map, tab = _G.BattlefieldMapFrame, _G.BattlefieldMapTab
	local canvas, border = map.ScrollContainer, map.BorderFrame

	tab:SetParent(E.HiddenFrame)
	border:StripTextures()

	map:SetClampedToScreen(true)
	map:SetFrameStrata("LOW")
	map:CreateBackdrop("Default")
	S:SetBackdropHitRect(map, nil, true)
	S:HandleCloseButton(border.CloseButton, map.backdrop)

	map.ShowOpacity = tab.ShowOpacity

	canvas:HookScript("OnMouseDown", function(_, btn)
		if btn == "LeftButton" and not _G.BattlefieldMapOptions.locked then
			tab:StartMoving()
		end
	end)

	canvas:HookScript("OnMouseUp", function(_, btn)
		if btn == "LeftButton" then
			tab:StopMovingOrSizing()
		elseif btn == "RightButton" then
			tab.OnClick(map, btn)
		end
	end)

	hooksecurefunc(map, "RefreshAlpha", function()
		map.backdrop:SetAlpha(1 - _G.BattlefieldMapOptions.opacity)
	end)

	local function OnEnter()
		map:SetGlobalAlpha(1)
		border:SetAlpha(1)
		map.backdrop:SetAlpha(1)
	end

	local function OnLeave()
		map:RefreshAlpha()
	end

	for _, frame in next, { canvas, border.CloseButton } do
		frame:HookScript("OnEnter", OnEnter)
		frame:HookScript("OnLeave", OnLeave)
	end

	if _G.BattlefieldMapOptions then map:RefreshAlpha() end
end)
