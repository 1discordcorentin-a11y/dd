-- oink.industries
-- lua source: lua/melon_commander/client/hooks.lua
hook.Add("PostDrawTranslucentRenderables", MelonCommander.Hook.PostDrawTranslucentRenderables, function(depth, skybox, is3dSkybox)
  if skybox then return end
  if MelonCommander.Selection ~= nil and MelonCommander.Selection.IsSelecting then 
    MelonCommander.DrawSelection() 
  end

  for k, v in ipairs(MelonCommander.Utility.Render.DeferredDrawCalls) do
    v()
  end
end)

hook.Add("PreDrawHUD", MelonCommander.Hook.PreDrawHUD, function()
  MelonCommander.Utility.Render.ClearDeferredDrawCalls()
end)

hook.Add("InitPostEntity", MelonCommander.Hook.InitPostEntity, function()
  MelonCommander.Utility.Config.Load(MelonCommander.LocalPlayerPreferences, "player_preferences")
  MelonCommander.LocalPlayerPreferences.StartingPosition = MelonCommander.RandomStartingPosition
  
  MelonCommander.ReplicateLocalPlayerPreferences()
end)

local hudHiddenElements = {
	["CHudHealth"] = true,
	["CHudBattery"] = true
}

hook.Add("HUDShouldDraw", MelonCommander.Hook.HUDShouldDraw, function(elementName)
  if not IsValid(LocalPlayer()) then return end

  local activeWeapon = LocalPlayer():GetActiveWeapon()
  if not IsValid(activeWeapon) then return end

  local activeWeaponClass = activeWeapon:GetClass()
  if activeWeaponClass ~= "weapon_melon_commander_controller" then return end

  if hudHiddenElements[elementName] then
    return false
  end
end)
