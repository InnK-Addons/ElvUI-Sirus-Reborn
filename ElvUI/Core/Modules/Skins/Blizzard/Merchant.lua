local E, L, V, P, G = unpack(ElvUI)
local S = E:GetModule("Skins")

local _G = _G
local unpack = unpack
local select = select
local hooksecurefunc = hooksecurefunc
local GetBuybackItemLink = GetBuybackItemLink
local GetItemInfo = GetItemInfo
local GetNumBuybackItems = GetNumBuybackItems

local function SkinMerchantItem(i)
	local item = _G["MerchantItem"..i]
	local button = _G["MerchantItem"..i.."ItemButton"]
	local icon = _G["MerchantItem"..i.."ItemButtonIconTexture"]
	local money = _G["MerchantItem"..i.."MoneyFrame"]
	local nameFrame = _G["MerchantItem"..i.."NameFrame"]
	local name = _G["MerchantItem"..i.."Name"]
	local slot = _G["MerchantItem"..i.."SlotTexture"]

	local texture = icon:GetTexture()

	item:StripTextures(true)
	item:CreateBackdrop("Default")
	item.backdrop:Point("BOTTOMRIGHT", 0, -4)

	button:StripTextures()
	button:StyleButton()
	button:SetTemplate("Default", true)
	button:Size(40)
	button:Point("TOPLEFT", item, "TOPLEFT", 4, -4)

	icon:SetTexCoords()
	icon:SetInside()
	icon:SetTexture(texture)

	nameFrame:Point("LEFT", slot, "RIGHT", -6, -17)
	name:Point("LEFT", slot, "RIGHT", -4, 5)

	money:ClearAllPoints()
	money:Point("BOTTOMLEFT", button, "BOTTOMRIGHT", 3, 0)

	for j = 1, MAX_ITEM_COST do
		local currencyItem = _G["MerchantItem"..i.."AltCurrencyFrameItem"..j]
		local currencyIcon = _G["MerchantItem"..i.."AltCurrencyFrameItem"..j.."Texture"]

		currencyIcon.backdrop = CreateFrame("Frame", nil, currencyItem)
		currencyIcon.backdrop:SetTemplate("Default")
		currencyIcon.backdrop:SetFrameLevel(currencyItem:GetFrameLevel())
		currencyIcon.backdrop:SetOutside(currencyIcon)

		currencyIcon:SetTexCoords()
		currencyIcon:SetParent(currencyIcon.backdrop)
	end
end

local function UpdateItemQuality(button, name, link)
	local quality = link and select(3, GetItemInfo(link))

	if quality and quality > 1 then
		local r, g, b = E:GetItemQualityColor(quality)
		button:SetBackdropBorderColor(r, g, b)
		name:SetTextColor(r, g, b)
	else
		button:SetBackdropBorderColor(unpack(E.media.bordercolor))
		name:SetTextColor(1, 1, 1)
	end
end

local function LoadSkin()
	if not E.private.skins.blizzard.enable or not E.private.skins.blizzard.merchant then return end

	local MerchantFrame = _G.MerchantFrame

	S:HandleSirusFrame(MerchantFrame)

	local searchBox = _G.MerchantFrameSearchEditBox
	if searchBox then
		S:HandleEditBox(searchBox, nil, true)
	end

	local lootFilter = _G.MerchantFrameLootFilter
	if lootFilter then
		S:HandleDropDownBox(lootFilter, 120)
	end

	MerchantFrameInset:StripTextures()
	MerchantFrame.ArtworkFrame:StripTextures()
	MerchantMoneyBg:StripTextures()
	MerchantMoneyInset:StripTextures()
	MerchantExtraCurrencyBg:StripTextures()
	MerchantExtraCurrencyInset:StripTextures()

	MerchantFrame:EnableMouseWheel(true)

	for i = 1, math.max(MERCHANT_ITEMS_PER_PAGE, BUYBACK_ITEMS_PER_PAGE) do
		SkinMerchantItem(i)
	end

	S:HandleNextPrevButton(MerchantNextPageButton, nil, nil, true)
	S:HandleNextPrevButton(MerchantPrevPageButton, nil, nil, true)

	-- Reborn supplies individual atlases for these icons.
	for _, button in ipairs({ MerchantRepairItemButton, MerchantRepairAllButton, MerchantGuildBankRepairButton, MerchantSellAllJunkButton }) do
		button:StyleButton()
		button:SetTemplate()
		if button.Icon then button.Icon:SetInside() end
	end

	MerchantBuyBackItem:StripTextures(true)
	MerchantBuyBackItem:CreateBackdrop("Transparent")
	MerchantBuyBackItem.backdrop:Point("TOPLEFT", -6, 6)
	MerchantBuyBackItem.backdrop:Point("BOTTOMRIGHT", 6, -6)
	MerchantBuyBackItem:ClearAllPoints()
	MerchantBuyBackItem:Point("TOPLEFT", MerchantItem10, "BOTTOMLEFT", 0, -48)

	MerchantBuyBackItemItemButton:StripTextures()
	MerchantBuyBackItemItemButton:SetTemplate("Default", true)
	MerchantBuyBackItemItemButton:StyleButton()

	MerchantBuyBackItemItemButtonIconTexture:SetTexCoords()
	MerchantBuyBackItemItemButtonIconTexture:SetInside()

	S:HandleSirusTabs("MerchantFrameTab", 2)

	hooksecurefunc("MerchantFrame_Update", function()
		local buyback = MerchantFrame.selectedTab == 2

		for i = 1, math.max(MERCHANT_ITEMS_PER_PAGE, BUYBACK_ITEMS_PER_PAGE) do
			local button = _G["MerchantItem"..i.."ItemButton"]
			if button:IsVisible() then
				local link = button.link
				if buyback then
					link = GetBuybackItemLink(button:GetID())
				end
				UpdateItemQuality(button, _G["MerchantItem"..i.."Name"], link)
			end
		end

		local last = GetNumBuybackItems()
		UpdateItemQuality(MerchantBuyBackItemItemButton, MerchantBuyBackItemName, last > 0 and GetBuybackItemLink(last))
	end)
end

S:AddCallback("Skin_Merchant", LoadSkin)
