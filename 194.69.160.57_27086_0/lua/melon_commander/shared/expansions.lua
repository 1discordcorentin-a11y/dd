-- oink.industries
-- lua source: lua/melon_commander/shared/expansions.lua
AddCSLuaFile("expansions/base.lua")

MelonCommander.Expansions = {}

hook.Call(MelonCommander.Hook.PreLoadBase)

include("expansions/base.lua")

hook.Call(MelonCommander.Hook.PostLoadBase)

hook.Call(MelonCommander.Hook.LoadExpansions)

