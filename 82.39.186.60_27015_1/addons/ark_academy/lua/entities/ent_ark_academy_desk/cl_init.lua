-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_desk/cl_init.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

include("shared.lua")

-- Le bureau ne dessine rien : c'est un meuble de la carte qu'on double. Toute sa
-- présence visuelle passe par l'étiquette 3D partagée — même badge, même
-- distance, même arbitrage de priorité que le reste du serveur.

local COL_CADRE = Color(232, 168, 72, 200)

local voir = false

net.Receive("ARK_Academy_DeskDebug", function()
    voir = net.ReadBool()
end)

function ENT:Initialize()
end

--- Sans boîte de rendu, le moteur croit l'entité ponctuelle (sa boîte de
--- collision est nulle) et cesse de la dessiner dès que son origine sort de
--- l'écran.
function ENT:GetRenderBounds()
    return Vector(-24, -24, -24), Vector(24, 24, 24)
end

function ENT:Draw()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if lp:GetPos():DistToSqr(self:GetPos()) > 600 * 600 then return end

    -- Tant que `ark_academie_visible` vaut 1, le meuble se montre : sans ça on
    -- ne peut ni le poser, ni vérifier qu'il est là.
    local montrer = voir or (ARK_ACADEMY and ARK_ACADEMY.Visible and ARK_ACADEMY.Visible())
    if not montrer then return end

    self:DrawModel()

    -- REPÉRAGE : une croix au point d'interaction, pour le poser au bon endroit.
    local p = self:GetPos()
    local a = self:GetAngles()
    render.SetColorMaterial()
    render.DrawLine(p - a:Right() * 12, p + a:Right() * 12, COL_CADRE, true)
    render.DrawLine(p - a:Up() * 12,    p + a:Up() * 12,    COL_CADRE, true)
    render.DrawLine(p, p + a:Forward() * 20, COL_CADRE, true)
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_academy_desk", 118, 200, function(ent, tOut)
        local direction = ent:EstDirection()

        tOut.titre  = direction and "Direction de l'academie" or "Bureau du professeur"
        tOut.sous   = direction and "Personnel, cours, eleves, equipes"
                                 or "Cours donnes et bulletins"
        tOut.touche = "E"
        tOut.verbe  = "Consulter"
        return true
    end)
end

hook.Add("InitPostEntity", "ArkAcademyDesk_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

