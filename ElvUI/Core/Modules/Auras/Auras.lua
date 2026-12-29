local E, L, V, P, G = unpack(ElvUI)
local A = E:GetModule('Auras')
local UF = E:GetModule('UnitFrames')
local LSM = E.Libs.LSM
local ElvUF = E.oUF

local _G = _G
local unpack = unpack
local ipairs = ipairs
local ceil = math.ceil
local floor = math.floor
local huge = math.huge
local tinsert = tinsert
local sort = table.sort
local split = string.split

local UnitAura = UnitAura
local UnitIsUnit = UnitIsUnit
local GetCVar = GetCVar
local hooksecurefunc = hooksecurefunc
local strlower = strlower
local InCombatLockdown = InCombatLockdown
local GetInventoryItemQuality = GetInventoryItemQuality
local GetWeaponEnchantInfo = GetWeaponEnchantInfo
local GetInventoryItemTexture = GetInventoryItemTexture
local GameTooltip_Hide = GameTooltip_Hide
local GameTooltip = GameTooltip
local CreateFrame = CreateFrame
local GetTime = GetTime
local C_Timer = C_Timer

local TICK_INTERVAL = 0.1

local Masque = E.Masque or E.Libs.LBF
local MasqueGroupBuffs = Masque and Masque:Group('ElvUI', 'Buffs')
local MasqueGroupDebuffs = Masque and Masque:Group('ElvUI', 'Debuffs')

local DebuffColors = E.DebuffColors

local DIRECTION_TO_POINT = {
	DOWN_RIGHT = 'TOPLEFT',
	DOWN_LEFT = 'TOPRIGHT',
	UP_RIGHT = 'BOTTOMLEFT',
	UP_LEFT = 'BOTTOMRIGHT',
	RIGHT_DOWN = 'TOPLEFT',
	RIGHT_UP = 'BOTTOMLEFT',
	LEFT_DOWN = 'TOPRIGHT',
	LEFT_UP = 'BOTTOMRIGHT',
}

local DIRECTION_TO_HORIZONTAL_SPACING_MULTIPLIER = {
	DOWN_RIGHT = 1,
	DOWN_LEFT = -1,
	UP_RIGHT = 1,
	UP_LEFT = -1,
	RIGHT_DOWN = 1,
	RIGHT_UP = 1,
	LEFT_DOWN = -1,
	LEFT_UP = -1,
}

local DIRECTION_TO_VERTICAL_SPACING_MULTIPLIER = {
	DOWN_RIGHT = -1,
	DOWN_LEFT = -1,
	UP_RIGHT = 1,
	UP_LEFT = 1,
	RIGHT_DOWN = -1,
	RIGHT_UP = 1,
	LEFT_DOWN = -1,
	LEFT_UP = 1,
}

local IS_HORIZONTAL_GROWTH = {
	RIGHT_DOWN = true,
	RIGHT_UP = true,
	LEFT_DOWN = true,
	LEFT_UP = true,
}

local MasqueButtonData = {
	Icon = nil,
	Highlight = nil,
	FloatingBG = nil,
	Cooldown = nil,
	Flash = nil,
	Pushed = nil,
	Normal = nil,
	Disabled = nil,
	Checked = nil,
	Border = nil,
	AutoCastable = nil,
	HotKey = nil,
	Count = false,
	Name = nil,
	Duration = false,
	AutoCast = nil,
}

local enchantableSlots = { [1] = 16, [2] = 17 }

local sortList, sortPool = {}, {}
local sortKey, sortReverse, sortSeparate = 'index', false, 0

local function AuraSort(a, b)
	if sortSeparate ~= 0 and a.isPlayer ~= b.isPlayer then
		return a.isPlayer == (sortSeparate > 0)
	end

	local av, bv = a[sortKey], b[sortKey]
	if av ~= bv then
		if sortReverse then
			return av > bv
		end

		return av < bv
	end

	return a.index < b.index
end

local CONSOLIDATED_PER_ROW = 4
local MAX_BUFFS = 40

function A:MasqueData(texture, highlight)
	local data = E:CopyTable({}, MasqueButtonData)
	data.Icon = texture
	data.Highlight = highlight
	return data
end

function A:UpdateButton(button)
	local db = A.db[button.auraType]
	if button.statusBar and button.statusBar:IsShown() then
		local r, g, b
		if db.barColorGradient then
			r, g, b = ElvUF:ColorGradient(button.timeLeft, button.duration or 0, .8, 0, 0, .8, .8, 0, 0, .8, 0)
		else
			r, g, b = db.barColor.r, db.barColor.g, db.barColor.b
		end

		button.statusBar:SetStatusBarColor(r, g, b)
		button.statusBar:SetValue(button.timeLeft)
	end

	local threshold = db.fadeThreshold
	if threshold == -1 then
		return
	elseif button.timeLeft and button.timeLeft > threshold then
		E:StopFlash(button)
	else
		E:Flash(button, 1, true)
	end
end

function A:CreateIcon(button)
	local header = button:GetParent()

	button.header = header
	button.filter = header.filter
	button.auraType = (header.filter == 'HELPFUL' and 'buffs') or 'debuffs'

	button.name = button:GetName()

	button.texture = button:CreateTexture(nil, 'ARTWORK')
	button.texture:SetInside()

	button.count = button:CreateFontString(nil, 'OVERLAY')
	button.count:FontTemplate()

	button.text = button:CreateFontString(nil, 'OVERLAY')
	button.text:FontTemplate()

	button.highlight = button:CreateTexture(nil, 'HIGHLIGHT')
	button.highlight:SetTexture(1, 1, 1, .45)
	button.highlight:SetInside()

	button.statusBar = CreateFrame('StatusBar', nil, button)
	button.statusBar:OffsetFrameLevel(nil, button)
	button.statusBar:SetFrameStrata(button:GetFrameStrata())
	button.statusBar:SetMinMaxValues(0, 1)
	button.statusBar:SetValue(0)
	button.statusBar:CreateBackdrop()

	button:RegisterForClicks('RightButtonUp')

	button:HookScript('OnEnter', A.Button_OnEnter)
	button:HookScript('OnLeave', A.Button_OnLeave)

	-- support cooldown override
	if not button.isRegisteredCooldown then
		button.CooldownOverride = 'auras'
		button.isRegisteredCooldown = true
		button.forceEnabled = true
		button.showSeconds = true

		if not E.RegisteredCooldowns.auras then E.RegisteredCooldowns.auras = {} end
		tinsert(E.RegisteredCooldowns.auras, button)
	end

	A:Update_CooldownOptions(button)
	A:UpdateIcon(button)
end

function A:UpdateTexture(button) -- self here can be the header from UpdateMasque calling this function
	local db = A.db[button.auraType]
	local width, height = db.size, (db.keepSizeRatio and db.size) or db.height

	if db.keepSizeRatio then
		button.texture:SetTexCoords()
	else
		local left, right, top, bottom = E:CropRatio(width, height)
		button.texture:SetTexCoord(left, right, top, bottom)
	end
end

function A:UpdateIcon(button, update)
	local db = A.db[button.auraType]

	local width, height = db.size, (db.keepSizeRatio and db.size) or db.height
	if update then
		button:SetWidth(width)
		button:SetHeight(height)
	elseif button.header.MasqueGroup then
		local data = A:MasqueData(button.texture, button.highlight)
		button.header.MasqueGroup:AddButton(button, data)
	elseif not button.template then
		button:SetTemplate()
	end

	if button.texture then
		A:UpdateTexture(button)
	end

	if button.count then
		button.count:ClearAllPoints()
		button.count:Point('BOTTOMRIGHT', db.countXOffset, db.countYOffset)
		button.count:FontTemplate(LSM:Fetch('font', db.countFont), db.countFontSize, db.countFontOutline)
	end

	if button.text then
		button.text:ClearAllPoints()
		button.text:Point('TOP', button, 'BOTTOM', db.timeXOffset, db.timeYOffset)
		button.text:FontTemplate(LSM:Fetch('font', db.timeFont), db.timeFontSize, db.timeFontOutline)
	end

	if button.statusBar then
		E:SetSmoothing(button.statusBar, db.smoothbars)

		local pos, iconSize = db.barPosition, db.size - (E.Border * 2)
		local onTop, onBottom, onLeft = pos == 'TOP', pos == 'BOTTOM', pos == 'LEFT'
		local barSpacing = db.barSpacing + (E.PixelMode and 1 or 3)
		local barSize = db.barSize + (E.PixelMode and 0 or 2)
		local isHorizontal = onTop or onBottom

		button.statusBar:ClearAllPoints()
		button.statusBar:Size(isHorizontal and iconSize or barSize, isHorizontal and barSize or iconSize)
		button.statusBar:Point(E.InversePoints[pos], button, pos, isHorizontal and 0 or (onLeft and -barSpacing or barSpacing), not isHorizontal and 0 or (onTop and barSpacing or -barSpacing))
		button.statusBar:SetStatusBarTexture(LSM:Fetch('statusbar', db.barTexture))
		button.statusBar:SetOrientation(isHorizontal and 'HORIZONTAL' or 'VERTICAL')
		button.statusBar:SetRotatesTexture(not isHorizontal)
	end
end

function A:SetAuraTime(button, expiration, duration, modRate)
	local oldEnd = button.endTime
	button.expiration = expiration
	button.endTime = expiration
	button.duration = duration
	button.modRate = modRate or 1

	if oldEnd ~= button.endTime then
		if button.statusBar:IsShown() then
			button.statusBar:SetMinMaxValues(0, duration)
		end
		button.nextUpdate = 0
	end

	A:UpdateTime(button, expiration, modRate)
end

function A:ClearAuraTime(button, expired)
	button.expiration = nil
	button.endTime = nil
	button.duration = nil
	button.modRate = nil
	button.timeLeft = nil

	button.text:SetText('')

	E:StopFlash(button)

	if not expired and button.statusBar:IsShown() then
		button.statusBar:SetMinMaxValues(0, 1)
		button.statusBar:SetValue(1)

		local db = A.db[button.auraType]
		if db.barColorGradient then -- value 1 is just green
			button.statusBar:SetStatusBarColor(0, .8, 0)
		else
			button.statusBar:SetStatusBarColor(db.barColor.r, db.barColor.g, db.barColor.b)
		end
	end
end

function A:UpdateAura(button, index)
	local name, _, icon, count, dispelType, duration, expiration, caster = UnitAura('player', index, button.filter)
	if not name then return end

	local db = A.db[button.auraType]

	button.text:SetShown(db.showDuration)
	button.statusBar:SetShown((db.barShow and duration > 0) or (db.barShow and db.barNoDuration and duration == 0))
	button.count:SetText(count and count > 1 and count or '')
	button.texture:SetTexture(icon)
	button.auraIndex = index

	-- [SIRUS] Pooled icons also change enchant/aura mode and color settings.
	local debuffColor = button.filter == 'HARMFUL' and A.db.colorDebuffs and DebuffColors[dispelType or 'none']
	local color = debuffColor or E.db.general.bordercolor
	if debuffColor then
		E:SetForcedBorderColor(button, color.r, color.g, color.b)
		E:SetForcedBorderColor(button.statusBar.backdrop, color.r, color.g, color.b)
	else
		E:ClearForcedBorderColor(button, color.r, color.g, color.b)
		E:ClearForcedBorderColor(button.statusBar.backdrop, color.r, color.g, color.b)
	end

	if duration > 0 and expiration then
		A:SetAuraTime(button, expiration, duration)
	else
		A:ClearAuraTime(button)
	end
end

function A:UpdateTempEnchant(button, index, expiration)
	local db = A.db[button.auraType]

	button.count:SetText('')
	button.text:SetShown(db.showDuration)
	button.statusBar:SetShown((db.barShow and expiration) or (db.barShow and db.barNoDuration and not expiration))

	if expiration then
		button.texture:SetTexture(GetInventoryItemTexture('player', index))

		local quality = A.db.colorEnchants and GetInventoryItemQuality('player', index)
		local r, g, b = E:GetItemQualityColor(quality and quality > 1 and quality)

		E:SetForcedBorderColor(button, r, g, b)
		E:SetForcedBorderColor(button.statusBar.backdrop, r, g, b)

		local remaining = (expiration * 0.001) or 0
		A:SetAuraTime(button, remaining + GetTime(), (remaining <= 3600 and remaining > 1800) and 3600 or (remaining <= 1800 and remaining > 600) and 1800 or 600)
	else
		A:ClearAuraTime(button)
	end
end

function A:Update_CooldownOptions(button)
	E:Cooldown_Options(button, A.db.cooldown, button)
end

function A:SetTooltip(button)
	if button.auraIndex then
		GameTooltip:SetUnitAura('player', button.auraIndex, button.filter)
	elseif button.enchantIndex then
		GameTooltip:SetInventoryItem('player', enchantableSlots[button.enchantIndex])
	end
end

function A:Button_OnLeave()
	GameTooltip_Hide()
end

function A:Button_OnEnter()
	if self == self.header.consolidateProxy then return end

	local db = A.db[self.auraType]
	GameTooltip:SetOwner(self, db.tooltipAnchorType or 'ANCHOR_BOTTOMLEFT', db.tooltipAnchorX or -5, db.tooltipAnchorY or-5)

	A:SetTooltip(self)
end

function A:UpdateTime(button, expiration, modRate)
	button.timeLeft = (expiration - GetTime()) / (modRate or 1)

	if button.timeLeft < 0.1 then
		A:ClearAuraTime(button, true)
	else
		A:UpdateButton(button)
	end
end

function A:Button_Tick(button)
	local xpr = button.endTime
	if xpr then
		E.Cooldown_OnUpdate(button, TICK_INTERVAL)
	end

	if GameTooltip:IsOwned(button) then
		A:SetTooltip(button)
	end

	if xpr then
		A:UpdateTime(button, xpr, button.modRate)
	end
end

local function TickButtons(buttons, count)
	for i = 1, count do
		local button = buttons[i]
		if button:IsShown() then
			A:Button_Tick(button)
		end
	end
end

function A:Header_Tick(header)
	TickButtons(header.buttons, header.lastVisibleButton or 0)

	if header.enchants then
		TickButtons(header.enchants, #header.enchants)

		local popup = header.consolidateHeader
		if popup:IsVisible() then
			TickButtons(header.consolidated, #header.consolidated)

			if not InCombatLockdown() and not popup:IsMouseOver(5, -5, -5, 5) and not header.consolidateProxy:IsMouseOver() then
				popup.hideTime = popup.hideTime or GetTime() + 0.5
				if popup.hideTime <= GetTime() then
					popup:Hide()
				end
			else
				popup.hideTime = nil
			end
		end
	end
end

function A:Header_StopTicker(header)
	if header.ticker then
		header.ticker:Cancel()
		header.ticker = nil
	end
end

function A:Header_StartTicker(header)
	if header.ticker or not header:IsVisible() or not header.lastVisibleButton then return end

	header.ticker = C_Timer.NewTicker(TICK_INTERVAL, function()
		A:Header_Tick(header)
	end)
end

function A:Header_OnShow()
	A:UpdateAllAuras(self)
	A:Header_StartTicker(self)
end

function A:Header_OnHide()
	A:Header_StopTicker(self)
end

function A:Header_OnEvent(event, unit, ...)
	if event == 'PLAYER_ENTERING_WORLD' then
		if self.enchants and not InCombatLockdown() then
			self:SetAttribute('unit', 'player')
		end

		A:UpdateAllAuras(self)
	elseif (event == 'UNIT_AURA' or event == 'UNIT_INVENTORY_CHANGED') and unit == 'player' then
		A:UpdateAllAuras(self)
	end
end

function A:Header_OnAttributeChanged(name)
	name = strlower(name)
	if name == '_mainenchanted' or name == '_secondaryenchanted' then
		A:UpdateAllAuras(self)
	end
end

function A:UpdateMasque(header)
	if header.MasqueGroup then
		header.MasqueGroup:ReSkin()
		for i = 1, #header.buttons do
			A:UpdateTexture(header.buttons[i])
		end
	end
end

function A:UpdateAllAuras(header)
	if not header or not header.buttons then return end
	if not A.db or not A.db[header.auraType] then return end

	if header.enchants then
		A:UpdateBuffs(header)
		return
	end

	local buttonIndex = 1
	local db = A.db[header.auraType]
	local priority = (db and db.priority and db.priority ~= '') and { split(',', db.priority) } or nil

	local method = db.sortMethod
	sortKey = (method == 'TIME' and 'expiration') or (method == 'NAME' and 'name') or 'index'
	sortReverse = db.sortDir == '-'
	sortSeparate = tonumber(db.seperateOwn) or 0

	wipe(sortList)

	local index = 1
	while true do
		local name, _, _, _, debuffType, duration, expirationTime, caster, _, _, spellID = UnitAura('player', index, header.filter)
		if not name then break end

		local isPlayer = caster == 'player' or caster == 'vehicle'

		local allow = true
		if priority then
			local isUnit = caster and UnitIsUnit('player', caster)
			local noDuration = (not duration or duration == 0)
			local canDispell = debuffType and E:IsDispellableByMe(debuffType)
			allow = UF:CheckFilter(name, caster, spellID, true, isPlayer, isUnit, true, noDuration, canDispell, unpack(priority))
		end

		if allow then
			local slot = #sortList + 1
			local entry = sortPool[slot]
			if not entry then
				entry = {}
				sortPool[slot] = entry
			end

			entry.index = index
			entry.name = name
			entry.expiration = (expirationTime and expirationTime > 0) and expirationTime or huge
			entry.isPlayer = isPlayer

			sortList[slot] = entry
		end

		index = index + 1
	end

	if sortSeparate ~= 0 or sortReverse or sortKey ~= 'index' then
		sort(sortList, AuraSort)
	end

	for i = 1, #sortList do
		local button = header.buttons[buttonIndex]
		if not button then break end

		button:Show()
		A:UpdateAura(button, sortList[i].index)
		buttonIndex = buttonIndex + 1
	end

	for i = buttonIndex, #header.buttons do
		header.buttons[i]:Hide()
		header.buttons[i].auraIndex = nil
	end

	A:PositionButtons(header)
end

function A:UpdateBuffs(header)
	local hasMainHand, mainHandExpiration, _, hasOffHand, offHandExpiration = GetWeaponEnchantInfo()
	if hasMainHand then
		A:UpdateTempEnchant(header.enchants[1], enchantableSlots[1], mainHandExpiration)
	end

	if hasOffHand then
		A:UpdateTempEnchant(header.enchants[2], enchantableSlots[2], offHandExpiration)
	end

	local lastVisible = 0
	for i, button in ipairs(header.buttons) do
		if button:IsShown() then
			A:UpdateAura(button, button:GetID())
			lastVisible = i
		end
	end

	header.lastVisibleButton = lastVisible

	A:UpdateConsolidate(header)
	A:Header_StartTicker(header)
end

function A:UpdateConsolidate(header)
	local proxy = header.consolidateProxy
	if not proxy:IsShown() then return end

	local count, index = 0, 1
	while true do
		local name, _, _, _, _, _, _, _, _, shouldConsolidate = UnitAura('player', index, 'HELPFUL')
		if not name then break end

		if shouldConsolidate then
			count = count + 1
		end

		index = index + 1
	end

	proxy.count:SetText(count)

	for _, button in ipairs(header.consolidated) do
		if button:IsShown() then
			A:UpdateAura(button, button:GetID())
			button.statusBar:Hide()
		end
	end
end

function A:UpdateConsolidateProxy(button)
	local db = A.db.buffs
	local iconWidth = db.size
	local iconHeight = (db.keepSizeRatio and iconWidth) or db.height

	local left, right, top, bottom = 0.1, 0.4, 0.2, 0.8
	if not db.keepSizeRatio then
		local ratio = iconWidth / iconHeight
		if ratio > 1 then
			local trim = (bottom - top) * (1 - 1 / ratio) * 0.5
			top, bottom = top + trim, bottom - trim
		elseif ratio < 1 then
			local trim = (right - left) * (1 - ratio) * 0.5
			left, right = left + trim, right - trim
		end
	end

	button.texture:SetTexture([[Interface\Buttons\BuffConsolidation]])
	button.texture:SetTexCoord(left, right, top, bottom)
	button.statusBar:Hide()
end

local function SetHeaderLayout(header, db, direction, width, height, wrapAfter, maxWraps)
	local xOffset = E:Scale(width + db.horizontalSpacing) * DIRECTION_TO_HORIZONTAL_SPACING_MULTIPLIER[direction]
	local yOffset = E:Scale(height + db.verticalSpacing) * DIRECTION_TO_VERTICAL_SPACING_MULTIPLIER[direction]
	local isHorizontal = IS_HORIZONTAL_GROWTH[direction]

	header:SetAttribute('point', DIRECTION_TO_POINT[direction])
	header:SetAttribute('xOffset', isHorizontal and xOffset or 0)
	header:SetAttribute('yOffset', isHorizontal and 0 or yOffset)
	header:SetAttribute('wrapXOffset', isHorizontal and 0 or xOffset)
	header:SetAttribute('wrapYOffset', isHorizontal and yOffset or 0)
	header:SetAttribute('wrapAfter', wrapAfter)
	header:SetAttribute('maxWraps', maxWraps)
end

function A:UpdateBuffHeader(header, width, height, headerWidth, headerHeight)
	local db = A.db.buffs

	header:SetAttribute('_ignore', true)
	header:SetAttribute('minWidth', headerWidth)
	header:SetAttribute('minHeight', headerHeight)
	header:SetAttribute('sortMethod', db.sortMethod)
	header:SetAttribute('sortDirection', db.sortDir)
	header:SetAttribute('separateOwn', tonumber(db.seperateOwn) or 0)
	header:SetAttribute('consolidateTo', GetCVar('consolidateBuffs') == '1' and 1 or nil)
	SetHeaderLayout(header, db, db.growthDirection, width, height, db.wrapAfter or 8, db.maxWraps or 5)

	for _, buttons in ipairs({ header.buttons, header.enchants, header.consolidated }) do
		for _, button in ipairs(buttons) do
			A:Update_CooldownOptions(button)
			A:UpdateIcon(button, true)
		end
	end

	local proxy, popup = header.consolidateProxy, header.consolidateHeader
	A:UpdateIcon(proxy, true)
	A:UpdateConsolidateProxy(proxy)

	local size = db.consolidateSize or 24
	local popupHeight = (db.keepSizeRatio and size) or (size * db.height / db.size)
	for _, button in ipairs(header.consolidated) do
		button:SetSize(size, popupHeight)
	end

	local direction = db.consolidateDirection or 'RIGHT_DOWN'
	SetHeaderLayout(popup, db, direction, size, popupHeight, CONSOLIDATED_PER_ROW, ceil((db.consolidateMax or 32) / CONSOLIDATED_PER_ROW))

	local side = (direction == 'LEFT_DOWN' or direction == 'LEFT_UP') and 'RIGHT' or 'LEFT'
	local isUp = direction == 'UP_RIGHT' or direction == 'UP_LEFT'
	local pad = E.Border + 2
	popup:ClearAllPoints()
	popup:Point((isUp and 'BOTTOM' or 'TOP')..side, proxy, (isUp and 'TOP' or 'BOTTOM')..side, side == 'RIGHT' and -pad or pad, isUp and pad or -pad)
	popup:SetClampRectInsets(-pad, pad, pad, -pad)
	popup:SetSize(size, popupHeight)
	popup:SetAttribute('minWidth', size)
	popup:SetAttribute('minHeight', popupHeight)
	popup.backdrop:SetOutside(popup, pad, pad)

	header:SetAttribute('_ignore', nil)
	header:SetAttribute('unit', 'player')
end

function A:PositionButtons(header)
	if not header or not header.buttons then return end
	if not header.auraType or not A.db or not A.db[header.auraType] then return end

	local db = A.db[header.auraType]
	local width, height = db.size, (db.keepSizeRatio and db.size) or db.height
	local point = DIRECTION_TO_POINT[db.growthDirection]
	local wrapAfter = db.wrapAfter or 8
	local maxWraps = db.maxWraps or 5
	local hSpacing = db.horizontalSpacing
	local vSpacing = db.verticalSpacing
	local isHorizontal = IS_HORIZONTAL_GROWTH[db.growthDirection]
	local hMult = DIRECTION_TO_HORIZONTAL_SPACING_MULTIPLIER[db.growthDirection]
	local vMult = DIRECTION_TO_VERTICAL_SPACING_MULTIPLIER[db.growthDirection]

	local visibleIndex = 0
	local lastVisible
	for i = 1, #header.buttons do
		local button = header.buttons[i]
		if button:IsShown() then
			local wrap = floor(visibleIndex / wrapAfter)
			if wrap >= maxWraps then
				button:Hide()
			else
				button:ClearAllPoints()

				local row, col
				if isHorizontal then
					row, col = wrap, visibleIndex % wrapAfter
				else
					col, row = wrap, visibleIndex % wrapAfter
				end

				local xOffset = col * (width + hSpacing) * hMult
				local yOffset = row * (height + vSpacing) * vMult

				button:Point(point, header, point, xOffset, yOffset)
				visibleIndex = visibleIndex + 1
				lastVisible = i
			end
		end
	end

	-- The allocated pool can be much larger than the current set of auras.
	header.lastVisibleButton = lastVisible
	if lastVisible then
		A:Header_StartTicker(header)
	else
		A:Header_StopTicker(header)
	end
end

function A:UpdateHeader(header)
	if not E.private.auras.enable then return end

	if header.enchants and InCombatLockdown() then
		A:RegisterEvent('PLAYER_REGEN_ENABLED')
		return
	end

	local db = A.db[header.auraType]
	local width, height = db.size, (db.keepSizeRatio and db.size) or db.height

	E:UpdateClassColor(db.barColor)

	-- Calculate actual rows/columns needed based on button count
	local iconsPerRow = db.wrapAfter or 8
	local maxButtons = iconsPerRow * (db.maxWraps or 5)

	local numRows = math.ceil(maxButtons / iconsPerRow)  -- Calculate rows needed

	-- Calculate and set header size based on growth direction
	local headerWidth, headerHeight

	if IS_HORIZONTAL_GROWTH[db.growthDirection] then
		-- Horizontal: iconsPerRow wide, numRows tall
		headerWidth = (width * iconsPerRow) + (db.horizontalSpacing * (iconsPerRow - 1))
		headerHeight = (height * numRows) + (db.verticalSpacing * (numRows - 1))
	else
		-- Vertical: numRows wide, iconsPerRow tall
		headerWidth = (width * numRows) + (db.horizontalSpacing * (numRows - 1))
		headerHeight = (height * iconsPerRow) + (db.verticalSpacing * (iconsPerRow - 1))
	end

	header:SetSize(headerWidth, headerHeight)

	if header.enchants then
		A:UpdateBuffHeader(header, width, height, headerWidth, headerHeight)
	else
		for i = #header.buttons + 1, maxButtons do
			A:CreateAuraButton(header, i)
		end

		for i = 1, #header.buttons do
			local button = header.buttons[i]
			A:Update_CooldownOptions(button)
			A:UpdateIcon(button, true)
		end
	end

	if header.MasqueGroup then
		A:UpdateMasque(header)
	end

	A:UpdateAllAuras(header)
end

function A:PLAYER_REGEN_ENABLED(event)
	A:UnregisterEvent(event)
	A:UpdateHeader(A.BuffFrame)
end

function A:CreateAuraButton(header, index)
	local button = CreateFrame('Button', header.name..'Button'..index, header)
	button:SetID(index)
	button:Hide()
	A:CreateIcon(button)
	header.buttons[index] = button
end

function A:CreateBuffButton(header, name, attribute, template)
	local button = CreateFrame('Button', name, header, template or 'SecureActionButtonTemplate')
	button:Hide()
	button:SetAttribute('*type2', 'cancelaura')
	button:SetAttribute('useOnKeyDown', false)
	A:CreateIcon(button)
	header:SetAttribute(attribute, button)

	return button
end

function A:CreateBuffButtons(header)
	local name = header.name

	header:SetAttribute('filter', header.filter)
	header:SetAttribute('includeWeapons', 1)
	header:SetAttribute('consolidateDuration', -1)
	header:SetAttribute('template', 'SecureActionButtonTemplate')

	for i = 1, MAX_BUFFS do
		header.buttons[i] = A:CreateBuffButton(header, name..'Button'..i, 'child'..i)
	end

	header.enchants = {}
	for i = 1, #enchantableSlots do
		local button = A:CreateBuffButton(header, name..'TempEnchant'..i, 'tempEnchant'..i)
		button.enchantIndex = i
		header.enchants[i] = button
	end

	local proxy = A:CreateBuffButton(header, name..'Consolidate', 'consolidateProxy', 'SecureHandlerEnterLeaveTemplate')
	header.consolidateProxy = proxy

	local popup = CreateFrame('Frame', name..'ConsolidatedHolder', proxy, 'SecureHandlerBaseTemplate')
	popup:Hide()
	popup:SetFrameLevel(proxy:GetFrameLevel() + 5)
	popup:SetClampedToScreen(true)
	popup:EnableMouse(true)
	popup:CreateBackdrop()
	popup:SetAttribute('template', 'SecureActionButtonTemplate')
	popup.filter = header.filter
	popup.auraType = header.auraType
	header.consolidateHeader = popup
	header:SetAttribute('consolidateHeader', popup)

	header.consolidated = {}
	for i = 1, MAX_BUFFS do
		header.consolidated[i] = A:CreateBuffButton(popup, name..'ConsolidatedButton'..i, 'child'..i)
	end

	proxy:SetFrameRef('popup', popup)
	proxy:SetAttribute('_onenter', [[
		local popup = self:GetFrameRef('popup')
		popup:Show()
		popup:RegisterAutoHide(0.3)
		popup:AddToAutoHide(self)
	]])
end

function A:CreateAuraHeader(filter)
	local name, auraType = filter == 'HELPFUL' and 'ElvUIPlayerBuffs' or 'ElvUIPlayerDebuffs', filter == 'HELPFUL' and 'buffs' or 'debuffs'

	local header = CreateFrame('Frame', name, E.UIParent, filter == 'HELPFUL' and 'SecureAuraHeaderTemplate' or nil)
	header:SetClampedToScreen(true)
	header:SetSize(200, 200)

	header.filter = filter
	header.auraType = auraType
	header.name = name

	header.buttons = {}

	if filter == 'HELPFUL' then
		A:CreateBuffButtons(header)
	end

	-- Register events
	header:RegisterEvent('UNIT_AURA')
	header:RegisterEvent('UNIT_INVENTORY_CHANGED')
	header:RegisterEvent('PLAYER_ENTERING_WORLD')

	header:HookScript('OnEvent', A.Header_OnEvent)
	header:HookScript('OnShow', A.Header_OnShow)
	header:HookScript('OnHide', A.Header_OnHide)

	if header.enchants then
		header:HookScript('OnAttributeChanged', A.Header_OnAttributeChanged)
	end

	if filter == 'HELPFUL' then
		if MasqueGroupBuffs and E.private.auras.masque.buffs then
			header.MasqueGroup = MasqueGroupBuffs
		end
	elseif MasqueGroupDebuffs and E.private.auras.masque.debuffs then
		header.MasqueGroup = MasqueGroupDebuffs
	end

	header:Show()

	return header
end

function A:Initialize()
	if E.private.auras.disableBlizzard then
		BuffFrame:Kill()
		TemporaryEnchantFrame:Kill()

		if _G.DebuffFrame then
			_G.DebuffFrame:Kill()
		end

		if ConsolidatedBuffs then
			ConsolidatedBuffs:Kill()
		end
	end

	if not E.private.auras.enable then return end

	A.Initialized = true
	A.db = E.db.auras
	E.myguid = E.myguid or UnitGUID('player') -- Ensure we have the player's GUID

	local xoffset = -(6 + E.Border)

	if E.private.auras.buffsHeader then
		A.BuffFrame = A:CreateAuraHeader('HELPFUL')
		A:UpdateHeader(A.BuffFrame)

		A.BuffFrame:ClearAllPoints()
		A.BuffFrame:Point('TOPRIGHT', _G.ElvUI_MinimapHolder or _G.Minimap, 'TOPLEFT', xoffset, -E.Spacing)

		E:CreateMover(A.BuffFrame, 'BuffsMover', L["Player Buffs"], nil, nil, nil, nil, nil, 'auras,buffs')

		hooksecurefunc('SetCVar', function(cvar)
			if cvar and strlower(cvar) == 'consolidatebuffs' and A.BuffFrame then
				A:UpdateHeader(A.BuffFrame)
			end
		end)
	end

	if E.private.auras.debuffsHeader then
		A.DebuffFrame = A:CreateAuraHeader('HARMFUL')
		A:UpdateHeader(A.DebuffFrame)

		A.DebuffFrame:ClearAllPoints()
		A.DebuffFrame:Point('BOTTOMRIGHT', _G.ElvUI_MinimapHolder or _G.Minimap, 'BOTTOMLEFT', xoffset, E.Spacing)

		E:CreateMover(A.DebuffFrame, 'DebuffsMover', L["Player Debuffs"], nil, nil, nil, nil, nil, 'auras,debuffs')
	end
end

E:RegisterModule(A:GetName())
