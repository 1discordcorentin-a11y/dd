-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_med_ivstand/cl_init.lua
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

-- La perche à perfusion, et SA POCHE.
--
-- La poche est dessinée en 3D2D sur le crochet : une enveloppe translucide, un
-- niveau de sang qui descend vraiment avec le temps, une goutte qui tombe dans
-- la tubulure. Elle se lit d'un coup d'œil depuis l'autre bout de la salle —
-- c'est tout l'intérêt d'accrocher plutôt que de cliquer dans un sac.
--
-- Rien n'est alloué par image : les couleurs sont des brouillons réutilisés et
-- la géométrie est calculée en place (OPTIMISATION.md §2).

local PORTEE = 300

local COL_SANG    = Color(158, 26, 34)
local COL_SANG_HI = Color(206, 52, 58)
local COL_REJET   = Color(226, 74, 74)
local COL_POCHE   = Color(228, 232, 236)
local COL_TUBE    = Color(198, 206, 212)
local COL_OMBRE   = Color(0, 0, 0)

local sc1 = Color(0, 0, 0, 0)
local function C(base, a)
    sc1.r, sc1.g, sc1.b, sc1.a = base.r, base.g, base.b, a or base.a
    return sc1
end
local sc2 = Color(0, 0, 0, 0)
local function C2(base, a)
    sc2.r, sc2.g, sc2.b, sc2.a = base.r, base.g, base.b, a or base.a
    return sc2
end

surface.CreateFont("ARK_IV_Label", {
    font = "Chinese Rocks Rg", size = 34, weight = 500, antialias = true,
})
surface.CreateFont("ARK_IV_Small", {
    font = "Rajdhani SemiBold", size = 24, weight = 600, antialias = true,
})

function ENT:Initialize()
end

--- Angle de la poche : face au joueur, calée sur la perche. Réutilisée d'une
--- image sur l'autre.
local posT, angT = Vector(), Angle()

function ENT:Draw()
    self:DrawModel()

    local g = self:GetGroupe()
    if g == "" then return end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local mien = self:GetPos()
    if lp:GetPos():DistToSqr(mien) > PORTEE * PORTEE then return end

    local reste = self:Restant()
    local rejet = self:GetRejet()

    posT:Set(mien)
    posT.z = posT.z + self:OBBMaxs().z - 6

    angT:Set(lp:EyeAngles())
    angT.p, angT.y, angT.r = 0, angT.y - 90, 90

    cam.Start3D2D(posT, angT, 0.09)
        -- ── la poche ────────────────────────────────────────────────────────
        local pw, ph = 62, 92
        local px, py = -pw * 0.5, -ph - 26

        draw.RoundedBox(10, px + 3, py + 4, pw, ph, C(COL_OMBRE, 90))
        draw.RoundedBox(10, px, py, pw, ph, C(COL_POCHE, 70))

        -- le sang : il occupe le BAS de la poche, et le niveau descend
        local hSang = math.max(0, (ph - 10) * reste)
        if hSang > 1 then
            local sy = py + ph - 5 - hSang
            draw.RoundedBox(8, px + 5, sy, pw - 10, hSang,
                C(rejet and COL_REJET or COL_SANG, 235))
            -- reflet en haut du liquide : ce qui lui donne du volume
            draw.RoundedBox(8, px + 5, sy, pw - 10, math.min(10, hSang),
                C2(rejet and COL_REJET or COL_SANG_HI, 200))
        end

        -- l'enveloppe par-dessus, et le crochet
        surface.SetDrawColor(C(COL_POCHE, 120))
        surface.DrawOutlinedRect(px, py, pw, ph, 2)
        surface.DrawRect(px + pw * 0.5 - 1, py - 10, 2, 10)

        -- ── la tubulure et la goutte ────────────────────────────────────────
        surface.SetDrawColor(C(COL_TUBE, 150))
        surface.DrawRect(px + pw * 0.5 - 1, py + ph, 2, 40)

        if reste > 0 and not rejet and not self:GetPause() then
            -- une goutte descend en boucle : c'est ce qui montre que ça coule
            local k = (CurTime() * 1.6) % 1
            draw.RoundedBox(3, px + pw * 0.5 - 3, py + ph + 4 + 30 * k, 6, 7,
                C(COL_SANG, 235))
        end

        -- ── l'étiquette ─────────────────────────────────────────────────────
        local txt = rejet and "REJET" or (g .. "   " .. math.Round(reste * 100) .. " %"
            .. (self:GetPause() and "  ·  PAUSE" or ""))
        draw.SimpleText(txt, "ARK_IV_Label", 0, py - 34,
            C(rejet and COL_REJET or COL_POCHE, 245), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(self:GetDonneur(), "ARK_IV_Small", 0, py - 12,
            C2(COL_TUBE, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_med_ivstand", 120, PORTEE, function(ent, tOut)
        local g = ent:GetGroupe()
        tOut.titre = "Perche a perfusion"
        if g ~= "" then
            tOut.sous = ent:GetRejet() and "REJET — le corps refuse la poche"
                or ("Poche " .. g .. (ent:GetPause() and " en pause  ·  " or " en cours  ·  ")
                    .. math.Round(ent:Restant() * 100) .. " %")
        else
            -- L'etiquette dit si la perche est rattachee a un lit OCCUPE : avec
            -- des lits colles, c'est la seule facon de verifier d'un coup d'oeil
            -- qu'on va perfuser le bon patient.
            local lit = ent.Lit and ent:Lit() or nil
            if not IsValid(lit) then
                tOut.sous = "Aucun lit a portee"
            elseif IsValid(lit:GetNWEntity("ArkMed_Patient")) then
                tOut.sous = "Prete — lit occupe"
            else
                tOut.sous = "Lit voisin vide"
            end
        end
        tOut.touche = "E"
        tOut.verbe  = "Transfuser"
        return true
    end)
end

hook.Add("InitPostEntity", "ArkMedIVStand_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

