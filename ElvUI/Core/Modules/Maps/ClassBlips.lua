local _G = _G
local E = unpack(_G.ElvUI)
local CB = E:GetModule('ClassBlips')

local UnitClass = _G.UnitClass
local UnitInParty = _G.UnitInParty
local MAX_PARTY_MEMBERS = _G.MAX_PARTY_MEMBERS
local MAX_RAID_MEMBERS = _G.MAX_RAID_MEMBERS

local useClassBlips
local UPDATE_INTERVAL = 0.5
local BLIP_RAID_Y_OFFSET = 0.5
local BLIP_TEX_COORDS = {
	WARRIOR = {0, 0.125, 0, 0.25},
	PALADIN = {0.125, 0.25, 0, 0.25},
	HUNTER = {0.25, 0.375, 0, 0.25},
	ROGUE = {0.375, 0.5, 0, 0.25},
	PRIEST = {0.5, 0.625, 0, 0.25},
	DEATHKNIGHT = {0.625, 0.75, 0, 0.25},
	SHAMAN = {0.75, 0.875, 0, 0.25},
	MAGE = {0.875, 1, 0, 0.25},
	WARLOCK = {0, 0.125, 0.25, 0.5},
	MONK = {0.125, 0.25, 0.25, 0.5},
	DRUID = {0.25, 0.375, 0.25, 0.5},
}

local function UpdateIcon(frame, raid)
	local unit = frame.unit
	if not unit then return end

	local _, class = UnitClass(unit)
	local coords = class and BLIP_TEX_COORDS[class]
	if not coords then return end

	local inParty = not raid or UnitInParty(unit)
	if frame.blipClass == class and frame.blipInParty == inParty then return end
	frame.blipClass, frame.blipInParty = class, inParty

	if inParty then
		frame.icon:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
	else
		frame.icon:SetTexCoord(coords[1], coords[2], coords[3] + BLIP_RAID_Y_OFFSET, coords[4] + BLIP_RAID_Y_OFFSET)
	end
end

local function CreateUpdater(partyPrefix, raidPrefix)
	return function(self, elapsed)
		if not useClassBlips then return end

		if not self.blipInitialized then
			self.blipInitialized = true
			self.blipElapsed = UPDATE_INTERVAL
		else
			self.blipElapsed = (self.blipElapsed or 0) + elapsed
		end

		if self.blipElapsed < UPDATE_INTERVAL then return end
		self.blipElapsed = 0

		for i = 1, MAX_PARTY_MEMBERS do
			local frame = _G[partyPrefix..i]
			if frame and frame.icon and frame:IsShown() then
				UpdateIcon(frame)
			end
		end

		for i = 1, MAX_RAID_MEMBERS do
			local frame = _G[raidPrefix..i]
			if frame and frame.icon and frame:IsShown() then
				UpdateIcon(frame, true)
			end
		end
	end
end

local function SetupUnits(prefix, count, size, texture, raid)
	for i = 1, count do
		local frame = _G[prefix..i]
		local icon = frame and frame.icon
		if icon then
			if useClassBlips and not frame.blipWidth then
				frame.blipWidth, frame.blipHeight = frame:GetSize()
				frame.blipTexture, frame.blipCoords = icon:GetTexture(), {icon:GetTexCoord()}
				icon:SetTexture(texture)
				frame.blipActiveTexture = icon:GetTexture()
				frame:Size(size)
				UpdateIcon(frame, raid)
			elseif not useClassBlips and frame.blipWidth then
				frame:SetSize(frame.blipWidth, frame.blipHeight)
				if icon:GetTexture() == frame.blipActiveTexture then
					icon:SetTexture(frame.blipTexture)
					icon:SetTexCoord(unpack(frame.blipCoords))
				end
				frame.blipClass, frame.blipInParty = nil, nil
				frame.blipWidth, frame.blipHeight = nil, nil
				frame.blipTexture, frame.blipCoords, frame.blipActiveTexture = nil, nil, nil
			end
		end
	end
end

local function RefreshMapIcons(groupIcons)
	useClassBlips = not (groupIcons and groupIcons:IsEnabled())
	if not _G.BattlefieldMinimap then return end

	local texture = E.Media.Textures.PartyRaidBlips
	SetupUnits('BattlefieldMinimapParty', MAX_PARTY_MEMBERS, 16, texture)
	SetupUnits('BattlefieldMinimapRaid', MAX_RAID_MEMBERS, 16, texture, true)
end

local function SetupBattlefieldMap()
	local mapster = E.Libs.AceAddon:GetAddon('Mapster', true)
	local groupIcons = mapster and mapster:GetModule('GroupIcons', true)
	if groupIcons then
		if groupIcons.OnEnable then _G.hooksecurefunc(groupIcons, 'OnEnable', RefreshMapIcons) end
		if groupIcons.OnDisable then _G.hooksecurefunc(groupIcons, 'OnDisable', RefreshMapIcons) end
	end

	RefreshMapIcons(groupIcons)
	_G.BattlefieldMinimap:HookScript('OnUpdate', CreateUpdater('BattlefieldMinimapParty', 'BattlefieldMinimapRaid'))
end

local function BattlefieldLoaded(_, event, addon)
	if addon == 'Blizzard_BattlefieldMinimap' and _G.BattlefieldMinimap then
		E:UnregisterEventForObject(event, CB, BattlefieldLoaded)
		SetupBattlefieldMap()
	end
end

function CB.Initialize()
	local minimap = _G.Minimap
	if minimap and minimap.SetClassBlipTexture then
		minimap:SetClassBlipTexture(E.Media.Textures.PartyRaidBlips)
	end

	if _G.BattlefieldMinimap then
		SetupBattlefieldMap()
	else
		E:RegisterEventForObject('ADDON_LOADED', CB, BattlefieldLoaded)
	end
end

E:RegisterModule(CB:GetName())
