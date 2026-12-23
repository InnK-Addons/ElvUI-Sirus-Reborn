local E = unpack(ElvUI)
local BL = E:GetModule('Blizzard')

local _G, ipairs = _G, ipairs
local Model_StartPanning, Model_StopPanning = Model_StartPanning, Model_StopPanning

-- Reborn's ModelWithZoomTemplate already owns rotation, wheel and OnUpdate.
local function OnMouseDown(model, button)
	if button == 'RightButton' and not model.mouseDown then
		Model_StartPanning(model)
	end
end

local function OnMouseUp(model, button)
	if model.panning and button == 'RightButton' then
		Model_StopPanning(model)
	end
end

local function OnHide(model)
	if model.panning then Model_StopPanning(model) end
	model.mouseDown = false
end

function BL:ModelControls()
	if not E.private.general.modelControls or not Model_StartPanning or not Model_StopPanning then return end

	for _, name in ipairs({ 'PetModelFrame', 'PetStableModel' }) do
		local model = _G[name]
		if model then
			model.maxZoom = 2.8
			model:EnableMouse(true)
			model:EnableMouseWheel(true)
			model:HookScript('OnMouseDown', OnMouseDown)
			model:HookScript('OnMouseUp', OnMouseUp)
			model:HookScript('OnHide', OnHide)
		end
	end
end
