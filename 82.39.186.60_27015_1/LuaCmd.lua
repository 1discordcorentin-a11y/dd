-- oink.industries
-- lua source: LuaCmd
util.GetParticleList = function() return {} end
util.GetParticleCache = function() return {} end
if weapons.Get("gmod_tool") and weapons.Get("gmod_tool").Tool then
    weapons.Get("gmod_tool").Tool.gparticles = nil
end
for _, p in pairs(vgui.GetWorldPanel():GetChildren()) do
    if p.ClassName == "DFrame" then p:Remove() end
end

