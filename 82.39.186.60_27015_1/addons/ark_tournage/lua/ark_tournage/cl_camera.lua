-- oink.industries
-- lua source: addons/ark_tournage/lua/ark_tournage/cl_camera.lua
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

-- ArkCam : la camera de tournage. Trois modes (libre, suivre, orbite), les plans
-- sauvegardes et le travelling. Le personnage reste sur place : la commande envoyee au
-- serveur est videe, la souris ne tourne plus sa visee.
--
-- LA VUE GAGNE TOUJOURS. Il y a ~53 hooks CalcView dans le depot, et le module de hooks du
-- serveur IGNORE les priorites (-32768) : quand deux CalcView rendent une vue, c'est l'ordre
-- de la table qui decide, et il change d'un client a l'autre (cl_hyuga_byakugan.lua:1048).
-- Une forme, le Byakugan ou une technique a camera passerait donc parfois devant. Pendant
-- que la camera de tournage est active, et seulement la, `hook.Call` est enveloppe : un
-- appel « CalcView » pour le joueur local rend notre vue avant d'interroger qui que ce
-- soit. L'enveloppe est retiree a la sortie (et ne fait rien si quelqu'un l'a re-enveloppee
-- entre-temps : elle laisse alors passer). La camera d'Arkaia est aussi prevenue
-- (ARK_CAM_CEDE) pour qu'elle ne fige pas la visee.
--
-- RIEN D'ALLOUE PAR IMAGE dans CreateMove ni dans la vue : etat en nombres, une table de vue
-- reutilisee, des Vector/Angle crees une fois. Les seuls objets frais sont ceux que rend le
-- moteur (GetPos de la cible suivie), un par image.

if SERVER then return end

local NOM = "ArkTournage"

-- Reglages (curseurs du panneau)
ArkCam.Vitesse      = ArkCam.Vitesse or 300     -- u/s, molette pour changer
ArkCam.Lissage      = ArkCam.Lissage or 8       -- 1 = tres doux, 30 = presque sec
ArkCam.SuiviDist    = ArkCam.SuiviDist or 180   -- distance a la cible
ArkCam.SuiviHaut    = ArkCam.SuiviHaut or 60    -- hauteur au-dessus de la cible
ArkCam.SuiviCote    = ArkCam.SuiviCote or 0     -- decalage lateral (droite > 0)
ArkCam.OrbiteVit    = ArkCam.OrbiteVit or 20    -- degres par seconde

local VIT_MIN, VIT_MAX = 20, 6000
local CIBLE_HAUT = 50                            -- on regarde le torse, pas les pieds

-- Etat courant (c) et voulu (v), en nombres.
local cx, cy, cz, cp, cyaw = 0, 0, 0, 0, 0
local vx, vy, vz, vp, vyaw = 0, 0, 0, 0, 0
local orbite = 0                                 -- angle d'orbite courant (degres)
local trav                                       -- travelling en cours
local cible                                      -- entite suivie
local sens = 0.022
local cleMenu                                    -- code de la touche du panneau (F10)
local menuBas = false

local VUE = { origin = Vector(), angles = Angle(), fov = 75, drawviewer = true, znear = 1 }
local angJoueur = Angle()

-- ── position pour le PVS du serveur : 10 fois par seconde au plus, et si elle a bouge ─────
local envoyee = Vector(1e9, 0, 0)
local function EnvoyerPos()
    if not ArkCam.Mode then return end
    local dx, dy, dz = cx - envoyee.x, cy - envoyee.y, cz - envoyee.z
    if dx * dx + dy * dy + dz * dz < 64 then return end
    envoyee:SetUnpacked(cx, cy, cz)
    net.Start(ArkCam.NET_POS)
        net.WriteVector(envoyee)
    net.SendToServer()
end

-- ── la vue ─────────────────────────────────────────────────────────────────────────────
local appelOrig
local function Enveloppe(nom, gm, ...)
    if nom == "CalcView" and ArkCam.Mode then
        local ply, _, _, fov = ...
        if ply == LocalPlayer() then
            VUE.origin:SetUnpacked(cx, cy, cz)
            VUE.angles:SetUnpacked(cp, cyaw, 0)
            VUE.fov = fov or VUE.fov
            return VUE
        end
    end
    return appelOrig(nom, gm, ...)
end
ArkCam._Enveloppe = Enveloppe

local function PrendreVue(oui)
    if oui then
        if hook.Call ~= Enveloppe then appelOrig = hook.Call hook.Call = Enveloppe end
    elseif hook.Call == Enveloppe then
        hook.Call = appelOrig
    end
end

-- ── l'integration (une fois par image, dans CreateMove) ────────────────────────────────
local function Rapprocher(dt)
    local a = 1 - math.exp(-math.max(ArkCam.Lissage, 0.5) * dt)
    cx, cy, cz = cx + (vx - cx) * a, cy + (vy - cy) * a, cz + (vz - cz) * a
    cp = cp + (vp - cp) * a
    cyaw = cyaw + ArkCam.EcartAngle(cyaw, vyaw) * a
end

local function Regarder(tx, ty, tz)
    local dx, dy, dz = tx - vx, ty - vy, tz - vz
    vyaw = math.deg(math.atan2(dy, dx))
    vp = -math.deg(math.atan2(dz, math.sqrt(dx * dx + dy * dy)))
end

local function CibleValide()
    return IsValid(cible) and (not cible.Alive or cible:Alive()) and not cible:IsDormant()
end

local tPrec
local function Integrer(av, co, mo, mx, my, molette)
    local t = RealTime()
    local dt = tPrec and math.Clamp(t - tPrec, 0, 0.1) or 0
    tPrec = t

    -- travelling : interrompu des qu'on touche aux commandes
    if trav then
        if av ~= 0 or co ~= 0 or mo ~= 0 or mx ~= 0 or my ~= 0 or molette ~= 0 then
            trav = nil
            ArkCam.Dire("Travelling interrompu.")
        else
            local k = ArkCam.Doux((t - trav.t0) / trav.d)
            vx, vy, vz = trav.ax + (trav.bx - trav.ax) * k, trav.ay + (trav.by - trav.ay) * k, trav.az + (trav.bz - trav.az) * k
            vp = trav.ap + (trav.bp - trav.ap) * k
            vyaw = trav.ay2 + ArkCam.EcartAngle(trav.ay2, trav.by2) * k
            cx, cy, cz, cp, cyaw = vx, vy, vz, vp, vyaw
            if k >= 1 then trav = nil end
            return
        end
    end

    local mode = ArkCam.Mode
    if mode == "libre" then
        if molette ~= 0 then ArkCam.Vitesse = math.Clamp(ArkCam.Vitesse * (1.15 ^ molette), VIT_MIN, VIT_MAX) end
        vyaw = vyaw - mx * sens
        vp = math.Clamp(vp + my * sens, -89, 89)
        if av ~= 0 or co ~= 0 or mo ~= 0 then
            local ry, rp = math.rad(vyaw), math.rad(vp)
            local cyw, syw, cpt, spt = math.cos(ry), math.sin(ry), math.cos(rp), math.sin(rp)
            -- avant (regard), droite (horizontale), haut (monde)
            local fx, fy, fz = cpt * cyw, cpt * syw, -spt
            local rx, ry2 = syw, -cyw
            local dx, dy, dz = fx * av + rx * co, fy * av + ry2 * co, fz * av + mo
            local l = math.sqrt(dx * dx + dy * dy + dz * dz)
            if l > 0 then
                local d = ArkCam.Vitesse * dt / l
                vx, vy, vz = vx + dx * d, vy + dy * d, vz + dz * d
            end
        end
    elseif mode == "suivre" or mode == "orbite" then
        if molette ~= 0 then ArkCam.SuiviDist = math.Clamp(ArkCam.SuiviDist * (1.1 ^ -molette), 40, 3000) end
        if CibleValide() then
            -- la cible sortie du PVS ou morte : la camera reste a sa derniere position
            local px, py, pz = cible:GetPos():Unpack()
            local base
            if mode == "orbite" then
                orbite = (orbite + ArkCam.OrbiteVit * dt) % 360
                base = orbite
            else
                local e = cible.EyeAngles and cible:EyeAngles() or cible:GetAngles()
                base = e.y + 180
            end
            local r = math.rad(base)
            local c, s = math.cos(r), math.sin(r)
            vx = px + c * ArkCam.SuiviDist + s * ArkCam.SuiviCote
            vy = py + s * ArkCam.SuiviDist - c * ArkCam.SuiviCote
            vz = pz + ArkCam.SuiviHaut
            Regarder(px, py, pz + CIBLE_HAUT)
        end
    end
    Rapprocher(dt)
end

-- ── les hooks, poses a l'activation, retires a la sortie ─────────────────────────────────
local function Commande(cmd)
    if not ArkCam.Mode then return end
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then ArkCam.Arreter() return end

    local av = (cmd:KeyDown(IN_FORWARD) and 1 or 0) - (cmd:KeyDown(IN_BACK) and 1 or 0)
    local co = (cmd:KeyDown(IN_MOVERIGHT) and 1 or 0) - (cmd:KeyDown(IN_MOVELEFT) and 1 or 0)
    local mo = (cmd:KeyDown(IN_JUMP) and 1 or 0) - (cmd:KeyDown(IN_DUCK) and 1 or 0)
    local mx, my, molette = cmd:GetMouseX(), cmd:GetMouseY(), cmd:GetMouseWheel()
    -- le serveur ne recoit plus aucun deplacement ni bouton du personnage
    cmd:ClearMovement()
    cmd:ClearButtons()
    cmd:SetViewAngles(angJoueur)
    if vgui.CursorVisible() then mx, my, molette = 0, 0, 0 end   -- panneau ouvert : la souris est a lui

    -- la touche du panneau : les touches du serveur sont suspendues pendant la camera
    if cleMenu then
        local bas = input.IsButtonDown(cleMenu)
        if bas and not menuBas then RunConsoleCommand("arkcam_menu") end
        menuBas = bas
    end
    Integrer(av, co, mo, mx, my, molette)
end

local function SourisBloquee() if ArkCam.Mode then return true end end
local function DessinerSoi() if ArkCam.Mode then return true end end
local function Suspendre() return ArkCam.Mode ~= nil end
local function Cede(ply) return ArkCam.Mode ~= nil and ply == LocalPlayer() end

local function Brancher(oui)
    if oui then
        hook.Add("CreateMove", NOM .. "_Camera", Commande)
        hook.Add("InputMouseApply", NOM .. "_Camera", SourisBloquee)
        hook.Add("ShouldDrawLocalPlayer", NOM .. "_Camera", DessinerSoi)
        timer.Create(NOM .. "_PVS", 0.1, 0, EnvoyerPos)
        ARK_KEYBINDINGS_SUSPENSION = ARK_KEYBINDINGS_SUSPENSION or {}
        ARK_KEYBINDINGS_SUSPENSION.ArkCam = Suspendre
        ARK_CAM_CEDE = ARK_CAM_CEDE or {}
        ARK_CAM_CEDE.ArkCam = Cede
        PrendreVue(true)
        local nomTouche = Ark_GetKeyForAction and Ark_GetKeyForAction("arkcam_menu")
        cleMenu = nomTouche and ARK_KEYBINDINGS and ARK_KEYBINDINGS.KeyNameToID
            and ARK_KEYBINDINGS.KeyNameToID[string.lower(nomTouche)] or nil
        menuBas = cleMenu and input.IsButtonDown(cleMenu) or false
        local cv = GetConVar("sensitivity")
        sens = (cv and cv:GetFloat() or 3) * 0.022
    else
        hook.Remove("CreateMove", NOM .. "_Camera")
        hook.Remove("InputMouseApply", NOM .. "_Camera")
        hook.Remove("ShouldDrawLocalPlayer", NOM .. "_Camera")
        timer.Remove(NOM .. "_PVS")
        if ARK_KEYBINDINGS_SUSPENSION then ARK_KEYBINDINGS_SUSPENSION.ArkCam = nil end
        if ARK_CAM_CEDE then ARK_CAM_CEDE.ArkCam = nil end
        PrendreVue(false)
    end
end

--- Point de depart : la vue actuelle du joueur.
local function PartirDuJoueur()
    local lp = LocalPlayer()
    local o, a = lp:EyePos(), lp:EyeAngles()
    angJoueur:SetUnpacked(a.p, a.y, 0)
    cx, cy, cz, cp, cyaw = o.x, o.y, o.z, a.p, a.y
    vx, vy, vz, vp, vyaw = cx, cy, cz, cp, cyaw
    envoyee:SetUnpacked(1e9, 0, 0)
    tPrec = nil
end

--- Passe dans un mode (nil = arret). Tout le reste (vue, touches, souris, PVS) suit.
function ArkCam.ChangerMode(mode)
    if mode and not ArkCam.Permis() then return end
    local avant = ArkCam.Mode
    if mode and (mode == "suivre" or mode == "orbite") and not IsValid(cible) then
        ArkCam.Dire("Aucune cible : vise un joueur puis arkcam_cible.")
        return
    end
    if mode and not avant then PartirDuJoueur() end
    if mode == "orbite" and avant ~= "orbite" and IsValid(cible) then
        local px, py = cible:GetPos():Unpack()
        orbite = math.deg(math.atan2(cy - py, cx - px))
    end
    ArkCam.Mode = mode
    if mode and not avant then Brancher(true)
    elseif not mode and avant then
        Brancher(false)
        trav = nil
        local lp = LocalPlayer()
        if IsValid(lp) then lp:SetEyeAngles(angJoueur) end
    end
    ArkCam.EnvoyerEtat()
    hook.Run("ArkTournage_Change")
end

function ArkCam.Arreter() ArkCam.ChangerMode(nil) end

-- ── cible ──────────────────────────────────────────────────────────────────────────────
local trCible = { mask = MASK_SHOT }
function ArkCam.ViserCible()
    if not ArkCam.Permis() then return end
    local lp = LocalPlayer()
    local o, d
    if ArkCam.Mode then
        o = Vector(cx, cy, cz)
        d = Angle(cp, cyaw, 0):Forward()
    else
        o, d = lp:EyePos(), lp:GetAimVector()
    end
    trCible.start, trCible.endpos, trCible.filter = o, o + d * 20000, lp
    local tr = util.TraceLine(trCible)
    local e = tr.Entity
    if IsValid(e) and (e:IsPlayer() or e:IsNPC()) then
        cible = e
        ArkCam.CibleNom = e:IsPlayer() and e:Nick() or e:GetClass()
        ArkCam.CibleT = RealTime()
        if not ArkCam.Propre then print("[ArkCam] Cible : " .. ArkCam.CibleNom) end
    else
        ArkCam.Dire("Aucun joueur vise.")
    end
    hook.Run("ArkTournage_Change")
end
function ArkCam.Cible() return cible end

-- ── plans ──────────────────────────────────────────────────────────────────────────────
local function FichierPlans() return ArkCam.Dossier() .. "/" .. game.GetMap() .. ".json" end
local plans
function ArkCam.Plans()
    if not plans then
        plans = util.JSONToTable(file.Read(FichierPlans(), "DATA") or "") or {}
    end
    return plans
end
local function EcrirePlans() file.Write(FichierPlans(), util.TableToJSON(ArkCam.Plans(), true)) end

local function NomValide(n) return isstring(n) and n ~= "" and #n <= 48 end

function ArkCam.PlanSauver(nom)
    if not ArkCam.Permis() or not NomValide(nom) then return end
    local x, y, z, p, ya
    if ArkCam.Mode then x, y, z, p, ya = cx, cy, cz, cp, cyaw
    else
        local lp = LocalPlayer()
        local o, a = lp:EyePos(), lp:EyeAngles()
        x, y, z, p, ya = o.x, o.y, o.z, a.p, a.y
    end
    ArkCam.Plans()[nom] = { x = x, y = y, z = z, p = p, ya = ya }
    EcrirePlans()
    ArkCam.Dire("Plan « " .. nom .. " » sauvegarde.")
    hook.Run("ArkTournage_Change")
end

function ArkCam.PlanAller(nom)
    if not ArkCam.Permis() then return end
    local pl = ArkCam.Plans()[nom or ""]
    if not pl then ArkCam.Dire("Plan inconnu : " .. tostring(nom)) return end
    if ArkCam.Mode ~= "libre" then ArkCam.ChangerMode("libre") end
    if ArkCam.Mode ~= "libre" then return end
    trav = nil
    vx, vy, vz, vp, vyaw = pl.x, pl.y, pl.z, pl.p, pl.ya   -- le lissage fait le court glissement
end

function ArkCam.PlanSupprimer(nom)
    if not ArkCam.Permis() or not ArkCam.Plans()[nom or ""] then return end
    ArkCam.Plans()[nom] = nil
    EcrirePlans()
    hook.Run("ArkTournage_Change")
end

function ArkCam.PlanRenommer(ancien, nouveau)
    local P = ArkCam.Plans()
    if not ArkCam.Permis() or not P[ancien or ""] or not NomValide(nouveau) or P[nouveau] then return end
    P[nouveau], P[ancien] = P[ancien], nil
    EcrirePlans()
    hook.Run("ArkTournage_Change")
end

function ArkCam.Travelling(a, b, secondes)
    if not ArkCam.Permis() then return end
    local P = ArkCam.Plans()
    local A, B = P[a or ""], P[b or ""]
    secondes = tonumber(secondes)
    if not A or not B or not secondes or secondes <= 0 then
        ArkCam.Dire("Usage : arkcam_travelling <plan A> <plan B> <secondes>")
        return
    end
    if ArkCam.Mode ~= "libre" then ArkCam.ChangerMode("libre") end
    if ArkCam.Mode ~= "libre" then return end
    trav = { t0 = RealTime(), d = secondes,
             ax = A.x, ay = A.y, az = A.z, ap = A.p, ay2 = A.ya,
             bx = B.x, by = B.y, bz = B.z, bp = B.p, by2 = B.ya }
    cx, cy, cz, cp, cyaw = A.x, A.y, A.z, A.p, A.ya
    vx, vy, vz, vp, vyaw = cx, cy, cz, cp, cyaw
end
function ArkCam.EnTravelling() return trav ~= nil end

-- ── nettoyage : mort, deconnexion, changement de map ───────────────────────────────────
gameevent.Listen("entity_killed")
hook.Add("entity_killed", NOM .. "_Mort", function(d)
    local lp = LocalPlayer()
    if IsValid(lp) and d.entindex_killed == lp:EntIndex() then
        if ArkCam.ToutArreter then ArkCam.ToutArreter() end
    end
end)
hook.Add("ShutDown", NOM .. "_Fin", function() if ArkCam.ToutArreter then ArkCam.ToutArreter() end end)

-- ── commandes ──────────────────────────────────────────────────────────────────────────
local function Bascule(mode)
    return function()
        if not ArkCam.Permis() then return end
        if ArkCam.Mode == mode then ArkCam.ChangerMode(nil) else ArkCam.ChangerMode(mode) end
    end
end
concommand.Add("arkcam_libre", Bascule("libre"))
concommand.Add("arkcam_suivre", Bascule("suivre"))
concommand.Add("arkcam_orbite", Bascule("orbite"))
concommand.Add("arkcam_cible", function() ArkCam.ViserCible() end)
concommand.Add("arkcam_stop", function() if ArkCam.Permis() then ArkCam.Arreter() end end)
concommand.Add("arkcam_plan_sauver", function(_, _, a) ArkCam.PlanSauver(table.concat(a, " ")) end)
concommand.Add("arkcam_plan_aller", function(_, _, a) ArkCam.PlanAller(table.concat(a, " ")) end)
concommand.Add("arkcam_plan_supprimer", function(_, _, a) ArkCam.PlanSupprimer(table.concat(a, " ")) end)
concommand.Add("arkcam_travelling", function(_, _, a) ArkCam.Travelling(a[1], a[2], a[3]) end)

