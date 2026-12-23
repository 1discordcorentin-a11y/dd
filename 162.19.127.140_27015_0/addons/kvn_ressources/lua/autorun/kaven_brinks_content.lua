-- oink.industries
-- lua source: addons/kvn_ressources/lua/autorun/kaven_brinks_content.lua
if SERVER then
 AddCSLuaFile()
 for i=1,16 do AddCSLuaFile("kaven_brinks_content/part_"..i..".lua") end
 return
end
local chunks={}
for i=1,16 do chunks[i]=include("kaven_brinks_content/part_"..i..".lua") end
local bytes=util.Decompress(util.Base64Decode(table.concat(chunks)))
assert(bytes and #bytes==2098437,"Brinks content integrity")
file.CreateDir("kaven_content")
local path="kaven_content/brinks_textures_v2.dat"
if file.Read(path,"DATA")~=bytes then file.Write(path,bytes) end
local mounted=game.MountGMA("data/"..path)

local fixed=CreateMaterial("kaven_brinks_belt_live_v3","VertexLitGeneric",{
 ["$basetexture"]="models/kaven/brinks_belt_fixed",
 ["$bumpmap"]="models/brinks/security/tanker_gear_belt_n",["$model"]=1})
local belt=Material("models/brinks/security/tanker_gear_belt_black")
for _,key in ipairs({"$basetexture","$bumpmap"}) do
 local texture=fixed:GetTexture(key)
 if texture then belt:SetTexture(key,texture) end
end
belt:Recompute()
file.CreateDir("kaven_optimisation")
file.Write("kaven_optimisation/brinks_fixed.json",util.TableToJSON({mounted=mounted or false,bytes=#bytes}))

