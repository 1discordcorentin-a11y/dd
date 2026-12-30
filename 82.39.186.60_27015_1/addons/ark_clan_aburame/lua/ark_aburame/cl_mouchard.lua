-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_mouchard.lua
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

-- CLAN ABURAME : le mouchard, vu par son pilote (client).
-- La mouche vole CHEZ LE PILOTE, avec ses touches, sans attendre les tics du serveur (meme vol que lui : le serveur
-- reste maitre de la position, la mouche predite le rejoint en douceur ; il la fait aussi passer par les passages de
-- la map, et la laisse repart alors de l'arrivee). La camera la suit de tout pres, un peu en
-- retard (la mouche file devant, la camera rattrape). Pendant ce temps le corps ne bouge pas, ni chez le serveur ni
-- dans la prediction du client, et il garde son cap (cl_effets, op 14). La vue prend la couleur d'un oeil d'insecte
-- (verte, desaturee, legerement ondulee) et le son s'etouffe. Rien n'est dessine hors du sort ; aucune allocation
-- par image hors des appels du moteur.
local etat
local colLaisse = Color(200, 214, 150, 230)
local MAT_ONDE = Material("effects/water_warp01")
local MINS, MAXS = Vector(-4, -4, -4), Vector(4, 4, 4)
local HAUT = Vector(0, 0, 1)
local HIST = 48

net.Receive("ArkAburame_Mouchard", function()
    local op = net.ReadUInt(2)
    local lp = LocalPlayer()
    if op == 1 then
        local m, duree, portee = net.ReadEntity(), net.ReadFloat(), net.ReadFloat()
        local vitesse, accel, frein = net.ReadFloat(), net.ReadFloat(), net.ReadFloat()
        local ancre, pos, vel = net.ReadVector(), net.ReadVector(), net.ReadVector()
        local visee = { portee_visee = net.ReadFloat(), cone_visee = net.ReadFloat(), portee_marque = net.ReadFloat() }
        etat = { mouche = m, t0 = CurTime(), fin = CurTime() + duree, portee = portee, ancre = ancre,
            vitesse = vitesse, accel = accel, frein = frein, pos = pos, vel = vel, cible = Vector(), filtre = { m, lp },
            hist = {}, hi = 0, visee = visee }
        for k = 1, HIST do etat.hist[k] = { t = 0, p = Vector(pos) } end
        -- chez soi aussi, le corps est laisse en transe (double saut, esquive et M1 predits ne partent plus)
        lp.Ark_CorpsInerte = etat.fin
        lp:SetDSP(30)
    elseif op == 0 then
        -- la mouche a pris un passage de la map : elle repart de l'arrivee, la laisse aussi ; la camera n'y glisse
        -- pas a travers la map, et la position du serveur, encore l'ancienne le temps d'un instantane, ne la
        -- ramene pas en arriere
        local pos, ancre = net.ReadVector(), net.ReadVector()
        if not etat then return end
        etat.pos:Set(pos)
        etat.ancre = ancre
        etat.vel = Vector()
        etat.cam = nil
        etat.calme = CurTime() + 0.5
        for k = 1, HIST do etat.hist[k].p:Set(pos) end
    elseif op == 3 then
        -- le serveur fait filer la mouche sur la cible choisie (ou la rend, cible perdue)
        local cible = net.ReadEntity()
        if etat then etat.saut = IsValid(cible) and cible or nil end
    else
        etat = nil
        lp.Ark_CorpsInerte = nil
        lp:SetDSP(0)
    end
end)

local function Actif()
    if not etat then return false end
    if not IsValid(etat.mouche) or CurTime() > etat.fin + 1 then
        etat = nil
        LocalPlayer().Ark_CorpsInerte = nil
        LocalPlayer():SetDSP(0)
        return false
    end
    return true
end
ARK_ABURAME_MOUCHARD_ACTIF = Actif

--- position de la mouche vue par son pilote (predite) ; nil pour toute autre mouche
function ARK_ABURAME_MOUCHE_PREDITE(m)
    if etat and etat.mouche == m and Actif() then return etat.pos end
end

-- le corps ne bouge pas dans la prediction du client non plus : sans ca il marchait chez le pilote puis revenait
-- en arriere a chaque correction du serveur (les touches restent dans la commande : le serveur les lit pour la mouche)
local SANS_SAUT = bit.bnot(bit.bor(IN_JUMP, IN_DUCK))
hook.Add("SetupMove", "ArkAburame_MouchardCorps", function(ply, mv)
    if etat == nil or ply ~= LocalPlayer() or not Actif() then return end   -- 19/12/2026 : etat d'abord
    mv:SetForwardSpeed(0) mv:SetSideSpeed(0) mv:SetUpSpeed(0)
    mv:SetButtons(bit.band(mv:GetButtons(), SANS_SAUT))
    local v = mv:GetVelocity()
    mv:SetVelocity(Vector(0, 0, math.min(v.z, 0)))
end)

-- la position du serveur, a l'instant ou elle a ete calculee, correspond a la prediction d'il y a (ping + lissage) :
-- on la compare a l'historique, pas a la position courante (sinon la mouche serait ramenee en arriere en vol)
local cvInterp, cvRatio, cvTaux = GetConVar("cl_interp"), GetConVar("cl_interp_ratio"), GetConVar("cl_updaterate")
local function Retard()
    local lerp = cvInterp and cvInterp:GetFloat() or 0.1
    if cvRatio and cvTaux and cvTaux:GetFloat() > 0 then lerp = math.max(lerp, cvRatio:GetFloat() / cvTaux:GetFloat()) end
    return LocalPlayer():Ping() / 1000 + lerp
end
local function Passe(t)
    local h, best, bd = etat.hist, nil, math.huge
    for k = 1, HIST do
        local d = math.abs(h[k].t - t)
        if d < bd then best, bd = h[k], d end
    end
    return best and best.p
end

-- vol predit (meme equation que le serveur, aburame_mouchard.lua) : vitesse lissee vers la commande, glisse contre
-- les murs, laisse ; puis le serveur, maitre, ramene doucement la prediction vers lui
local function Voler(dt)
    local lp = LocalPlayer()
    -- en vol vers une cible, c'est le serveur qui conduit : la mouche vue suit la sienne
    if etat.saut then
        etat.pos:Set(etat.mouche:GetPos())
        for i = 1, HIST do etat.hist[i].p:Set(etat.pos) end
        return
    end
    local x, y, z = 0, 0, 0
    if lp:KeyDown(IN_FORWARD) then y = y + 1 end
    if lp:KeyDown(IN_BACK) then y = y - 1 end
    if lp:KeyDown(IN_MOVERIGHT) then x = x + 1 end
    if lp:KeyDown(IN_MOVELEFT) then x = x - 1 end
    if lp:KeyDown(IN_JUMP) then z = z + 1 end
    if lp:KeyDown(IN_DUCK) then z = z - 1 end
    local a = lp:EyeAngles()
    local v = etat.vitesse
    local c = etat.cible
    c:Set(a:Forward()) c:Mul(y * v)
    c:Add(a:Right() * (x * v))
    c:Add(HAUT * (z * v * 0.5))
    local k = math.min(1, dt * ((x ~= 0 or y ~= 0 or z ~= 0) and etat.accel or etat.frein))
    etat.vel = LerpVector(k, etat.vel, c)
    local pos = etat.pos
    local tr = util.TraceHull({ start = pos, endpos = pos + etat.vel * dt, mins = MINS, maxs = MAXS, filter = etat.filtre,
        mask = MASK_PLAYERSOLID })
    local dest = tr.HitPos
    local d = dest - etat.ancre
    if d:LengthSqr() > etat.portee * etat.portee then dest = etat.ancre + d:GetNormalized() * etat.portee end
    pos:Set(dest)
    -- historique (anneau) puis rattrapage vers le serveur
    local t = CurTime()
    etat.hi = etat.hi % HIST + 1
    local e = etat.hist[etat.hi]
    e.t = t e.p:Set(pos)
    if etat.calme and t < etat.calme then return end
    local passe = Passe(t - Retard())
    if not passe then return end
    local ecart = etat.mouche:GetPos() - passe
    local l2 = ecart:LengthSqr()
    if l2 > 160 * 160 then
        -- trop loin (mur, laisse, rejet du serveur) : on se cale sur lui
        pos:Set(etat.mouche:GetPos())
        for i = 1, HIST do etat.hist[i].p:Set(pos) end
    elseif l2 > 1 then
        ecart:Mul(math.min(1, dt * 3))
        pos:Add(ecart)
        for i = 1, HIST do etat.hist[i].p:Add(ecart) end
    end
end
hook.Add("Think", "ArkAburame_MouchardVol", function()
    if not Actif() then return end
    local dt = FrameTime()
    -- pas d'au plus 1/40 s : meme resultat que le serveur a toute cadence d'image
    while dt > 0 do
        local pas = math.min(dt, 0.025)
        Voler(pas)
        dt = dt - pas
    end
end)

-- la camera de jeu (ark_core) se retire tant que la mouche vole : c'est ce CalcView qui dessine la vue
-- (sans ca, elle gagne la course des CalcView et le pilote vole a l'aveugle, la vue restee sur son corps)
ARK_CAM_CEDE = ARK_CAM_CEDE or {}
ARK_CAM_CEDE.Mouchard = function(ply) return etat ~= nil and ply == LocalPlayer() and Actif() end   -- 19/12/2026 : appele deux fois par image

-- camera : 28 u derriere la mouche, un peu au-dessus et a droite ; elle rattrape la mouche (lissage) sans jamais
-- traverser un mur (le labo de presentation garde la main sur sa propre camera)
hook.Add("CalcView", "ArkAburame_Mouchard", function(ply, pos, ang, fov)
    if etat == nil then return end
    if LAB and LAB.actif and not LAB.camJeu then return end
    if not Actif() then return end
    local p = etat.pos
    local voulu = p - ang:Forward() * 28 + ang:Up() * 7 + ang:Right() * 5
    local tr = util.TraceLine({ start = p, endpos = voulu, mask = MASK_SOLID_BRUSHONLY })
    local cible = tr.Hit and (tr.HitPos + tr.HitNormal * 2) or voulu
    etat.cam = etat.cam and LerpVector(math.min(1, FrameTime() * 10), etat.cam, cible) or cible
    return { origin = etat.cam, angles = ang, fov = (ARK_CamFov and ARK_CamFov(fov) or fov), drawviewer = true, znear = 1 }
end)
hook.Add("ShouldDrawLocalPlayer", "ArkAburame_Mouchard", function()
    if etat and not (LAB and LAB.actif and not LAB.camJeu) then return true end
end)

-- oeil d'insecte : vert, desature, un souffle d'ondulation, un peu de halo
local cm = { ["$pp_colour_addr"] = -0.01, ["$pp_colour_addg"] = 0.02, ["$pp_colour_addb"] = -0.06, ["$pp_colour_brightness"] = -0.07,
    ["$pp_colour_contrast"] = 1.1, ["$pp_colour_colour"] = 0.5, ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0.02, ["$pp_colour_mulb"] = -0.03 }
hook.Add("RenderScreenspaceEffects", "ArkAburame_Mouchard", function()
    local labo = LAB and LAB.actif
    if labo then
        if not ARK_ABURAME_VUE_MOUCHE then return end
    elseif not Actif() then
        return
    end
    local t0 = (not labo and etat and etat.t0) or (ARK_ABURAME_VUE_MOUCHE_T0 or 0)
    local k = math.Clamp((CurTime() - t0) / 0.5, 0, 1)
    cm["$pp_colour_colour"] = 1 - 0.5 * k
    cm["$pp_colour_brightness"] = -0.07 * k
    DrawColorModify(cm)
    if MAT_ONDE and not MAT_ONDE:IsError() then
        MAT_ONDE:SetFloat("$refractamount", (0.012 + math.sin(CurTime() * 6) * 0.005) * k)
        render.UpdateScreenEffectTexture()
        render.SetMaterial(MAT_ONDE)
        render.DrawScreenQuad()
    end
    DrawBloom(0.09, 0.5 * k, 3, 3, 1, 1, 0.03, 0.07, 0.01)
end)

-- LA CIBLE VISEE : celle que la touche « se poser et marquer » prendrait (meme critere que le serveur), en
-- surbrillance, et l'indication de la touche en bas de l'ecran
local colCible = Color(150, 230, 110)
local colAide = Color(220, 235, 200, 230)
local prochaineVisee = 0
local listeCible = {}
hook.Add("Think", "ArkAburame_MouchardVisee", function()
    if not Actif() or etat.saut then if etat then etat.vise = nil end return end
    local t = CurTime()
    if t < prochaineVisee then return end
    prochaineVisee = t + 0.1
    local lp = LocalPlayer()
    etat.vise = ARK_ABURAME and ARK_ABURAME.CibleMarque and ARK_ABURAME.CibleMarque(lp, etat.pos, lp:EyeAngles():Forward(), etat.visee)
end)
hook.Add("PreDrawHalos", "ArkAburame_MouchardVisee", function()
    if not etat or not IsValid(etat.vise) or not Actif() then return end
    listeCible[1] = etat.vise
    halo.Add(listeCible, colCible, 2, 2, 1, true, true)
end)
local function NomTouche()
    local code = Ark_GetKeyCodeForAction and Ark_GetKeyCodeForAction("aburame_marquer")
    local nom = code and code > 0 and input.GetKeyName(code)
    return nom and string.upper(nom) or "F"
end

-- la laisse ne se montre que quand elle se tend
hook.Add("HUDPaint", "ArkAburame_Mouchard", function()
    if not Actif() then return end
    if IsValid(etat.vise) then
        draw.SimpleText("[" .. NomTouche() .. "] ou clic gauche : se poser et marquer", "ArkUI_Small", ScrW() * 0.5, ScrH() * 0.86,
            colAide, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local tendu = math.Clamp(etat.pos:Distance(etat.ancre) / etat.portee, 0, 1)
    if tendu < 0.75 then return end
    draw.SimpleText(string.format("Laisse tendue : %d %%", tendu * 100), "ArkUI_Small", ScrW() * 0.5, ScrH() * 0.9,
        colLaisse, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- LA TRANSE, VUE PAR TOUS : le corps du pilote garde le cap qu'il avait quand son esprit est parti (op 14 de
-- cl_effets : ArkAbuTranseLacet, borne par ArkAbuTranseFin). Inscrit au catalogue du dessin des joueurs
-- (cl_ark_dessin_joueur.lua) : appele seulement pour un joueur en transe.
local capSauve = setmetatable({}, { __mode = "k" })
local capFixe = Angle()
hook.Add("PrePlayerDraw", "ArkAburame_TranseCap", function(ply)
    local fin = ply.ArkAbuTranseFin
    if not fin then return end
    -- fin depassee (message de fin perdu) : l'etat s'efface, le catalogue cesse d'appeler ce hook
    if CurTime() > fin or not ply.ArkAbuTranseLacet then ply.ArkAbuTranseFin, ply.ArkAbuTranseLacet = nil, nil return end
    local s = capSauve[ply]
    if not s then s = Angle() capSauve[ply] = s end
    s:Set(ply:GetRenderAngles())
    capFixe.y = ply.ArkAbuTranseLacet
    ply:SetRenderAngles(capFixe)
    ply.ArkAbuCapPose = true
end)
hook.Add("PostPlayerDraw", "ArkAburame_TranseCapFin", function(ply)
    if not ply.ArkAbuCapPose then return end
    ply.ArkAbuCapPose = nil
    local s = capSauve[ply]
    if s then ply:SetRenderAngles(s) end
end)

