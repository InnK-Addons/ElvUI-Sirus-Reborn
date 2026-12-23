local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local format, floor = format, math.floor
local strjoin = strjoin

local GetExpertise = GetExpertise
local GetCombatRating = GetCombatRating
local GetCombatRatingBonus = GetCombatRatingBonus
local UnitAttackSpeed = UnitAttackSpeed

local CR_EXPERTISE_TOOLTIP = CR_EXPERTISE_TOOLTIP
local STAT_EXPERTISE = STAT_EXPERTISE
local CR_EXPERTISE = CR_EXPERTISE

local displayString, expertisePercentDisplay, expertiseValueDisplay, ttStr, db = '', '', '', ''
local expertisePercent, offhandExpertisePercent = 0, 0
local expertiseRating, expertiseBonusRating = 0, 0
local expertise, offhandExpertise = 0, 0

local function OnEvent(self)
	expertisePercent, offhandExpertisePercent = GetExpertise()
	expertise = floor(expertisePercent * 4 + 0.5)
	offhandExpertise = floor((offhandExpertisePercent or 0) * 4 + 0.5)
	expertiseRating, expertiseBonusRating = GetCombatRating(CR_EXPERTISE), GetCombatRatingBonus(CR_EXPERTISE)

	local _, offhandSpeed = UnitAttackSpeed('player')
	if offhandSpeed and offhandExpertisePercent then
		expertisePercentDisplay = format('%.2f%% / %.2f%%', expertisePercent, offhandExpertisePercent)
		expertiseValueDisplay = format('%d / %d', expertise, offhandExpertise)
		ttStr = '%s / %s'
	else
		expertisePercentDisplay = format('%.2f%%', expertisePercent)
		expertiseValueDisplay = format('%d', expertise)
		ttStr = '%s'
	end

	self.text:SetFormattedText(displayString, STAT_EXPERTISE..': ', db.textFormat == 'CUR' and expertiseValueDisplay or expertisePercentDisplay)
end

local function OnEnter()
	if db.disableTooltip then return end

	DT.tooltip:ClearLines()

	DT.tooltip:AddDoubleLine(STAT_EXPERTISE, format(ttStr, expertise, offhandExpertise), 1, 1, 1)
	DT.tooltip:AddLine(format(CR_EXPERTISE_TOOLTIP, expertisePercentDisplay, expertiseRating, expertiseBonusRating))

	DT.tooltip:Show()
end

local function ApplySettings(self, hex)
	db = E.global.datatexts.settings[self.name]

	displayString = strjoin('', '%s', hex, '%s|r')
end

DT:RegisterDatatext('Expertise', L["Enhancements"], { 'COMBAT_RATING_UPDATE', 'PLAYER_EQUIPMENT_CHANGED', 'UNIT_STATS', 'UNIT_AURA', 'ACTIVE_TALENT_GROUP_CHANGED', 'PLAYER_TALENT_UPDATE' }, OnEvent, nil, nil, OnEnter, nil, STAT_EXPERTISE, nil, ApplySettings)
