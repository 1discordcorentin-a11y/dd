-- oink.industries
-- lua source: @militaryrp/gamemode/modules/uniforms/sh_insignia.lua
local U = ParadoxMRP.Uniforms


local special = {
["ML.LT"] = "ml_lt", ["GEN.MAJ"] = "gen_maj", ["GEN.LT"] = "gen_lt", ["GEN.COL"] = "gen_col", ["GEN.ARM"] = "gen_arm",
}
local root = "marnal/equipements/wardrobe/ranks/"

function U.SetRankMaterial(ent, short, wearer)
local prior = ent.mrpRankMaterial
if prior then

local actual = ent:GetSubMaterial(prior.slot) or ""
if actual == prior.path or (CLIENT and actual == "") then
local restore = prior.model == ent:GetModel() and prior.original or nil
ent:SetSubMaterial(prior.slot, restore)
end
ent.mrpRankMaterial = nil
end

local name = special[short]
if not name then return end
local model = ent:GetModel()
if not string.StartWith(model, "models/marnal/tenue_ru/") then return end
local female = model:find("_female_", 1, true)


if female and ent:GetSkin() ~= 0 then return end
local camoState = ent.mrpCamo
local offset = female and 0 or camoState and camoState.offset or (wearer or ent):GetNW2Int("MarnalCamouflage", 0)
local camo = U.RussianTerrain(model, offset)
local path = root .. name .. (camo == "foret" and "" or "_" .. camo)
if not file.Exists("materials/" .. path .. ".vmt", "GAME") then return end


local slot = female and 5 or 0
local base = ent:GetMaterials()[slot + 1]
if not base or not (U.IsShoulder(base) or base:find("/m_3ec97d894bf7", 1, true)) then return end
local current = ent:GetSubMaterial(slot) or ""
if current == "" and camoState then current = camoState.slots[slot] or "" end
if current ~= "" and not U.IsShoulder(current) then return end
ent:SetSubMaterial(slot, path)
ent.mrpRankMaterial = {slot = slot, model = model, path = path, original = current ~= "" and current or nil}
end


function U.WardrobeInsignia(ent, ply, hidden)
local short
if not hidden and string.StartWith(ply:GetModel(), "models/marnal/tenue_ru/") then
local char, job = ply:GetChar(), Paradox.JobsByTeam[ply:Team()]
if char and job and job.id == char:GetJob() and job.corps == "ru_terre"
and job.faction == "russie" and char:GetFaction() == job.faction then
local rank, group = ParadoxMRP.Ranks.GetPlayerRank(ply)
if rank and group == job.faction then short = string.upper(string.Trim(rank.short or "")) end
end
end
U.SetRankMaterial(ent, short, ply)
end

