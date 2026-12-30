-- oink.industries
-- lua source: addons/ark_academy/lua/weapons/gmod_tool/stools/ark_academie_chaise.lua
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

-- ============================================================================
--  OUTIL — POSER LES PLACES ASSISES DE L'ACADÉMIE
--
--  Une salle de classe, ce sont quarante chaises ; un amphithéâtre, deux cents.
--  À la commande console, chaque place demande de viser, taper la commande,
--  vérifier, corriger. L'outil réduit ça à UN CLIC, et surtout il MONTRE ce
--  qu'on s'apprête à poser : le point d'ancrage sur l'assise, et la silhouette
--  du corps là où il tombera vraiment.
--
--    · clic gauche  — poser une place sur la chaise visée
--    · clic droit   — retirer la place visée
--    · recharger    — afficher / masquer les places déjà posées
--
--  La pose passe par `ARK_ACADEMY.Seat.Poser`, exactement comme la commande :
--  une place posée à l'outil est identique à une place posée à la main.
--
--  QUAND TOUT EST POSÉ : `ark_academie_chaises_permanentes` les rend toutes
--  permanentes d'un coup. Les rendre permanentes une par une au PermaProps,
--  c'est le même problème que la pose, une deuxième fois.
-- ============================================================================

TOOL.Category    = "Arkaïa - Académie"
TOOL.Name        = "#tool.ark_academie_chaise.name"
TOOL.Command     = nil
TOOL.ConfigName  = ""

TOOL.ClientConVar["sens"]  = "0"   -- 0 = sens de la chaise, 1 = sens du poseur
TOOL.ClientConVar["pivot"] = "0"   -- degrés à ajouter au sens retenu

if CLIENT then
    language.Add("tool.ark_academie_chaise.name", "Places assises (académie)")
    language.Add("tool.ark_academie_chaise.desc",
        "Pose les places assises invisibles sur les chaises de la carte.")
    language.Add("tool.ark_academie_chaise.0",
        "Clic gauche : poser  ·  Clic droit : retirer  ·  R : voir les places posées")
end

--- Le staff seul. Le serveur revérifie de toute façon dans `Seat.Poser` — ce
--- test-ci ne sert qu'à ne pas faire cliquer dans le vide.
local function Autorise(ply)
    return ARK_ACADEMY and ARK_ACADEMY.PeutPoser and ARK_ACADEMY.PeutPoser(ply)
end

function TOOL:LeftClick(trace)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not Autorise(ply) then return false end

    local place, motif = ARK_ACADEMY.Seat.Poser(ply, {
        sensPoseur = self:GetClientNumber("sens", 0) >= 1,
        pivot      = self:GetClientNumber("pivot", 0),
        muet       = true,
    })

    if not place then
        -- On ne dit QUE les refus. En rafale, un message par pose réussie
        -- remplit le chat avant la troisième rangée.
        if motif and ARK_SendNotification then
            ARK_SendNotification(ply, "Academie", motif, "error", 4)
        end
        return false
    end

    ply:EmitSound("buttons/button15.wav", 60, 120, 0.4)
    return true
end

function TOOL:RightClick(trace)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not Autorise(ply) then return false end

    local place = ARK_ACADEMY.Seat.Visee(ply, 220)
    if not IsValid(place) then return false end

    place:Remove()
    ply:EmitSound("buttons/button10.wav", 60, 100, 0.4)
    return true
end

function TOOL:Reload(trace)
    if CLIENT then return true end

    local ply = self:GetOwner()
    if not Autorise(ply) or not IsValid(ply) then return false end

    ply:ConCommand("ark_academie_chaises_voir")
    return true
end

function TOOL.BuildCPanel(panel)
    panel:Help("Vise une chaise et clique. La place se colle au centre de "
        .. "l'assise et reprend le sens du prop.")

    panel:ControlHelp("Clic droit : retirer la place visee.\n"
        .. "R : afficher les places deja posees.")

    panel:CheckBox("Prendre MON orientation plutot que celle de la chaise",
        "ark_academie_chaise_sens")

    panel:NumSlider("Pivot supplementaire", "ark_academie_chaise_pivot", -180, 180, 0)
    panel:ControlHelp("Pour un modele de chaise dont l'avant n'est pas la ou on croit.")

    panel:Help("")
    panel:Button("Rendre TOUTES les places permanentes",
        "ark_academie_chaises_permanentes")
    panel:ControlHelp("A faire une fois la salle finie. "
        .. "« ark_academie_chaises_permanentes info » compte sans rien ecrire.")
end

-- ============================================================================
--  L'APERÇU — voir avant de cliquer
--
--  Deux boîtes : l'ANCRE, là où la place se posera, et le CORPS, là où le joueur
--  atterrira vraiment (l'écart entre les deux est le réglage d'assise). Sans
--  cet aperçu on pose à l'aveugle et on ne le découvre qu'en allant s'asseoir,
--  quarante fois.
-- ============================================================================

if CLIENT then
    local COL_ANCRE = Color(96, 214, 130, 235)
    local COL_CORPS = Color(228, 96, 128, 200)
    local COL_SENS  = Color(62, 205, 210, 235)

    -- hissés hors du rendu : ce hook tourne à chaque image tant que l'outil est
    -- en main (OPTIMISATION.md §2)
    local CORPS_MINS = Vector(-13, -13, 0)
    local CORPS_MAXS = Vector(13, 13, 38)
    local ANCRE_MINS = Vector(-8, -8, -3)
    local ANCRE_MAXS = Vector(8, 8, 3)
    local ANG        = Angle(0, 0, 0)

    local function Actif(lp)
        local arme = IsValid(lp) and lp:GetActiveWeapon()
        if not IsValid(arme) or arme:GetClass() ~= "gmod_tool" then return false end
        return arme:GetMode() == "ark_academie_chaise"
    end

    hook.Add("PostDrawTranslucentRenderables", "ARK_Academie_ApercuChaise",
    function(depth, sky)
        if sky then return end

        local lp = LocalPlayer()
        if not Actif(lp) then return end
        if not (ARK_ACADEMY and ARK_ACADEMY.AssiseVisee) then return end

        local tr = lp:GetEyeTrace()
        if not tr.Hit then return end
        if tr.HitPos:DistToSqr(lp:EyePos()) > 200 * 200 then return end

        local pos, yaw = ARK_ACADEMY.AssiseVisee(lp, tr)

        local cv = GetConVar("ark_academie_chaise_sens")
        if cv and cv:GetInt() >= 1 then yaw = lp:EyeAngles().y end
        cv = GetConVar("ark_academie_chaise_pivot")
        yaw = (yaw + (cv and cv:GetFloat() or 0)) % 360
        ANG.y = yaw

        render.SetColorMaterial()

        -- l'ancre, sur l'assise
        render.DrawWireframeBox(pos, ANG, ANCRE_MINS, ANCRE_MAXS, COL_ANCRE, true)

        -- le sens : la flèche montre où l'assis regardera
        local fwd = ANG:Forward()
        render.DrawLine(pos, pos + fwd * 26, COL_SENS, true)
        render.DrawWireframeSphere(pos + fwd * 26, 3, 6, 6, COL_SENS, true)

        -- LE CORPS, là où il tombera vraiment
        local corps = ARK_ACADEMY.CibleAssise(pos, ANG)
        render.DrawWireframeBox(corps, ANG, CORPS_MINS, CORPS_MAXS, COL_CORPS, true)
        render.DrawLine(pos, corps, COL_CORPS, true)
    end)
end

