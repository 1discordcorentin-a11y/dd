-- oink.industries
-- lua source: lua/melon_commander/shared/ai.lua
if SERVER then
  AddCSLuaFile("melon_commander/server/ai/default/default.lua")
  AddCSLuaFile("melon_commander/server/ai/default/vanilla.lua")
  AddCSLuaFile("melon_commander/server/ai/default/void.lua")
  AddCSLuaFile("melon_commander/server/ai/default/falcon.lua")
  AddCSLuaFile("melon_commander/server/ai/default/empire.lua")
end

MelonCommander.AI = MelonCommander.AI or {}
MelonCommander.AI.Providers = MelonCommander.AI.Providers or {}
MelonCommander.AI.DefaultProvider = MelonCommander.AI.DefaultProvider or "default"

function MelonCommander.AI.RegisterProvider(providerIdentifier)
  local providerTable = MelonCommander.AI.Providers[providerIdentifier]
  if providerTable ~= nil then
    return providerTable
  end

  providerTable = {
    Identifier = providerIdentifier,
    StateClass = nil,
    Think = function() end
  }

  MelonCommander.AI.Providers[providerIdentifier] = providerTable
  return providerTable
end

function MelonCommander.AI.GetProvider(providerIdentifier)
  return MelonCommander.AI.Providers[providerIdentifier]
end

function MelonCommander.AI.GetProviders()
  return MelonCommander.AI.Providers
end

function MelonCommander.GetCurrentProviderIdentifier()
  local currentProvider = MelonCommander.AI.DefaultProvider

  if MelonCommander.GameRules ~= nil and isstring(MelonCommander.GameRules.CurrentAIProvider) then
    currentProvider = MelonCommander.GameRules.CurrentAIProvider
  end

  if MelonCommander.AI.GetProvider(currentProvider) == nil then
    currentProvider = MelonCommander.AI.DefaultProvider
  end

  return currentProvider
end

function MelonCommander.GetCurrentProvider()
  return MelonCommander.AI.GetProvider(MelonCommander.GetCurrentProviderIdentifier())
end

include("melon_commander/server/ai/default/default.lua")

hook.Call(MelonCommander.Hook.LoadAIProviders)

