-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_seat/cl_init.lua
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

-- Une place assise est INVISIBLE en jeu : c'est la chaise du décor qu'on voit,
-- et l'étiquette ARK_LABEL3D qui dit qu'on peut s'y mettre.
--
-- Le mode repérage (`ark_academie_chaises_voir`) la rend visible pour le staff
-- le temps de la poser : sans lui, on aligne quarante places à l'aveugle.

-- Toute la piece : on doit voir d'un coup d'oeil ou il reste une place, pas
-- la chercher siege par siege.
local PORTEE = 700

local COL_LIBRE   = Color(96, 214, 130, 220)
local COL_OCCUPEE = Color(238, 178, 62, 220)
local COL_SENS    = Color(62, 205, 210, 235)
local COL_CORPS   = Color(228, 96, 128, 200)

-- Hissés hors du rendu : `Draw` tourne par place et par image, et la règle du
-- dépôt est zéro allocation par frame (OPTIMISATION.md §2).
local CORPS_MINS = Vector(-13, -13, 0)
local CORPS_MAXS = Vector(13, 13, 38)

local voir = false

net.Receive("ARK_Academy_SeatDebug", function()
    voir = net.ReadBool()
end)

function ENT:Initialize()
end

--- Sans boîte de rendu, le moteur croit l'entité ponctuelle (sa boîte de
--- collision est nulle) et cesse de la dessiner dès que son origine sort de
--- l'écran — y compris le repérage.
function ENT:GetRenderBounds()
    return Vector(-24, -24, -24), Vector(24, 24, 24)
end

--- Invisible en jeu : c'est la chaise du décor qu'on voit. Mais tant que
--- `ark_academie_visible` vaut 1, on montre TOUT — sinon on pose quarante places
--- à l'aveugle, et on ne peut même pas constater qu'elles existent.
function ENT:Draw()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos = self:GetPos()
    if lp:GetPos():DistToSqr(pos) > 1000000 then return end   -- 1000 u

    local montrer = voir or (ARK_ACADEMY and ARK_ACADEMY.Visible and ARK_ACADEMY.Visible())
    if not montrer then return end

    self:DrawModel()

    local occupee = IsValid(self:GetOccupant())
    local col = occupee and COL_OCCUPEE or COL_LIBRE

    -- le volume de la place
    render.SetColorMaterial()
    render.DrawWireframeBox(pos, angle_zero,
        Vector(-8, -8, -18), Vector(8, 8, 4), col, true)

    -- son SENS : la fleche part du siege et montre ou l'assis regardera
    local ang = self:GetAngles()
    local fwd = ang:Forward()
    render.DrawLine(pos, pos + fwd * 26, COL_SENS, true)
    render.DrawWireframeSphere(pos + fwd * 26, 3, 6, 6, COL_SENS, true)

    -- LE CORPS, LÀ OÙ IL TOMBERA VRAIMENT.
    --
    -- La boîte verte est l'ANCRE, posée sur l'assise de la chaise ; le joueur,
    -- lui, atterrit au décalage près. Aligner à l'aveugle et aller s'asseoir
    -- pour constater, quarante fois, c'est ce qui rendait la pose pénible : on
    -- montre donc les deux, et l'écart entre elles.
    if not voir then return end

    local corps = ARK_ACADEMY.CibleAssise(self:GetPos(), ang, self)
    render.DrawWireframeBox(corps, ang, CORPS_MINS, CORPS_MAXS, COL_CORPS, true)
    render.DrawLine(pos, corps, COL_CORPS, true)
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_academy_seat", 130, PORTEE, function(ent, tOut)
        local lp = LocalPlayer()

        -- ASSIS, ON NE VOIT PLUS LES PLACES. Quarante etiquettes devant un
        -- eleve qui suit un cours, c'est un mur de texte entre lui et le
        -- tableau. Il sait ou il est, et il sait que E le leve.
        if IsValid(lp) and IsValid(lp:GetNWEntity("Ark_AssiseEnt")) then return false end

        -- Occupée : personne d'autre ne peut s'y mettre, on n'affiche rien.
        if IsValid(ent:GetOccupant()) then return false end

        tOut.titre  = "Place assise"
        tOut.sous   = "Libre"
        tOut.touche = "E"
        tOut.verbe  = "S'asseoir"
        -- En demi-teinte : c'est un repere, pas une annonce. Toute la piece en
        -- est couverte, et a pleine opacite elle cachait les pupitres.
        tOut.alpha  = 0.55
        return true
    end)
end

hook.Add("InitPostEntity", "ArkAcademySeat_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

