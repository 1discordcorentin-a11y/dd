-- oink.industries
-- lua source: addons/ark_luge/lua/entities/ark_luge_patins/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

local LOIN2 = 700 * 700
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Planche = Vector(4, 0, 28)

function ENT:Draw()
    self:DrawModel()
end

--- Le nom et la touche, sur la planche vide entre les patins et le banc.
function ENT:DrawTranslucent()
    local L = ARK_LUGE
    if not L or not L.Ecrire then return end
    local o = self:GetPos()
    local d = EyePos():DistToSqr(o)
    if d > LOIN2 then return end
    local a = math.min(1, (LOIN2 - d) / (LOIN2 * 0.4)) * 255
    if not self.ou then
        self.ou = self:LocalToWorld(self.Planche)
        self.lacet = self:LocalToWorldAngles(Angle(0, 90, 90))
    end
    local il = L.Patins[LocalPlayer():EntIndex()] ~= nil
    self.touche = self.touche or L.ToucheDe("+use", "E")
    cam.Start3D2D(self.ou, self.lacet, 0.105)
        L.Texte("Patins à glace", "ARK_Luge_Map_Gros", 0, -40, L.COL.BLANC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a)
        L.Texte(self.touche .. (il and " : rendre" or " : prendre, gratuit"), "ARK_Luge_Map_CorpsB", 0, 42, L.COL.OR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, a)
    cam.End3D2D()
end

