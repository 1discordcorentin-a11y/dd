-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_ohirume.lua
-- ═══════════════════════════════════════════════════════════════
--  SPHERES GRAVITATIONNELLES — l'affichage (sub_ohirume, client)
-- ═══════════════════════════════════════════════════════════════
--
-- Rien n'est une entite. Le serveur publie, par ARK_NV : ouvert (+ instant),
-- nombre de spheres, vol (+ debut, fin), generation (annulation). Et UN message
-- PVS par pouvoir : genre, porteur, numero de sphere, instant de depart,
-- duree de vol, arrivee, cible, point annexe.
--
-- Ici :
--  · les spheres presentes (1..compte) flottent dans le dos du porteur, sur
--    un ressort (omega, zeta) avec un balancement ; formation de vol en vol ;
--  · la sphere numero `compte` (la plus en arriere) part au pouvoir suivant :
--    son effet `orbe` passe au trajet, rien ne nait de nulle part ;
--  · une sphere qui revient rejoue sa naissance (formation + orbe + son) ;
--  · les effets et leurs points de controle suivent le document de l'auteur.
--
-- Cout : un Think qui sort tout de suite sans porteur actif ; au-dela de
-- `orbe_distance`, les spheres des AUTRES ne sont plus simulees ; au plus
-- `lumieres_max` lumieres de spheres ; coupe-circuit serveur
-- `ark_ohirume_lumieres 0`. Les boucles sonores (CreateSound) s'arretent sur
-- l'etat ARK_NV, et sur preuve locale (porteur mort ou invalide).

if not CLIENT then return end

ARK_OHIRUME = ARK_OHIRUME or {}
local O = ARK_OHIRUME
local NV = O.NV
local cvLumieres = GetConVar("ark_ohirume_lumieres")

-- Rechargement a chaud : l'ancien module rend tout ce qu'il tenait.
if O.ViderClient then O.ViderClient() end

local function I() return O.Config and O.Config() end

-- ── Outils (zero constructeur dans les chemins par image) ────────────────
local HAUT = Vector(0, 0, 1)
local sOrient = { Vector(), Vector(), Vector() }   -- avant, droite, haut
local sTmp, sTmp2, sEch, sVit = Vector(), Vector(), Vector(), Vector()

local function ease(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function easeInCubic(t) t = math.Clamp(t, 0, 1) return t * t * t end
local function easeOutBack(t, s)
    t = math.Clamp(t, 0, 1)
    local c1 = s or 1.70158
    local c3 = c1 + 1
    local u = t - 1
    return 1 + c3 * u * u * u + c1 * u * u
end

--- Pose un repere (droite = avant x haut) sur le point de controle `cp`.
local function Orienter(fx, cp, haut)
    local av, dr, ht = sOrient[1], sOrient[2], sOrient[3]
    ht:Set(haut); ht:Normalize()
    -- Un avant quelconque perpendiculaire au haut.
    if math.abs(ht.z) < 0.9 then av:SetUnpacked(0, 0, 1) else av:SetUnpacked(1, 0, 0) end
    local d = av:Dot(ht)
    av:SetUnpacked(av.x - ht.x * d, av.y - ht.y * d, av.z - ht.z * d); av:Normalize()
    dr:SetUnpacked(av.y * ht.z - av.z * ht.y, av.z * ht.x - av.x * ht.z, av.x * ht.y - av.y * ht.x)
    fx:SetControlPointOrientation(cp, av, dr, ht)
end
local function OrienterAvant(fx, cp, avant, haut)
    local av, dr, ht = sOrient[1], sOrient[2], sOrient[3]
    av:Set(avant); av:Normalize()
    ht:Set(haut)
    local d = ht:Dot(av)
    ht:SetUnpacked(ht.x - av.x * d, ht.y - av.y * d, ht.z - av.z * d)
    if ht:LengthSqr() < 0.01 then ht:SetUnpacked(0, 0, 1) end
    ht:Normalize()
    dr:SetUnpacked(av.y * ht.z - av.z * ht.y, av.z * ht.x - av.x * ht.z, av.x * ht.y - av.y * ht.x)
    fx:SetControlPointOrientation(cp, av, dr, ht)
end

local function Fx(nom, pos)
    if not nom then return nil end
    local fx = CreateParticleSystemNoEntity(nom, pos)
    return (fx and fx:IsValid()) and fx or nil
end
local function Arreter(fx) if fx and fx:IsValid() then fx:StopEmission() end end
local function Detruire(fx) if fx and fx:IsValid() then fx:StopEmissionAndDestroyImmediately() end end

--- Le sol sous un point, et sa normale (`haut` par defaut).
local function Sol(pos, cfg, out)
    local tr = util.TraceLine({ start = pos + HAUT * 8, endpos = pos - HAUT * (cfg.trace_sol or 420), mask = MASK_SOLID_BRUSHONLY })
    out:Set(tr.Hit and tr.HitPos or (pos - HAUT * (cfg.trace_sol or 420)))
    return tr.Hit and tr.HitNormal or HAUT
end

local function Son(def, pos, n)
    if not def then return end
    local chemin = n and string.format(def[1], n) or def[1]
    sound.Play(chemin, pos, def[3] or 85, 100, def[2] or 1)
end
local function Boucle(ent, def)
    if not IsValid(ent) or not def then return nil end
    local s = CreateSound(ent, def[1])
    if not s then return nil end
    s:SetSoundLevel(def[3] or 85)
    s:PlayEx(def[2] or 1, 100)
    return s
end
local function Couper(s) if s then s:Stop() end end

local function Secouer(def, pos)
    if def then util.ScreenShake(pos, def[1], 30, def[2], def[3]) end
end

-- Lumieres passageres (eveil, detonation).
local eclairs = {}
local function Eclair(def, pos, duree)
    if not def then return end
    eclairs[#eclairs + 1] = { pos = Vector(pos), def = def, debut = CurTime(), duree = duree or def[6] or 0.35 }
end

-- ── L'ETAT PAR PORTEUR ───────────────────────────────────────────────────
local porteurs = {}   -- [ply] = C
O.Porteurs = porteurs

local function NouveauSlot()
    return { pos = Vector(), vit = Vector(), repos = Vector(), echelle = 0, fx = nil,
        naitA = nil, croitA = nil, son = nil, parti = nil, partante = nil, phase = math.random() * 6.28 }
end

local function Porteur(ply)
    local C = porteurs[ply]
    if not C then
        C = { slots = {}, trajets = {}, ouvert = false, compte = 0, gen = ply:GetNWInt(NV.GEN, 0),
              suivis = {}, temporaires = {}, fait = {} }
        for i = 1, 4 do C.slots[i] = NouveauSlot() end
        porteurs[ply] = C
    end
    return C
end

--- Une sphere qui se dissout : echelle vers 0 puis destruction de son orbe.
local function Dissoudre(C, fx, pos, echelle, duree, avecEffet, cfg)
    if not fx then return end
    C.temporaires[#C.temporaires + 1] = { fx = fx, pos = Vector(pos), e0 = echelle or 1, debut = CurTime(),
        duree = duree or 0.3, orbe = true }
    if avecEffet and cfg then
        Fx(cfg.fx.dissipation, pos)
        Son(cfg.sons.dissipation, pos)
    end
end

local function ToutCouperTrajet(T)
    Arreter(T.lien); T.lien = nil
    Arreter(T.emprise); T.emprise = nil
    Couper(T.boucle); T.boucle = nil
    Detruire(T.fx); T.fx = nil
    if T.ecrasement then Arreter(T.ecrasement); T.ecrasement = nil end
end

local function Liberer(ply, C)
    for i = 1, #C.slots do Detruire(C.slots[i].fx); C.slots[i].fx = nil end
    for _, T in ipairs(C.trajets) do ToutCouperTrajet(T) end
    C.trajets = {}
    Couper(C.bourdon); C.bourdon = nil
    Couper(C.volBoucle); C.volBoucle = nil
    Arreter(C.volFx); C.volFx = nil
    for _, s in ipairs(C.suivis) do Arreter(s.fx) end
    C.suivis = {}
    -- Les orbes en train de se dissoudre partent avec lui ; les traces au sol
    -- (detonation, cratere) finissent leur vie seules : StopEmission.
    for _, t in ipairs(C.temporaires) do
        if t.orbe then Detruire(t.fx) else Arreter(t.fx) end
    end
    C.temporaires = {}
    porteurs[ply] = nil
end

function O.ViderClient()
    for ply, C in pairs(porteurs) do Liberer(ply, C) end
end

-- ── LA PLACE DE REPOS (repere du porteur, sans constructeur) ─────────────
local function PlaceRepos(ply, C, i, cfg, out)
    local places = C.enVol and cfg.places_vol or cfg.places
    -- Le porteur voit ses spheres sur ses flancs, hors de l'axe de sa camera.
    if ply == LocalPlayer() and cfg.places_porteur then places = cfg.places_porteur end
    local p = places[i] or places[1]
    local yaw = math.rad(ply:EyeAngles().y)
    local cy, sy = math.cos(yaw), math.sin(yaw)
    local base = ply:GetPos()
    local t = CurTime()
    local s = C.slots[i]
    local bal = math.sin(t * cfg.balancement_vitesse + s.phase) * cfg.balancement_u
    -- avant = (cy, sy), droite = (sy, -cy) : place = avant*a - droite*g + haut*h.
    out:SetUnpacked(base.x + cy * p[1] - sy * p[2], base.y + sy * p[1] + cy * p[2],
        base.z + p[3] + bal)
end

-- ── L'ORBE : points de controle a chaque image ───────────────────────────
local function PoserOrbe(fx, pos, echelle, vitesse, phase, cfg)
    if not fx or not fx:IsValid() then return end
    fx:SetControlPoint(0, pos)
    local t = CurTime()
    for cp = 1, 2 do
        local r = cp == 1 and cfg.anneau_a or cfg.anneau_b
        local incl = math.rad(r[1] + r[2] * math.sin(t * 0.7 + phase + cp))
        local az = r[3] * t + phase * cp
        sTmp:SetUnpacked(math.sin(incl) * math.cos(az), math.sin(incl) * math.sin(az), math.cos(incl))
        Orienter(fx, cp, sTmp)
    end
    sEch:SetUnpacked(echelle, echelle, echelle)
    fx:SetControlPoint(3, sEch)
    sVit:SetUnpacked(math.Clamp(vitesse / (cfg.orbe_vitesse_trainee or 1100), 0, 1), 0, 0)
    fx:SetControlPoint(4, sVit)
end

-- ── NAISSANCE ────────────────────────────────────────────────────────────
local function Naitre(ply, C, i, cfg, avecEffets)
    local s = C.slots[i]
    PlaceRepos(ply, C, i, cfg, s.repos)
    -- A ~46 u du torse, du cote de sa place.
    local centre = ply:WorldSpaceCenter()
    sTmp:Set(s.repos); sTmp:Sub(centre); sTmp:Normalize(); sTmp:Mul(cfg.naissance_distance); sTmp:Add(centre)
    s.pos:Set(sTmp); s.vit:SetUnpacked(0, 0, 0)
    s.fx = Fx(cfg.fx.orbe, s.pos)
    s.echelle = 0
    local now = CurTime()
    s.croitA = now + (avecEffets and cfg.naissance_croissance_delai or 0)
    if avecEffets then
        Fx(cfg.fx.formation, s.pos)
        s.son = now + cfg.naissance_son
    else
        s.son = nil
    end
end

-- ── LES TRAJETS (pouvoirs) ───────────────────────────────────────────────
local GENRE = O.GENRE
local function DemarrerTrajet(ply, C, genre, slot, t0, duree, arrivee, cible, extra, cfg)
    local s = C.slots[slot]
    local T = { genre = genre, slot = slot, t0 = t0, T = duree, arrivee = Vector(arrivee), cible = cible,
        extra = Vector(extra), depart = Vector(), pos = Vector(), dir = Vector(), haut = Vector(),
        cote = Vector(), echelle = 1, fait = {} }
    if s.fx then
        T.fx, s.fx = s.fx, nil
        T.depart:Set(s.pos)
        T.echelle = math.max(0.01, s.echelle)
    else
        PlaceRepos(ply, C, slot, cfg, T.depart)
        T.fx = Fx(cfg.fx.orbe, T.depart)
    end
    s.parti = CurTime() + 1
    s.partante = nil
    T.pos:Set(T.depart)
    T.dir:Set(T.arrivee); T.dir:Sub(T.depart)
    local dist = T.dir:Length()
    T.dist = dist
    T.dir:Normalize()
    -- Fleche : 10 % vers le haut, 7 % sur le cote.
    T.cote:SetUnpacked(T.dir.y, -T.dir.x, 0)
    if T.cote:LengthSqr() < 0.01 then T.cote:SetUnpacked(1, 0, 0) end
    T.cote:Normalize()
    C.trajets[#C.trajets + 1] = T
    return T
end

--- Position sur la courbe : recul d'anticipation, puis vol lourd-rapide-freine.
local function PositionTrajet(T, now, cfg, out)
    local u = now - T.t0
    if u < 0 then out:Set(T.depart) return 0 end
    if u < cfg.anticipation then
        local k = ease(u / cfg.anticipation)
        out:SetUnpacked(T.depart.x - T.dir.x * cfg.anticipation_recul * k,
            T.depart.y - T.dir.y * cfg.anticipation_recul * k, T.depart.z - T.dir.z * cfg.anticipation_recul * k)
        return 0
    end
    local k = math.Clamp((u - cfg.anticipation) / math.max(0.01, T.T), 0, 1)
    local e = k * k * k * (k * (k * 6 - 15) + 10)          -- depart lourd, freinage
    local arc = math.sin(math.pi * e)
    local h, c = T.dist * cfg.fleche_haut * arc, T.dist * cfg.fleche_cote * arc
    out:SetUnpacked(T.depart.x + (T.arrivee.x - T.depart.x) * e + T.cote.x * c,
        T.depart.y + (T.arrivee.y - T.depart.y) * e + T.cote.y * c,
        T.depart.z + (T.arrivee.z - T.depart.z) * e + h)
    return k
end

local function UneFois(T, cle) if T.fait[cle] then return false end T.fait[cle] = true return true end

--- Avance un trajet. Rend vrai quand il est fini.
local function AvancerTrajet(ply, C, T, now, cfg)
    local u = now - T.t0
    local arrive = T.t0 + cfg.anticipation + T.T
    if u >= cfg.anticipation and UneFois(T, "depart") then
        local fx = Fx(cfg.fx.depart, T.pos)
        if fx then fx:SetControlPoint(0, T.pos); Orienter(fx, 1, T.dir) end
        Son(cfg.sons.lancer, T.pos, math.random(1, 2))
    end
    local vol = PositionTrajet(T, now, cfg, T.pos)
    local a = now - arrive        -- temps depuis l'arrivee
    local e, v = T.echelle, (vol > 0 and vol < 1) and (T.dist / math.max(0.01, T.T)) or 0

    if T.genre == GENRE.lancer then
        if a >= 0 then
            T.pos:Set(T.arrivee)
            if a < cfg.survol then
                T.pos.z = T.pos.z + math.sin(now * 90) * 1.5
            elseif a < cfg.survol + cfg.implosion then
                if UneFois(T, "implosion") then
                    local fx = Fx(cfg.fx.implosion, T.pos)
                    if fx then fx:SetControlPoint(0, T.pos); local n = Sol(T.pos, cfg, sTmp2); fx:SetControlPoint(1, sTmp2); Orienter(fx, 1, n) end
                    Son(cfg.sons.implosion, T.pos)
                end
                e = 1 - 0.5 * easeInCubic((a - cfg.survol) / cfg.implosion)
            elseif a < cfg.survol + cfg.implosion + cfg.suspension then
                e = 0.5
            else
                local d = a - (cfg.survol + cfg.implosion + cfg.suspension)
                if UneFois(T, "detonation") then
                    local fx = Fx(cfg.fx.detonation, T.pos)
                    if fx then
                        fx:SetControlPoint(0, T.pos)
                        local n = Sol(T.pos, cfg, sTmp2); fx:SetControlPoint(1, sTmp2); Orienter(fx, 1, n)
                        for cp = 4, 7 do
                            local incl, az = math.rad(math.Rand(15, 80)), math.Rand(0, 6.28)
                            fx:SetControlPoint(cp, T.pos)
                            sTmp:SetUnpacked(math.sin(incl) * math.cos(az), math.sin(incl) * math.sin(az), math.cos(incl))
                            Orienter(fx, cp, sTmp)
                        end
                        C.temporaires[#C.temporaires + 1] = { fx = fx, debut = now, duree = cfg.traces_vie }
                    end
                    Son(cfg.sons.detonation, T.pos)
                    Secouer(cfg.secousses.detonation, T.pos)
                    Eclair(cfg.lumiere_detonation, T.pos)
                    if IsValid(T.cible) and T.cible:GetPos():Distance(T.arrivee) <= cfg.lancer_rayon then
                        local fi = Fx(cfg.fx.impact, T.cible:WorldSpaceCenter())
                        if fi then sTmp:Set(T.cible:WorldSpaceCenter()); sTmp:Sub(T.pos); OrienterAvant(fi, 1, sTmp, HAUT) end
                        Son(cfg.sons.impact, T.cible:WorldSpaceCenter(), math.random(1, 2))
                    end
                end
                if d < cfg.detonation_rebond then e = 0.5 + 0.3 * ease(d / cfg.detonation_rebond)
                elseif d < cfg.detonation_rebond + cfg.detonation_effondrement then
                    e = 0.8 * (1 - ease((d - cfg.detonation_rebond) / cfg.detonation_effondrement))
                else
                    Detruire(T.fx); T.fx = nil
                    if d >= cfg.dissipation_son then Son(cfg.sons.dissipation, T.pos) return true end
                end
            end
        end

    elseif T.genre == GENRE.attraction then
        local duree = cfg.attraction_duree
        if a >= 0 then
            T.pos:Set(T.arrivee)
            local c = T.cible
            if a < duree and IsValid(c) then
                local torse = c:WorldSpaceCenter()
                if UneFois(T, "tirage") then
                    T.lien = Fx(cfg.fx.attraction, torse)
                    T.emprise = Fx(cfg.fx.emprise, torse)
                    T.boucle = Boucle(c, cfg.sons.attraction)
                end
                if T.lien and T.lien:IsValid() then T.lien:SetControlPoint(0, torse); T.lien:SetControlPoint(1, T.pos) end
                if T.emprise and T.emprise:IsValid() then
                    T.emprise:SetControlPoint(0, torse)
                    local n = Sol(c:GetPos(), cfg, sTmp2); T.emprise:SetControlPoint(1, sTmp2); Orienter(T.emprise, 1, n)
                    T.emprise:SetControlPoint(2, T.pos)
                end
            elseif UneFois(T, "fin") then
                Arreter(T.lien); T.lien = nil
                Arreter(T.emprise); T.emprise = nil
                Couper(T.boucle); T.boucle = nil
                if IsValid(c) then
                    Fx(cfg.fx.impact, c:WorldSpaceCenter())
                    Son(cfg.sons.impact, c:WorldSpaceCenter(), math.random(1, 2))
                end
                Dissoudre(C, T.fx, T.pos, e, cfg.dissipation_duree, true, cfg); T.fx = nil
                return true
            end
        end

    elseif T.genre == GENRE.ecrasement then
        local pression = cfg.ecrasement_duree
        local impact = cfg.ecrasement_charge + cfg.ecrasement_plongee
        if a >= 0 then
            T.pos:Set(T.arrivee)
            if a < cfg.ecrasement_charge then
                local k = ease(a / cfg.ecrasement_charge)
                T.pos.z = T.pos.z + cfg.ecrasement_montee * k
                e = 1 + (cfg.ecrasement_echelle - 1) * k
            elseif a < impact then
                local k = ease((a - cfg.ecrasement_charge) / cfg.ecrasement_plongee)
                T.pos.z = T.pos.z + cfg.ecrasement_montee - cfg.ecrasement_chute_haut * k
                e = cfg.ecrasement_echelle
            elseif a < impact + pression then
                T.pos.z = T.pos.z + cfg.ecrasement_montee - cfg.ecrasement_chute_haut
                e = cfg.ecrasement_echelle
                if UneFois(T, "impact") then
                    T.ecrasement = Fx(cfg.fx.ecrasement, T.extra)
                    if T.ecrasement then T.ecrasement:SetControlPoint(0, T.extra); Orienter(T.ecrasement, 0, HAUT) end
                    Son(cfg.sons.ecrasement_long, T.extra)
                    T.boucle = Boucle(IsValid(T.cible) and T.cible or ply, cfg.sons.ecrasement_boucle)
                    Secouer(cfg.secousses.ecrasement, T.extra)
                    if IsValid(T.cible) then T.emprise = Fx(cfg.fx.emprise, T.cible:WorldSpaceCenter()) end
                    T.prochainPulse = now + cfg.ecrasement_pulse
                end
                if T.ecrasement and T.ecrasement:IsValid() then T.ecrasement:SetControlPoint(1, T.pos) end
                if T.emprise and T.emprise:IsValid() and IsValid(T.cible) then
                    T.emprise:SetControlPoint(0, T.cible:WorldSpaceCenter())
                    T.emprise:SetControlPoint(1, T.extra); Orienter(T.emprise, 1, HAUT)
                    T.emprise:SetControlPoint(2, T.extra)
                end
                if T.prochainPulse and now >= T.prochainPulse then
                    T.prochainPulse = T.prochainPulse + cfg.ecrasement_pulse
                    Son(cfg.sons.ecrasement_long, T.extra)
                end
            elseif a < impact + pression + cfg.ecrasement_chute then
                local k = ease((a - impact - pression) / cfg.ecrasement_chute)
                local z0 = T.arrivee.z + cfg.ecrasement_montee - cfg.ecrasement_chute_haut
                T.pos.z = z0 + (T.extra.z - z0) * k
                e = cfg.ecrasement_echelle
            else
                if UneFois(T, "chute") then
                    T.pos:Set(T.extra)
                    Son(cfg.sons.ecrasement_impact, T.extra)
                    Secouer(cfg.secousses.chute, T.extra)
                    -- Le cratere vit sa vie : StopEmission, jamais une destruction.
                    Arreter(T.ecrasement); T.ecrasement = nil
                    Arreter(T.emprise); T.emprise = nil
                    Couper(T.boucle); T.boucle = nil
                    if IsValid(T.cible) then Fx(cfg.fx.impact, T.cible:WorldSpaceCenter()) end
                    Dissoudre(C, T.fx, T.extra, cfg.ecrasement_echelle, cfg.ecrasement_fin, false, cfg); T.fx = nil
                end
                return true
            end
        end

    elseif T.genre == GENRE.repulsion then
        if a >= 0 then
            T.pos:Set(T.arrivee)
            if UneFois(T, "inspiration") then Son(cfg.sons.repulsion, T.pos) end
            if a < cfg.repulsion_contraction then
                e = 1 - 0.2 * ease(a / cfg.repulsion_contraction)
            else
                local d = a - cfg.repulsion_contraction
                if UneFois(T, "eclat") then
                    local fx = Fx(cfg.fx.repulsion, T.pos)
                    if fx then fx:SetControlPoint(0, T.pos); local n = Sol(T.pos, cfg, sTmp2); fx:SetControlPoint(1, sTmp2); Orienter(fx, 1, n) end
                    Secouer(cfg.secousses.repulsion, T.pos)
                    if IsValid(T.cible) then
                        local fi = Fx(cfg.fx.impact, T.cible:WorldSpaceCenter())
                        if fi then sTmp:Set(T.cible:WorldSpaceCenter()); sTmp:Sub(T.pos); OrienterAvant(fi, 1, sTmp, HAUT) end
                        Son(cfg.sons.impact, T.cible:WorldSpaceCenter(), math.random(1, 2))
                    end
                end
                if d < cfg.repulsion_gonfle then e = 0.8 + 0.7 * ease(d / cfg.repulsion_gonfle)
                elseif d < cfg.repulsion_gonfle + cfg.repulsion_disperse then
                    e = 1.5 * (1 - ease((d - cfg.repulsion_gonfle) / cfg.repulsion_disperse))
                else
                    Detruire(T.fx); T.fx = nil
                    return true
                end
            end
        end

    elseif T.genre == GENRE.deviation then
        -- Garde : la sphere attend devant le porteur TOUTE la fenetre (elle
        -- partait au bout d'une seconde, la garde du serveur durait encore) ;
        -- chaque projectile devie la fait tressaillir (message `contact`), la
        -- fin de garde la dissout (`garde_vide`, ou la fenetre ecoulee).
        if T.vide or now > T.t0 + (T.fenetre or T.T) + 0.2 then
            Dissoudre(C, T.fx, T.pos, e, cfg.deviation_dissipe, true, cfg); T.fx = nil
            return true
        end
        if T.contact then
            local d = now - T.contact
            if d < cfg.deviation_encaisse then e = e * (1 + 0.35 * (1 - ease(d / cfg.deviation_encaisse))) end
        end
    end

    T.echelleAff = e
    PoserOrbe(T.fx, T.pos, e, v, 0, cfg)
    return false
end

-- ── MESSAGES ─────────────────────────────────────────────────────────────
net.Receive(O.NET, function()
    local genre = net.ReadUInt(3)
    local ply = net.ReadEntity()
    local slot = net.ReadUInt(3)
    local t0 = net.ReadFloat()
    local duree = net.ReadFloat()
    local arrivee = net.ReadVector()
    local cible = net.ReadEntity()
    local extra = net.ReadVector()
    local cfg = I()
    if not cfg or not IsValid(ply) then return end
    -- Trop loin pour etre vu : aucun effet (le serveur, lui, applique tout).
    if ply ~= LocalPlayer() and ply:GetPos():DistToSqr(EyePos()) > ((cfg.orbe_distance or 1500) * 1.5) ^ 2 then return end
    local C = Porteur(ply)
    if genre == GENRE.contact or genre == GENRE.garde_vide then
        for _, T in ipairs(C.trajets) do
            if T.genre == GENRE.deviation and not T.vide then
                if genre == GENRE.contact then
                    T.contact = CurTime()
                    local fx = Fx(cfg.fx.deviation, arrivee)
                    if fx then fx:SetControlPoint(0, arrivee); fx:SetControlPoint(1, arrivee); OrienterAvant(fx, 1, extra, HAUT) end
                    Son(cfg.sons.deviation, arrivee)
                    Secouer(cfg.secousses.deviation, arrivee)
                else
                    T.vide = true
                end
                break
            end
        end
        return
    end
    if genre == GENRE.deviation then
        -- Vers la garde en 0,3 s : le temps de vol envoye est la fenetre.
        local T = DemarrerTrajet(ply, C, genre, slot, t0, 0.3, arrivee, cible, extra, cfg)
        T.T, T.fenetre = 0.3, duree
        return
    end
    DemarrerTrajet(ply, C, genre, slot, t0, duree, arrivee, cible, extra, cfg)
end)

-- LES ANIMATIONS SONT-ELLES CHEZ CE JOUEUR ? Elles vivent dans un seul fichier
-- (models/player/wiltos/anim_extension_mod15.mdl, article 3788443911). Le
-- serveur les a ; un client reste avec une copie perimee de l'article tant que
-- Steam ne l'a pas remise a jour, et ne voit alors AUCUNE animation des
-- spheres, ni sur lui ni sur ses victimes. On le dit une fois, dans le chat.
local MOD15 = "models/player/wiltos/anim_extension_mod15.mdl"
local SEQ_TEMOINS = { "ohirume_lancer", "ohirume_vol", "ohirume_victime_ecrasee_debut" }
function O.ControlerAnims(ply, bavard)
    if not IsValid(ply) then return true end
    local trouvees = 0
    for _, n in ipairs(SEQ_TEMOINS) do
        local id = ply:LookupSequence(n)
        if id and id > 0 then trouvees = trouvees + 1 end
    end
    local taille = file.Exists(MOD15, "GAME") and file.Size(MOD15, "GAME") or -1
    local ok = trouvees == #SEQ_TEMOINS
    if bavard or not ok then
        print(string.format("[Ohirume] animations : %d/%d sur %s (%s) | %s = %d octets (bon : 141096)",
            trouvees, #SEQ_TEMOINS, ply:Nick(), ply:GetModel() or "?", MOD15, taille))
        -- Un fichier pose en dur dans garrysmod/ (dossier du jeu, telechargements
        -- d'un autre serveur, addon local) passe DEVANT le Workshop.
        if ply == LocalPlayer() then
            for _, chemin in ipairs({ "MOD", "DOWNLOAD", "WORKSHOP" }) do
                if file.Exists(MOD15, chemin) then
                    print(string.format("[Ohirume]   present dans %s : %d octets", chemin, file.Size(MOD15, chemin)))
                end
            end
        end
    end
    return ok, taille
end
local dejaDit = false
function O.PrevenirAnims()
    if dejaDit then return end
    local ok, taille = O.ControlerAnims(LocalPlayer(), false)
    if ok then return end
    dejaDit = true
    chat.AddText(Color(226, 84, 84), "[Sphères] ", Color(232, 238, 246),
        taille < 0 and "Les animations des sphères ne sont pas installées chez toi."
            or "Ta copie des animations des sphères est périmée.",
        Color(146, 160, 181), " Quitte le jeu, laisse Steam mettre à jour l'addon d'animations Arkaïa, puis reviens.")
end
concommand.Add("ark_ohirume_anims", function()
    O.ControlerAnims(LocalPlayer(), true)
    local tr = LocalPlayer():GetEyeTrace()
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() then O.ControlerAnims(tr.Entity, true) end
end)

-- ── LUMIERES DE SPHERES (au plus N, les plus proches de l'oeil) ──────────
local candidats, nCand = {}, 0
for i = 1, 32 do candidats[i] = { pos = Vector(), e = 0, d = 0 } end
local function Candidat(pos, e, oeil)
    if nCand >= #candidats then return end
    nCand = nCand + 1
    local c = candidats[nCand]
    c.pos:Set(pos); c.e = e; c.d = pos:DistToSqr(oeil)
end

-- ── L'IMAGE ──────────────────────────────────────────────────────────────
local function Actif(ply) return ply:GetNWBool(NV.OUVERT, false) or ply:GetNWBool(NV.VOL, false) end

ARK_FxScan = ARK_FxScan or {}
ARK_FxScan._pending = ARK_FxScan._pending or {}
if not ARK_FxScan.RegisterCustom then
    ARK_FxScan.RegisterCustom = function(...) table.insert(ARK_FxScan._pending, { kind = "custom", args = { ... } }) end
end
local scan = {}
ARK_FxScan.RegisterCustom(Actif, scan, function(ply) Porteur(ply) end, nil)

local function MettreAJour(ply, C, cfg, now, oeil, loin)
    -- Annulation (mort, deconnexion, changement de personnage) : la generation change.
    local gen = ply:GetNWInt(NV.GEN, 0)
    if gen ~= C.gen then
        C.gen = gen
        for _, T in ipairs(C.trajets) do ToutCouperTrajet(T) end
        C.trajets = {}
    end
    local vivant = ply:Alive()
    local ouvert = vivant and ply:GetNWBool(NV.OUVERT, false)
    local compte = math.Clamp(ply:GetNWInt(NV.SPHERES, 0), 0, 4)
    local tOuvert = ply:GetNWFloat(NV.OUVERT_T, 0)
    C.enVol = vivant and ply:GetNWBool(NV.VOL, false)

    -- Ouverture : naissances en cascade apres l'eveil ; fermeture : dissolution.
    if ouvert and not C.ouvert then
        local recent = now - tOuvert < (cfg.naissance_debut + 1)
        for i = 1, compte do
            local s = C.slots[i]
            s.naitA = recent and (tOuvert + cfg.naissance_debut + (i - 1) * cfg.naissance_pas) or now
            s.avecEffets = recent
        end
        if recent and UneFois(C, "eveil" .. tOuvert) then
            C.eveilA = tOuvert
        end
    elseif not ouvert and C.ouvert then
        for i = 1, 4 do
            local s = C.slots[i]
            if s.fx then Dissoudre(C, s.fx, s.pos, s.echelle, 0.25, false, cfg); s.fx = nil end
            s.naitA = nil
        end
    end
    C.ouvert = ouvert

    -- Eveil : son au depart, effet aux yeux a +0,22, eclair rouge.
    if C.eveilA and not loin then
        if not C.fait["son" .. C.eveilA] then
            C.fait["son" .. C.eveilA] = true
            Son(cfg.sons.eveil, ply:EyePos())
        end
        if now >= C.eveilA + cfg.eveil_effet and not C.fait["fx" .. C.eveilA] then
            C.fait["fx" .. C.eveilA] = true
            local fx = Fx(cfg.fx.eveil, ply:EyePos())
            if fx then C.suivis[#C.suivis + 1] = { fx = fx, fin = now + 1, genre = "eveil" } end
            Eclair(cfg.lumiere_yeux, ply:EyePos(), cfg.eveil_flash)
        end
        if now > C.eveilA + 2 then C.eveilA = nil end
    end

    for i = 1, 4 do
        local s = C.slots[i]
        local voulu = ouvert and i <= compte
        if s.parti and (i > compte or now > s.parti) then s.parti = nil end
        if voulu and not s.fx and not s.parti and not loin then
            if not s.naitA then s.naitA, s.avecEffets = now, true end   -- une sphere revient
            if now >= s.naitA then Naitre(ply, C, i, cfg, s.avecEffets); s.naitA = nil end
        elseif not voulu and s.fx and not s.partante then
            -- Le compte a baisse avant le message : on attend le pouvoir un instant.
            s.partante = now + 0.8
        end
        if s.partante and now >= s.partante then
            Dissoudre(C, s.fx, s.pos, s.echelle, cfg.dissipation_duree, true, cfg); s.fx = nil; s.partante = nil
        end
        if voulu and s.fx and loin then Detruire(s.fx); s.fx = nil end
        if s.fx and s.son and now >= s.son then
            s.son = nil
            Son(cfg.sons.formation, s.pos, i)
        end
        -- Ressort vers la place de repos.
        if s.fx then
            PlaceRepos(ply, C, i, cfg, s.repos)
            local w = C.enVol and cfg.ressort_w_vol or cfg.ressort_w
            local z = cfg.ressort_z
            local dt = math.min(FrameTime(), 0.05)
            s.vit:SetUnpacked(
                s.vit.x + (w * w * (s.repos.x - s.pos.x) - 2 * z * w * s.vit.x) * dt,
                s.vit.y + (w * w * (s.repos.y - s.pos.y) - 2 * z * w * s.vit.y) * dt,
                s.vit.z + (w * w * (s.repos.z - s.pos.z) - 2 * z * w * s.vit.z) * dt)
            s.pos:SetUnpacked(s.pos.x + s.vit.x * dt, s.pos.y + s.vit.y * dt, s.pos.z + s.vit.z * dt)
            -- Croissance : 0 -> ~1,1 -> 1.
            if s.croitA then
                local k = (now - s.croitA) / cfg.naissance_croissance
                if k < 0 then s.echelle = 0
                elseif k < 1 then s.echelle = easeOutBack(k, (cfg.naissance_depassement - 1) * 17)
                else s.echelle, s.croitA = 1, nil end
            end
            local ech = s.echelle * (ply == LocalPlayer() and (cfg.echelle_porteur or 1) or 1)
            PoserOrbe(s.fx, s.pos, ech, s.vit:Length(), s.phase, cfg)
            Candidat(s.pos, ech, oeil)
        end
    end

    -- Bourdon tant qu'au moins une sphere est la.
    local present = false
    for i = 1, 4 do if C.slots[i].fx then present = true break end end
    if present and vivant and not C.bourdon then C.bourdon = Boucle(ply, cfg.sons.bourdon)
    elseif (not present or not vivant) and C.bourdon then Couper(C.bourdon); C.bourdon = nil end

    -- Vol : effet, boucle, decollage et atterrissage.
    if C.enVol then
        if not C.volFx and not loin then
            C.volFx = Fx(cfg.fx.vol, ply:GetPos())
            Son(cfg.sons.vol_decollage, ply:GetPos())
            C.volBoucle = Boucle(ply, cfg.sons.vol_boucle)
        end
        if C.volFx and C.volFx:IsValid() then
            sTmp:Set(ply:GetPos()); sTmp.z = sTmp.z + 40
            C.volFx:SetControlPoint(0, sTmp)
            local n = Sol(ply:GetPos(), cfg, sTmp2); C.volFx:SetControlPoint(1, sTmp2); Orienter(C.volFx, 1, n)
            sVit:SetUnpacked(math.Clamp(ply:GetVelocity():Length2D() / cfg.vol_vitesse_rapide, 0, 1), 0, 0)
            C.volFx:SetControlPoint(4, sVit)
        end
        local fin = ply:GetNWFloat(NV.VOL_FIN, 0)
        if fin > 0 and C.volFin ~= fin then
            C.volFin = fin
            Son(cfg.sons.vol_atterrissage, ply:GetPos())
        end
    elseif C.volFx or C.volBoucle then
        Arreter(C.volFx); C.volFx = nil
        Couper(C.volBoucle); C.volBoucle = nil
        C.volFin = nil
    end

    -- Trajets en cours.
    local i = 1
    while C.trajets[i] do
        local T = C.trajets[i]
        if AvancerTrajet(ply, C, T, now, cfg) then
            ToutCouperTrajet(T)
            table.remove(C.trajets, i)
        else
            if T.fx then Candidat(T.pos, T.echelleAff or 1, oeil) end
            i = i + 1
        end
    end

    -- Effets suivis (eveil aux yeux).
    local k = 1
    while C.suivis[k] do
        local s = C.suivis[k]
        if now >= s.fin or not s.fx:IsValid() then
            table.remove(C.suivis, k)
        else
            s.fx:SetControlPoint(0, ply:EyePos())
            sTmp:Set(ply:WorldSpaceCenter()); sTmp.z = sTmp.z + 8
            s.fx:SetControlPoint(1, sTmp)
            local n = Sol(ply:GetPos(), cfg, sTmp2); s.fx:SetControlPoint(2, sTmp2); Orienter(s.fx, 2, n)
            k = k + 1
        end
    end
end

local function AvancerTemporaires(C, now)
    local k = 1
    while C.temporaires[k] do
        local t = C.temporaires[k]
        local u = (now - t.debut) / t.duree
        if t.orbe then
            if u >= 1 or not t.fx:IsValid() then
                Detruire(t.fx)
                table.remove(C.temporaires, k)
            else
                sEch:SetUnpacked(t.e0 * (1 - u), t.e0 * (1 - u), t.e0 * (1 - u))
                t.fx:SetControlPoint(0, t.pos)
                t.fx:SetControlPoint(3, sEch)
                k = k + 1
            end
        elseif u >= 1 then
            Arreter(t.fx)
            table.remove(C.temporaires, k)
        else
            k = k + 1
        end
    end
end

hook.Add("Think", "ARK_Ohirume_Affichage", function()
    if next(porteurs) == nil and next(scan) == nil then return end
    local cfg = I()
    if not cfg then return end
    local now = CurTime()
    local lp = LocalPlayer()
    local oeil = EyePos()
    local loinMax = (cfg.orbe_distance or 1500) ^ 2
    nCand = 0
    for ply in pairs(scan) do
        if not porteurs[ply] then
            Porteur(ply)
            if ply == lp then O.PrevenirAnims() end
        end
    end
    for ply, C in pairs(porteurs) do
        if not IsValid(ply) then
            Liberer(ply, C)
        else
            local loin = ply ~= lp and ply:GetPos():DistToSqr(oeil) > loinMax
            MettreAJour(ply, C, cfg, now, oeil, loin)
            AvancerTemporaires(C, now)
            if not scan[ply] and #C.trajets == 0 and #C.temporaires == 0 and #C.suivis == 0
                and not C.bourdon and not C.volFx then
                Liberer(ply, C)
            end
        end
    end

    -- Lumieres : les N plus proches, et le coupe-circuit serveur.
    local max = cfg.lumieres_max or 4
    if (not cvLumieres or cvLumieres:GetBool()) and nCand > 0 then
        local L = cfg.lumiere_sphere
        for n = 1, math.min(max, nCand) do
            local best, bi = math.huge, nil
            for j = 1, nCand do
                local c = candidats[j]
                if c.d < best and c.e > 0 then best, bi = c.d, j end
            end
            if not bi then break end
            local c = candidats[bi]
            c.d = math.huge
            local dl = DynamicLight(0x0A4E00 + n)
            if dl then
                dl.pos = c.pos; dl.r, dl.g, dl.b = L[1], L[2], L[3]
                dl.brightness = L[5] * math.Clamp(c.e, 0, 2); dl.size = L[4] * math.Clamp(c.e, 0, 2)
                dl.decay = 1000; dl.dietime = now + 0.1
            end
        end
    end
    -- Eclairs (yeux, detonation).
    local k = 1
    while eclairs[k] do
        local e = eclairs[k]
        local u = (now - e.debut) / e.duree
        if u >= 1 then table.remove(eclairs, k) else
            local dl = DynamicLight(0x0A4E10 + k)
            if dl then
                dl.pos = e.pos; dl.r, dl.g, dl.b = e.def[1], e.def[2], e.def[3]
                dl.brightness = e.def[5] * (1 - u); dl.size = e.def[4]; dl.decay = 1000; dl.dietime = now + 0.1
            end
            k = k + 1
        end
    end
end)

hook.Add("EntityRemoved", "ARK_Ohirume_Retire", function(ent)
    local C = porteurs[ent]
    if C then Liberer(ent, C) end
end)

