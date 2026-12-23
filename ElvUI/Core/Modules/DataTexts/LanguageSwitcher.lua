local E, L, V, P, G = unpack(ElvUI)
local DT = E:GetModule('DataTexts')

local _G = _G
local strjoin, wipe = strjoin, wipe
local hooksecurefunc = hooksecurefunc

local GetNumLanguages = GetNumLanguages
local GetLanguageByIndex = GetLanguageByIndex
local C_Chat = C_Chat

local displayString = ''
local menuList = {}

local function GetCurrentLanguage()
	local editBox = _G.DEFAULT_CHAT_FRAME and _G.DEFAULT_CHAT_FRAME.editBox
	return (editBox and editBox.language) or C_Chat.GetActiveLanguage() or _G.GetDefaultLanguage('player') or ''
end

local function SelectLanguage(_, language, languageID)
	if type(languageID) == 'number' and C_Chat.SetSelectedLanguage(languageID) then
		_G.SetLanguageForAllChatTabs(language, languageID)
	end
end

local function OnEvent(self)
	self.text:SetFormattedText(displayString, GetCurrentLanguage())
end

local function OnEnter()
	DT.tooltip:ClearLines()
	DT.tooltip:AddLine(L["Language Switcher"], 1, 1, 1)
	DT.tooltip:AddLine(' ')
	DT.tooltip:AddDoubleLine(L["Left Click:"], L["Select language from the list"], 1, 1, 1, 1, 1, 0)
	DT.tooltip:Show()
end

local function OnClick(self, button)
	if button ~= 'LeftButton' then return end
	wipe(menuList)

	local current = GetCurrentLanguage()
	for i = 1, GetNumLanguages() do
		local language, languageID = GetLanguageByIndex(i)
		if language and type(languageID) == 'number' then
			menuList[#menuList + 1] = { text = language, arg1 = language, arg2 = languageID, func = SelectLanguage, checked = language == current }
		end
	end

	if #menuList == 0 then return end
	E:SetEasyMenuAnchor(E.EasyMenu, self)
	_G.EasyMenu(menuList, E.EasyMenu, nil, nil, nil, 'MENU')
end

local function ApplySettings(_, hex)
	displayString = strjoin('', hex, '%s|r')
end

hooksecurefunc('SetLanguageForAllChatTabs', function()
	DT:ForceUpdate_DataText('LanguageSwitcher')
end)

DT:RegisterDatatext('LanguageSwitcher', nil, { 'PLAYER_ENTERING_WORLD' }, OnEvent, nil, OnClick, OnEnter, nil, L["Language Switcher"], nil, ApplySettings)
