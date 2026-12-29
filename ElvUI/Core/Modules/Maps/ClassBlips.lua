local _G = _G
local E = unpack(_G.ElvUI)
local CB = E:GetModule('ClassBlips')

function CB.Initialize()
	local minimap = _G.Minimap
	if minimap and minimap.SetClassBlipTexture then
		minimap:SetClassBlipTexture(E.Media.Textures.PartyRaidBlips)
	end
end

E:RegisterModule(CB:GetName())
