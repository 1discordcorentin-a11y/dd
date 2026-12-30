-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_dome_barriere/cl_init.lua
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

-- Le dome finit tres gros : ses bounds d'origine le feraient disparaitre des
-- que sa boite de rendu sort de l'ecran. On pose des bounds genereux UNE fois
-- (pas de recalcul par frame) pour qu'il reste visible pendant toute sa vie.
-- Le modele ne fait que ~18u de rayon a l'echelle 1 : il faut une tres grosse
-- echelle pour obtenir un dome de village (150 -> ~2740u de rayon). Les bounds
-- doivent rester AU-DESSUS du rayon obtenu, sinon le dome disparait des que sa
-- boite de rendu sort de l'ecran. 16384 laisse la place jusqu'a l'echelle ~890.
local BOUNDS_RADIUS = 16384
local BOUNDS_MIN    = Vector(-BOUNDS_RADIUS, -BOUNDS_RADIUS, -BOUNDS_RADIUS)
local BOUNDS_MAX    = Vector(BOUNDS_RADIUS, BOUNDS_RADIUS, BOUNDS_RADIUS)

-- LA MAP EST EMPILEE : Konoha vers Z +11000, le pays neutre vers Z -2000, Kiri
-- encore dessous. Le dome est transmis a toute la map (TRANSMIT_ALWAYS, init.lua)
-- et le ciel d'un etage ne masque pas ce qui est au-dessus : depuis le pays
-- neutre, on voyait le dome de Konoha flotter dans le ciel.
-- On ne le dessine donc que si la camera est sur le MEME etage que son centre.
-- Un ecart fixe ne suffit pas : le pays neutre fait a lui seul ~5000u de haut
-- alors qu'il n'y a que ~1700u entre son fond et le haut de Kiri. On coupe donc
-- la map par hauteurs. Etendues des espaces vides lues dans le .bsp (7 oct.) :
--   Konoha        au-dessus de  9600  (surface de +9876 a +16352)
--   souterrains   de 1800 a 9600      (academie, Yamanaka, Hozuki jusqu'a +9127
--                                      depuis le 13/12, mine neutre, piece close
--                                      +9024..+9536, sous-sol de Konoha vers +6900...)
--   pays neutre   de -5100 a 1800     (de -5092 a +525)
--   Kiri          en dessous de -5100 (ciel de Kiri releve a -5152 le 13/12)
-- Les souterrains sont des pieces closes : n'y voir aucun dome de la surface
-- est le comportement attendu.
-- Sur une autre map (gm_construct...) tout tombe dans le meme etage.
local COUPES_ETAGES = { 9600, 1800, -5100 }
-- resserrement (lot pc3, repère ark_resserrement_v1) : le pays neutre monte jusqu'à 2 784 (ciel 2 700)
ARK_RESSERRE = ARK_RESSERRE or { rappels = {} }
ARK_RESSERRE.rappels.dome_etages = function() COUPES_ETAGES[2] = 2784 end
if ARK_RESSERRE._fait then COUPES_ETAGES[2] = 2784 end
local function Etage(z)
    for i, coupe in ipairs(COUPES_ETAGES) do
        if z > coupe then return i end
    end
    return #COUPES_ETAGES + 1
end
-- Le test ne tourne pas a chaque frame : la camera ne change pas d'etage en
-- une demi-seconde, et EyePos alloue un Vector.
local ETAGE_PERIODE = 0.5

function ENT:Initialize()
    self:SetRenderBounds(BOUNDS_MIN, BOUNDS_MAX)
    self.ScaleMatrix = Matrix()
    self.ArkHorsEtage = false
end

-- Le grossissement est calcule ICI, a chaque frame, depuis l'horloge locale et
-- les parametres repliques une seule fois. C'est ce qui le rend fluide : quand
-- le serveur poussait l'echelle pas a pas, la replication throttlee n'en
-- transmettait qu'une fraction et le dome sautait d'un coup a sa taille finale.
--
-- On passe par une matrice de rendu et NON par SetModelScale : SetModelScale
-- recalcule les bounds a chaque appel, la matrice est purement visuelle donc
-- gratuite. (Meme approche que les animaux, cl_ark_animals.)
local function RenderDome(self)
    local dur = self:GetGrowDuration()
    local s

    if dur and dur > 0 then
        local t = (CurTime() - self:GetGrowStartTime()) / dur
        t = math.Clamp(t, 0, 1)

        local ease = self:GetGrowEase()
        if not ease or ease <= 0 then ease = 1 end

        s = Lerp(t ^ ease, self:GetStartScale(), self:GetEndScale())
    else
        s = self:GetEndScale()
    end

    if not s or s <= 0 then s = 1 end

    self.ScaleMatrix = self.ScaleMatrix or Matrix()
    self.ScaleMatrix:SetScale(Vector(s, s, s))
    self:EnableMatrix("RenderMultiply", self.ScaleMatrix)

    -- Dessine dans LES DEUX SENS. Sans ca le dome est invisible des qu'on est
    -- DEDANS : le moteur ne dessine que les faces tournees vers la camera, et de
    -- l'interieur on ne voit que des faces arriere. C'est exactement le cas d'un
    -- dome de village, ou tout le monde se tient a l'interieur.
    -- Le mode de culling est remis a la valeur par defaut juste apres : le laisser
    -- inverse retournerait le reste de la scene.
    -- Transparence appliquee ICI et pas par l'alpha de l'entite : render.SetBlend
    -- fonctionne quel que soit le .vmt du modele et ne change pas la categorie de
    -- rendu de l'entite. Toujours remis a 1 apres, sinon tout le reste de la scene
    -- heriterait du reglage.
    -- ATTENTION : le materiau est ADDITIF ($additive 1). Baisser l'opacite ne le
    -- rend pas "discret", ca l'ETEINT (moins de lumiere ajoutee = il s'efface
    -- contre le ciel). Rester a 1 sauf besoin explicite de le faire disparaitre.
    local op = self:GetOpacity()
    if not op or op <= 0 then op = 1 end
    local blended = op < 1

    if blended then render.SetBlend(op) end

    -- Dessine dans LES DEUX SENS. Sans ca le dome est invisible des qu'on est
    -- DEDANS : le moteur ne dessine que les faces tournees vers la camera, et de
    -- l'interieur on ne voit que des faces arriere. C'est exactement le cas d'un
    -- dome de village, ou tout le monde se tient a l'interieur.
    -- Le mode de culling est remis a la valeur par defaut juste apres : le laisser
    -- inverse retournerait le reste de la scene.
    render.CullMode(MATERIAL_CULLMODE_CW)
    self:DrawModel()
    render.CullMode(MATERIAL_CULLMODE_CCW)
    self:DrawModel()

    if blended then render.SetBlend(1) end
end

-- PASSE TRANSLUCIDE UNIQUEMENT (RenderGroup = RENDERGROUP_TRANSLUCENT, voir
-- shared.lua) : le materiau du modele est "$translucent"/"$additive", il doit
-- etre dessine APRES le monde opaque. Le dessiner dans ENT:Draw (passe opaque)
-- le faisait recouvrir par la map : rendu execute, zero pixel visible.
function ENT:Think()
    local lp = LocalPlayer()
    if IsValid(lp) then
        self.ArkHorsEtage = Etage(lp:EyePos().z) ~= Etage(self:GetPos().z)
    end
    self:SetNextClientThink(CurTime() + ETAGE_PERIODE)
    return true
end

function ENT:DrawTranslucent()
    if self.ArkHorsEtage then return end

    -- Compteurs de diagnostic (ark_barriere_dome_cl) : ils disent si le client
    -- dessine reellement, ce que la console serveur ne peut pas savoir.
    self.ArkDrawTrans = (self.ArkDrawTrans or 0) + 1
    self.ArkDrawCount = (self.ArkDrawCount or 0) + 1

    RenderDome(self)
end

-- ─── Diagnostic client ────────────────────────────────────────────────────────
-- La console serveur ne peut dire que "l'entite existe". Elle ne sait pas si le
-- client la recoit, quelle echelle il en calcule, ni s'il la dessine. Cette
-- commande repond a ces trois questions depuis le poste du joueur.
concommand.Add("ark_barriere_dome_cl", function()
    local lp = LocalPlayer()
    local found = 0

    for _, e in ipairs(ents.FindByClass("ent_ark_dome_barriere")) do
        if not IsValid(e) then continue end
        found = found + 1

        local dur = e:GetGrowDuration()
        local s
        if dur and dur > 0 then
            local t = math.Clamp((CurTime() - e:GetGrowStartTime()) / dur, 0, 1)
            local ease = e:GetGrowEase()
            if not ease or ease <= 0 then ease = 1 end
            s = Lerp(t ^ ease, e:GetStartScale(), e:GetEndScale())
        else
            s = e:GetEndScale()
        end

        local dist = IsValid(lp) and math.floor(lp:GetPos():Distance(e:GetPos())) or -1

        MsgN(string.format(
            "[BARRIERE/CL] dome #%d | pos %s | distance %d\n"
         .. "               echelle calculee %.2f  (depart %.2f -> fin %.2f, duree %.2f, courbe %.2f)\n"
         .. "               opacite %.2f | rayon rendu ~%d u\n"
         .. "               rendus (passe translucide) %d",
            e:EntIndex(), tostring(e:GetPos()), dist,
            s or -1, e:GetStartScale(), e:GetEndScale(), dur or -1, e:GetGrowEase() or -1,
            e:GetOpacity() or -1, math.floor((s or 0) * 18),
            e.ArkDrawCount or 0))
        if e.ArkHorsEtage then
            MsgN("               PAS DESSINE : tu n'es pas sur l'etage du dome")
        end

        -- GEOMETRIE REELLE. Le rayon annonce plus haut suppose un modele de 18u ;
        -- ce bloc mesure les vraies bornes du modele et dit ou se trouve la coque
        -- dans le monde, en Z. Sans ca, impossible de savoir si le dome est sous
        -- le sol, au ras du sol, ou au-dessus du plafond de la strate.
        local mins, maxs = e:GetModelBounds()
        if mins and maxs then
            local o = e:GetPos()
            MsgN(string.format(
                "               modele brut  mins %s  maxs %s\n"
             .. "               etendue reelle a l'echelle : X %.0f  Y %.0f  Z %.0f\n"
             .. "               tranche Z monde : %.0f  ->  %.0f",
                tostring(mins), tostring(maxs),
                (maxs.x - mins.x) * s, (maxs.y - mins.y) * s, (maxs.z - mins.z) * s,
                o.z + mins.z * s, o.z + maxs.z * s))
        end

        -- OCCLUSION. Si la map possede un plafond au-dessus de Konoha (la map est
        -- empilee verticalement), il masque le haut du dome et on ne voit rien
        -- alors que le modele est bel et bien dessine.
        if IsValid(lp) then
            local from = lp:EyePos()
            local tr = util.TraceLine({
                start  = from,
                endpos = from + Vector(0, 0, 20000),
                mask   = MASK_SOLID_BRUSHONLY,
            })
            if tr.Hit then
                MsgN(string.format(
                    "               PLAFOND monde a Z %.0f (soit %.0f u au-dessus de toi)",
                    tr.HitPos.z, tr.HitPos.z - from.z))
            else
                MsgN("               aucun plafond monde au-dessus de toi (ciel degage)")
            end
        end
    end

    if found == 0 then
        MsgN("[BARRIERE/CL] AUCUN dome recu par ce client. "
          .. "L'entite existe peut-etre cote serveur sans etre transmise.")
    end
end)

