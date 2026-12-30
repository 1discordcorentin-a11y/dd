-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/ark_aburame/cl_effets.lua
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

-- CLAN ABURAME (client) : visuels de l'essaim vivant, de l'assaut sur une victime, du passif (morsure, sens de la
-- colonie) et du mouchard (sortie, transe, marque). Un message par evenement (net ArkAburame_Effets), tout le reste
-- est local et borne dans le temps (chaque essaim porte sa fin : rien ne survit a un message perdu).
local HAUT = Vector(0, 0, 1)
local function Os(ent, nom)
    if not IsValid(ent) then return nil end
    local id = ent:LookupBone(nom)
    local m = id and ent:GetBoneMatrix(id)
    return m and m:GetTranslation() or nil
end
local function Tete(ent) return Os(ent, "ValveBiped.Bip01_Head1") or (IsValid(ent) and ent:GetPos() + HAUT * 64) end
local function Borne(es, duree, fondu) if es then es.fin, es.dureeFin = CurTime() + duree, fondu or 0.8 end return es end

-- parametres animes : P[cle] de 0 a 1 sur une duree (maree qui grimpe, insectes qui envahissent la vue)
local montees = {}
local function Animer(es, cle, d) montees[#montees + 1] = { es = es, cle = cle or "montee", t0 = CurTime(), d = d } end

-- ── assaut : ce que vit la victime ─────────────────────────────────────
-- vue des autres : son corps couvert d'insectes qui rampent, d'autres tombent et remontent ; sa propre vue :
-- des insectes en 3D qui envahissent le champ depuis les bords et frolent l'objectif, le bourdonnement colle a
-- elle, des a-coups de camera au rythme de sa lutte. Tout est dans le monde (aucun calque 2D).
-- boucles d'insectes (points de boucle dans le WAV : elles tournent tant que le son vit, en 3D sur leur entite)
local BOURDON = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_essaim.wav"
local SON_ESSAIM = "slayn/arkaia/arkaia_ermite_01/aburame_commun/boucle_essaim.wav"
local assauts = {}
local function Prolonger(es, fin) if es then es.fin, es.dureeFin = fin, 0.8 end end
local function Assaut(victime, duree, intense)
    if not ARK_ESSAIM or not IsValid(victime) then return end
    local fin = CurTime() + duree
    local a = assauts[victime]
    if a then
        a.fin = math.max(a.fin, fin)
        if a.heros then a.heros.fin = a.fin end
        for _, es in ipairs({ a.corps, a.rampe, a.ruissel, a.vue, a.frole }) do Prolonger(es, a.fin + 0.8) end
        return
    end
    local o = victime:GetPos()
    a = { fin = fin, secousse = 0 }
    a.corps = ARK_ESSAIM.Creer({ pos = o, ancre = victime, depart = o + HAUT * 2, grappes = intense and 60 or 36, forme = "corps",
        params = { corps = victime, epaisseur = 5, ramper = 1.6, echelle = 0.24 }, voile = 0.12, naissance = 0.35, eclats = 0.4 })
    -- par-dessus la masse, de gros insectes epars qui grimpent : on les distingue un a un sur ses vetements
    a.rampe = ARK_ESSAIM.Creer({ pos = o, ancre = victime, depart = o + HAUT * 2, grappes = intense and 34 or 24, forme = "corps",
        clair = true, params = { corps = victime, epaisseur = 7, ramper = 2.2, echelle = 0.3 }, voile = 0, naissance = 0.5 })
    a.ruissel = ARK_ESSAIM.Creer({ pos = o, ancre = victime, depart = o + HAUT * 40, grappes = intense and 26 or 12, forme = "ruisselle",
        params = { corps = victime, chute = 110, cadence = 0.55, echelle = 0.2 }, voile = 0, naissance = 0.6 })
    if victime == LocalPlayer() then
        local e = EyePos()
        -- grappes claires (22 insectes face a l'objectif) : chaque insecte se lit, l'ecran se peuple sans se noircir
        a.vue = ARK_ESSAIM.Creer({ pos = e, ancre = e, depart = e, grappes = intense and 30 or 20, forme = "vue", clair = true,
            params = { couverture = 0, dmin = 14, dmax = 64, champ = 60, echelle = 0.13 }, voile = 0, naissance = 0.15, eclats = 0.3 })
        a.frole = ARK_ESSAIM.Creer({ pos = e, ancre = e, depart = e, grappes = 4, forme = "vue", clair = true,
            params = { couverture = 0, dmin = 9, dmax = 12, champ = 48, echelle = 0.1 }, voile = 0, naissance = 0.3 })
        Animer(a.vue, "couverture", intense and 0.8 or 0.55)
        -- et de vraies mouches, tout pres de ses yeux
        a.heros = ARK_ESSAIM.Heros({ n = intense and 10 or 6, duree = duree, taille = 0.9, dmin = 12, dmax = 40, champ = 50 })
        Animer(a.frole, "couverture", 1.4)
        a.son = CreateSound(victime, BOURDON)
        if a.son then a.son:SetSoundLevel(70) a.son:PlayEx(0.6, 118) end
    end
    for _, es in ipairs({ a.corps, a.rampe, a.ruissel, a.vue, a.frole }) do Prolonger(es, fin + 0.8) end
    assauts[victime] = a
end
ARK_ABURAME = ARK_ABURAME or {}
ARK_ABURAME.Assaut = Assaut

hook.Add("Think", "ArkAburame_Effets", function()
    if #montees == 0 and next(assauts) == nil then return end   -- 19/12/2026 : rien en cours
    local now = CurTime()
    for i = #montees, 1, -1 do
        local m = montees[i]
        local k = math.Clamp((now - m.t0) / m.d, 0, 1)
        if m.es and m.es.P then m.es.P[m.cle] = k * k * (3 - 2 * k) end
        if k >= 1 then table.remove(montees, i) end
    end
    for v, a in pairs(assauts) do
        if not IsValid(v) or now >= a.fin then
            if a.son then a.son:FadeOut(0.6) end
            if a.vue then a.vue.P.couverture = 0 end
            assauts[v] = nil
        elseif v == LocalPlayer() and now >= a.secousse then
            -- elle se debat : a-coups irreguliers de la vue
            a.secousse = now + 0.32 + math.random() * 0.3
            util.ScreenShake(EyePos(), 2.2 + math.random() * 1.6, 9, 0.28, 40)
        end
    end
end)

local ops = {}

-- ESSAIM VIVANT : Shino se dissout en une immense nuee qui le suit (son corps est cache par le serveur).
-- La nuee nait quand son porteur (ent_ark_aburame_nuee) arrive chez ce client : au lancement, ou en cours de route
-- pour un joueur qui arrive (plus de nuee manquee sur un message perdu ou hors de vue). Elle s'ancre sur le porteur,
-- que le client interpole (le joueur cache ne l'est plus : la nuee avancait par a-coups), et chez le lanceur sur le
-- joueur lui-meme (position predite).
ARK_ABURAME_NUEE = ARK_ABURAME_NUEE or {}
function ARK_ABURAME_NUEE.Naitre(ply, porteur)
    if not ARK_ESSAIM or not IsValid(ply) or not IsValid(porteur) then return end
    local rayon = porteur:GetRayon()
    local duree = porteur:GetFin() - CurTime()
    if duree <= 0 or rayon <= 0 then return end
    if ply.ArkAbuVivant then ARK_ABURAME_NUEE.Fin(ply) end
    local ancre = ply == LocalPlayer() and ply or porteur
    local o = ancre:GetPos()
    local nuage = { ancre = ancre, rayon = rayon, haut = 70, aplati = 0.5, sens = 1, echelle = 0.95 }
    local n
    if CurTime() - porteur:GetDebut() < 0.6 then
        -- le corps se defait : les insectes quittent ses os et s'ouvrent en tempete
        n = ARK_ESSAIM.Creer({ pos = o, ancre = ancre, depart = o + HAUT * 40, grappes = 150, forme = "corps",
            params = { corps = ply, epaisseur = 10, echelle = 0.35 }, voile = 0.55, naissance = 0.05, eclats = 0.6 })
        timer.Simple(0.25, function()
            local v = IsValid(ply) and ply.ArkAbuVivant
            if v and v.n == n then n:Forme("nuage", nuage, 0.7) end
        end)
    else
        -- arrivee en cours de route : la nuee est deja la
        n = ARK_ESSAIM.Creer({ pos = o, ancre = ancre, depart = o + HAUT * 40, grappes = 150, forme = "nuage", params = nuage,
            voile = 0.55, naissance = 0.3, eclats = 0.6 })
    end
    -- un coeur plus dense tourne au centre, la ou il se tient
    local c = ARK_ESSAIM.Creer({ pos = o, ancre = ancre, depart = o + HAUT * 40, grappes = 36, forme = "colonne",
        params = { rayon = 34, hauteur = 150, rotation = 7, echelle = 0.4 }, voile = 0.3, naissance = 0.4, eclats = 0.4 })
    -- renforts : des nuees sortent des arbres, des buissons et de l'herbe alentour et rejoignent la tempete
    local r = ARK_ESSAIM.Creer({ pos = o, ancre = ancre, depart = o + HAUT * 40, departs = ARK_ESSAIM.Sources(o, 30, 800, ply),
        grappes = 36, forme = "nuage", params = { rayon = rayon * 0.85, haut = 60, aplati = 0.55, sens = 1, echelle = 0.6 },
        voile = 0.3, naissance = 0.4, eclats = 0.4 })
    r:Forme("nuage", r.P, 1.8)
    -- borne de securite : si le retrait du porteur n'arrivait jamais ici, la nuee s'eteint seule
    Borne(r, duree + 1.5, 0.6)
    Borne(n, duree + 1.5, 0.6)
    Borne(c, duree + 1.5, 0.6)
    -- le grondement de la tempete, porte par la nuee elle-meme (3D : il la suit) et tenu toute la technique
    local son = CreateSound(porteur, SON_ESSAIM)
    if son then
        son:SetSoundLevel(85)
        son:PlayEx(0, 96)
        son:ChangeVolume(1, 0.6)
    end
    ply.ArkAbuVivant = { n = n, c = c, r = r, porteur = porteur, son = son }
end

-- fin de l'essaim vivant (porteur retire) : la nuee converge et Shino se reforme
function ARK_ABURAME_NUEE.Fin(ply, porteur)
    if not IsValid(ply) then return end
    local v = ply.ArkAbuVivant
    if not v or (porteur and v.porteur ~= porteur) then return end
    ply.ArkAbuVivant = nil
    if v.son then v.son:FadeOut(1.2) end
    v.n:Forme("corps", { corps = ply, epaisseur = 8, echelle = 0.32 }, 0.35)
    v.n:Dissiper(0.9)
    v.c:Dissiper(0.4)
    if v.r then v.r:Dissiper(0.6) end
end

-- 8 : fouet de l'essaim vivant vers une proie
ops[8] = function(ply)
    local cible, temps = net.ReadEntity(), net.ReadFloat()
    if not ARK_ESSAIM or not IsValid(ply) or not IsValid(cible) then return end
    local o = ply:GetPos() + HAUT * 70
    local f = ARK_ESSAIM.Creer({ pos = o, ancre = o, cible = cible, depart = o, grappes = 30, forme = "flot",
        params = { aller = true, etalement = 0.35, defile = 1 / math.max(temps, 0.1), cambrure = 60, largeur = 22, echelle = 0.45 },
        voile = 0.25, naissance = 0.03, eclats = 0.6 })
    timer.Simple(temps, function()
        if IsValid(cible) then f:Forme("corps", { corps = cible, epaisseur = 8, ramper = 1.2, echelle = 0.3 }, 0.15) end
        f:Dissiper(1.1)
    end)
    Borne(f, temps + 1.6, 0.4)
end

-- 10 : assaut sur une victime (paralysie du chasseur, nuee de l'essaim vivant)
ops[10] = function(ply)
    local victime, duree, intense = net.ReadEntity(), net.ReadFloat(), net.ReadBool()
    Assaut(victime, duree, intense)
end


-- 11 : passif, morsure de la colonie : un jet d'insectes du torse de l'Aburame vers son agresseur, qui les a sur les bras
local BRAS_COURT = { "ValveBiped.Bip01_R_Forearm", "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Forearm", "ValveBiped.Bip01_L_Hand" }
ops[11] = function(ply)
    local cible = net.ReadEntity()
    if not ARK_ESSAIM or not IsValid(ply) or not IsValid(cible) then return end
    local o = ply:WorldSpaceCenter()
    local f = ARK_ESSAIM.Creer({ pos = o, ancre = o, cible = cible, depart = o, grappes = 10, forme = "flot", clair = true,
        params = { aller = true, etalement = 0.3, defile = 1 / 0.18, cambrure = 10, largeur = 8, echelle = 0.3 },
        voile = 0, naissance = 0.02 })
    timer.Simple(0.18, function()
        if IsValid(cible) then f:Forme("corps", { corps = cible, os = BRAS_COURT, epaisseur = 3, ramper = 2, echelle = 0.24 }, 0.1) end
        f:Dissiper(0.9)
    end)
    Borne(f, 1.4, 0.4)
end

-- 12 : passif, la colonie sent un adversaire dans le dos : quelques insectes jaillissent de la nuque vers lui, s'arretent
-- a mi-chemin et bourdonnent sur place (on sait d'ou il vient), puis rentrent
local NUQUE = "ValveBiped.Bip01_Neck1"
ops[12] = function(ply)
    local cible = net.ReadEntity()
    if not ARK_ESSAIM or not IsValid(ply) or not IsValid(cible) then return end
    local o = Os(ply, NUQUE) or ply:EyePos()
    local vers = o + (Tete(cible) - o) * 0.45
    local s = ARK_ESSAIM.Creer({ pos = o, ancre = o, cible = vers, depart = o, grappes = 6, forme = "flot", clair = true,
        params = { aller = true, etalement = 0.3, defile = 1 / 0.35, cambrure = 14, largeur = 6, echelle = 0.26 },
        voile = 0, naissance = 0.05 })
    timer.Simple(0.35, function()
        s:Forme("nuage", { ancre = vers, rayon = 14, haut = 0, aplati = 0.8, echelle = 0.24 }, 0.15)
        timer.Simple(0.9, function()
            if IsValid(ply) then s:Forme("corps", { corps = ply, os = { NUQUE }, epaisseur = 2, echelle = 0.2 }, 0.3) end
            s:Dissiper(0.6)
        end)
    end)
    Borne(s, 2.2, 0.4)
    if ply == LocalPlayer() then ply:EmitSound("slayn/arkaia/arkaia_ermite_01/aburame_commun/ailes_1.wav", 55, 150, 0.5) end
end

-- 13 : mouchard, la mouche sort de la manche : un filet d'insectes de la main au point de depart, qui s'y resserre
ops[13] = function(ply)
    local vers = net.ReadVector()
    if not ARK_ESSAIM or not IsValid(ply) then return end
    local o = Os(ply, "ValveBiped.Bip01_R_Hand") or ply:WorldSpaceCenter()
    local s = ARK_ESSAIM.Creer({ pos = o, ancre = o, cible = vers, depart = o, grappes = 8, forme = "flot", clair = true,
        params = { aller = true, etalement = 0.3, defile = 1 / 0.3, cambrure = 12, largeur = 6, echelle = 0.24 }, voile = 0, naissance = 0.05 })
    timer.Simple(0.3, function()
        s:Forme("boule", { ancre = vers, rayon = 6, rotation = 9, echelle = 0.12 }, 0.2)
        s:Dissiper(0.5)
    end)
    Borne(s, 1.2, 0.4)
end

-- 14 : mouchard, la transe : un voile d'insectes rampe sur le corps reste en arriere, qui garde son cap (duree 0 = fin ;
-- le cap est lu par cl_mouchard.lua, borne par sa fin : un message de fin perdu ne le fige pas pour toujours)
ops[14] = function(ply)
    local duree, lacet = net.ReadFloat(), net.ReadFloat()
    if not IsValid(ply) then return end
    ply.ArkAbuTranseFin = duree > 0 and CurTime() + duree + 1 or nil
    ply.ArkAbuTranseLacet = duree > 0 and lacet or nil
    if not ARK_ESSAIM then return end
    if ply.ArkAbuTranse then ply.ArkAbuTranse:Dissiper(0.6) ply.ArkAbuTranse = nil end
    if duree <= 0 then return end
    local o = ply:GetPos()
    ply.ArkAbuTranse = Borne(ARK_ESSAIM.Creer({ pos = o, ancre = ply, depart = o + HAUT * 30, grappes = 26, forme = "corps", clair = true,
        params = { corps = ply, epaisseur = 3, ramper = 1.1, echelle = 0.2 }, voile = 0, naissance = 0.8 }), duree, 0.6)
end

-- 15 : mouchard, la mouche se pose sur un adversaire : quelques insectes eclatent autour de lui
ops[15] = function(ply)
    local cible = net.ReadEntity()
    if not ARK_ESSAIM or not IsValid(cible) then return end
    local c = cible:WorldSpaceCenter()
    local b = ARK_ESSAIM.Creer({ pos = c, ancre = cible, depart = c, grappes = 8, forme = "corps", clair = true,
        params = { corps = cible, epaisseur = 4, ramper = 2, echelle = 0.2 }, voile = 0, naissance = 0.05 })
    b:Dissiper(1.2)
end

-- 4 : NUEE VENGERESSE, la riposte : un jet d'insectes du torse de Shino jusqu'a son agresseur, qui en est couvert et
-- paralyse (assaut : sa propre vue envahie s'il s'agit de soi)
ops[4] = function(ply)
    local cible, trajet, paralysie = net.ReadEntity(), net.ReadFloat(), net.ReadFloat()
    if not ARK_ESSAIM or not IsValid(ply) or not IsValid(cible) then return end
    local o = ply:WorldSpaceCenter()
    local f = ARK_ESSAIM.Creer({ pos = o, ancre = o, cible = cible, depart = o, grappes = 34, forme = "flot",
        params = { aller = true, etalement = 0.35, defile = 1 / math.max(trajet, 0.1), cambrure = 40, largeur = 18, echelle = 0.42 },
        voile = 0.2, naissance = 0.02, eclats = 0.5 })
    timer.Simple(trajet, function()
        if IsValid(cible) then
            f:Forme("corps", { corps = cible, epaisseur = 6, ramper = 1.6, echelle = 0.3 }, 0.12)
            Assaut(cible, paralysie, false)
        end
        f:Dissiper(paralysie + 0.4)
    end)
    Borne(f, trajet + paralysie + 1.2, 0.5)
end

-- 6 : NUEE VENGERESSE, la couche qui guette : de fins insectes rampent sur Shino toute la duree (duree 0 = fin)
ops[6] = function(ply)
    local duree = net.ReadFloat()
    if not ARK_ESSAIM or not IsValid(ply) then return end
    if ply.ArkAbuVengeance then ply.ArkAbuVengeance:Dissiper(0.6) ply.ArkAbuVengeance = nil end
    if duree <= 0 then return end
    local o = ply:GetPos()
    ply.ArkAbuVengeance = Borne(ARK_ESSAIM.Creer({ pos = o, ancre = ply, depart = o + HAUT * 30, grappes = 30, forme = "corps",
        clair = true, params = { corps = ply, epaisseur = 3, ramper = 1.4, echelle = 0.22 }, voile = 0, naissance = 0.5 }), duree, 0.6)
end

-- 5 : TORNADE DE KIKAICHU : une colonne tournoyante autour de Shino, un anneau plus large au ras du sol, le grondement
-- (duree 0 = fin : elle se defait). Un message de fin perdu ne la laisse pas tourner : tout est borne a sa duree.
local function FinTornade(ply, t)
    if not t or ply.ArkAbuTornade ~= t then return end
    ply.ArkAbuTornade = nil
    if t.son then t.son:FadeOut(0.8) end
    for _, es in ipairs(t.es) do es:Dissiper(0.7) end
end
ops[5] = function(ply)
    local duree, rayon = net.ReadFloat(), net.ReadFloat()
    if not IsValid(ply) then return end
    FinTornade(ply, ply.ArkAbuTornade)
    if duree <= 0 or not ARK_ESSAIM then return end
    local o = ply:GetPos()
    local col = ARK_ESSAIM.Creer({ pos = o, ancre = ply, depart = o + HAUT * 20, grappes = 120, forme = "colonne",
        params = { rayon = rayon * 0.8, hauteur = 230, rotation = 10, echelle = 0.55 }, voile = 0.35, naissance = 0.35, eclats = 0.5 })
    local anneau = ARK_ESSAIM.Creer({ pos = o, ancre = ply, depart = o + HAUT * 10, grappes = 60, forme = "nuage",
        params = { rayon = rayon, haut = 50, aplati = 0.25, sens = 1, echelle = 0.5 }, voile = 0.3, naissance = 0.3, eclats = 0.4 })
    local son = CreateSound(ply, SON_ESSAIM)
    if son then son:SetSoundLevel(80) son:PlayEx(0, 115) son:ChangeVolume(0.8, 0.5) end
    local t = { es = { Borne(col, duree + 1, 0.7), Borne(anneau, duree + 1, 0.7) }, son = son }
    ply.ArkAbuTornade = t
    timer.Simple(duree + 1.5, function() if IsValid(ply) then FinTornade(ply, t) elseif son then son:Stop() end end)
end

-- 7 : TORNADE DE KIKAICHU, un adversaire rejete : une gerbe d'insectes le suit un instant
ops[7] = function(ply)
    local cible = net.ReadEntity()
    if not ARK_ESSAIM or not IsValid(cible) then return end
    local c = cible:WorldSpaceCenter()
    local g = ARK_ESSAIM.Creer({ pos = c, ancre = cible, depart = c, grappes = 14, forme = "corps", clair = true,
        params = { corps = cible, epaisseur = 5, ramper = 2, echelle = 0.24 }, voile = 0, naissance = 0.03 })
    g:Dissiper(0.9)
end

net.Receive("ArkAburame_Effets", function()
    local op, ply = net.ReadUInt(4), net.ReadEntity()
    local f = ops[op]
    if f then f(ply) end
end)

