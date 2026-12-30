-- oink.industries
-- lua source: addons/ark_ermite_serpent/lua/entities/ark_kuchi_kabuto_pluie_crocs.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "ark_kuchi_kabuto_grand_serpent"
ENT.PrintName = "Grand serpent (pluie de crocs)"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.AutomaticFrameAdvance = false
ENT.MODELE = "models/slayn/arkaia/arkaia_kuchi/kabuto_pluie_crocs/grand_serpent_pluie.mdl"
ENT.IMAGES = { chaine_1 = 102, chaine_2 = 102, chaine_3 = 102, chaine_4 = 102 }

function ENT:Tete(img)
    local T = ARK_KUCHI_KPC_TETE and ARK_KUCHI_KPC_TETE[self:GetSeq()]
    if not T then return nil end
    local n = #T
    local f = math.Clamp(img, 0, n - 1)
    local i0 = math.floor(f)
    local i1 = math.min(i0 + 1, n - 1)
    local a = f - i0
    local p0, p1 = T[i0 + 1], T[i1 + 1]
    local l = Vector(p0[1] + (p1[1] - p0[1]) * a, p0[2] + (p1[2] - p0[2]) * a, p0[3] + (p1[3] - p0[3]) * a)
    return self:LocalToWorld(l), l
end

if CLIENT then
    local V = Vector()
    function ENT:Echelles(img)
        local T = ARK_KUCHI_KPC_ECH and ARK_KUCHI_KPC_ECH[self:GetSeq()]
        if not T then return end
        local n = T.images
        local f = math.Clamp(img, 0, n - 1)
        local i0 = math.floor(f)
        local i1 = math.min(i0 + 1, n - 1)
        local a = f - i0
        for nom, ks in pairs(T.os) do
            local b = self.Os[nom]
            if b == nil then b = self:LookupBone(nom) or -1 self.Os[nom] = b end
            if b >= 0 then
                local k0 = ks[math.min(i0 + 1, #ks)]
                local k1 = ks[math.min(i1 + 1, #ks)]
                V:SetUnpacked(k0[1] + (k1[1] - k0[1]) * a, k0[2] + (k1[2] - k0[2]) * a, k0[3] + (k1[3] - k0[3]) * a)
                self:ManipulateBoneScale(b, V)
            end
        end
    end
    return
end

function ARK_KUCHI.SerpentPluie(pos, yaw, o)
    local e = ents.Create("ark_kuchi_kabuto_pluie_crocs")
    if not IsValid(e) then return end
    e:SetPos(pos)
    e:SetAngles(Angle(0, yaw, 0))
    e.Opts = o
    e:SetSeq(o.seq)
    e:SetSolZ(pos.z)
    e:Spawn()
    e:Activate()
    if o.decalage and o.decalage > 0 then e:SetDebut(CurTime() - o.decalage) end
    return e
end

