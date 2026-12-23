-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_level_forge/cl_data.lua
if SERVER then return end
KAVEN=KAVEN or {}
KAVEN.ForgeData=KAVEN.ForgeData or {}
local F=KAVEN.ForgeData
local function finite(value)
 local n=tonumber(value)
 if n and n==n and n~=math.huge and n~=-math.huge then return n end
end





local function niveaux(nom,...)
 local NV=KAVEN.Niveaux
 local fn=NV and NV[nom]
 if not isfunction(fn) then return 0 end
 local ok,n=pcall(fn,...)
 n=ok and finite(n)
 return n and math.max(0,math.floor(n)) or 0
end
function F.Snapshot()
 local ply=LocalPlayer()
 if not IsValid(ply) or not isfunction(ply.getDarkRPVar) then return end
 local level,xp=finite(ply:getDarkRPVar("level")),finite(ply:getDarkRPVar("xp"))
 local config=LevelSystemConfiguration
 if not level or level<0 or not xp or xp<0 or not istable(config) then return end
 local mult,max=finite(config.XPMult),finite(config.MaxLevel)
 if not mult or mult<=0 or not max or max<1 then return end
 local need
 if isfunction(ply.getMaxXP) then local ok,result=pcall(ply.getMaxXP,ply) if ok then need=finite(result) end end




 need=need or (KAVEN.XP and KAVEN.XP.Seuil and KAVEN.XP.Seuil(level)) or (10+level*(level+1)*90)*mult
 if need<=0 then return end
 return {level=math.floor(level),xp=xp,need=need,max=math.floor(max),reward="",
  cadre=math.min(niveaux("Cadre",ply),4),attente=niveaux("EnAttente")}
end
function F.Milestone(oldLevel,newLevel)



 local NV=KAVEN.Niveaux
 if NV and istable(NV.Paliers) and isfunction(NV.Nom) then
  local palier
  for _,p in ipairs(NV.Paliers) do
   if p.niveau>oldLevel and p.niveau<=newLevel and p.objets and p.objets[1] then palier=p end
  end
  if palier then
   local ok,nom=pcall(NV.Nom,palier.objets[1])
   if ok and isstring(nom) and nom~="" then return "Récompense : "..nom.." · F6" end
  end
 end
 local names={}
 for _,job in pairs(RPExtraTeams or {}) do
  local required=math.max(finite(job.kaven_niveau) or 0,finite(job.level) or 0)
  if required>oldLevel and required<=newLevel and isstring(job.name) then names[#names+1]=job.name end
 end
 table.sort(names)
 if #names==0 then return "" end
 if #names==1 then return "Niveau requis atteint : "..names[1] end
 return "Niveau requis atteint pour "..#names.." métiers"
end

