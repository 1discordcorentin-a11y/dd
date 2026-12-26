-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/lbdh_parc/client/40_gestion_etat.lua
--[[----------------------------------------------------------------------------
    LBDH : gestion du parc, l'outil du staff (28/10, refait le 29/10 : « un parc =
    une liste », Desktop\Claude code\GESTION-PARC-SIMPLE-EBAUCHE.html) : parcs de
    la carte · le parc (qui peut sortir, ses véhicules) · à droite le catalogue,
    les postes, le véhicule ou le réglage du parc. Groupes du RCD en coulisse.

    Pose dans le monde : « Placer un parc ici » (PNJ fantôme qui suit le regard)
    et « Placer les plateformes » (véhicule fantôme ; clic = poser, clic droit =
    retirer la dernière, molette = tourner, Entrée = enregistrer, Retour = annuler).

    Ouverture : !parc, ou le bouton de l'outil « Setup NPC ». Serveur : sv_parc_gestion.lua.

    Refaite le 11/11 avec les composants de LimuleLib v3 (LimuleUIButton, LimuleUIIconButton, LimuleUIEntry,
    LimuleUIScroll, LimuleUIGrid ; cadres, pilules et textes par UI.RoundRect, UI.Pill et UI.TextMid) : même
    disposition en trois colonnes, posées sur des cadres de la lib ; « Retirer du parc » et « Supprimer ce parc »
    demandent confirmation dans la fenêtre de la lib ; messages en notifications de la lib.
    Découpée le 11/11 (fichiers de moins de 48 Ko) : ici l'état, les envois, la pose dans le monde, la colonne des
    parcs et le centre ; 44_gestion_ecran.lua : la colonne de droite et le cadre. Partage par P.IG (10_style.lua).
------------------------------------------------------------------------------]]

local P = RCD.Parc
local S = P.S
P.IG = P.Partage() -- partage entre les fichiers de la gestion (40_, 44_) : voir P.Partage (10_style.lua)
local I = P.IG

local G -- état de l'outil ouvert
I.Lier("G", function(v) G = v end)
local Rendre
I.Lier("Rendre", function(v) Rendre = v end)

-- Un geste vers le serveur : message de la lib (shared/20_reseau.lua, permission « gestion » vérifiée là-bas)
local A = Limule.GetAddon("lbdh_parc")
local Couper = RCD.LBDH_Couper
local function Envoyer(nom, data)
    A.Net.SendToServer(nom, data or {})
end
function RCD.ParcGestionDemander() Envoyer("gestion_demander") end

local function Toast(t)
    if not G then return end
    P.Notifier(t, 3)
end

--------------------------------------------------------------------------------
-- Données
--------------------------------------------------------------------------------
local function Par(liste, id) for _, x in ipairs(liste or {}) do if x.id == id then return x end end end
local function Parc() return G and Par(G.d.parcs, G.parc) end
local function Groupe() return G and Par(G.d.groupes, G.groupe) end
local function Veh() return G and Par(G.d.vehicules, G.veh) end
local function VehiculesDe(gid)
    local out = {}
    for _, v in ipairs(G.d.vehicules) do if v.groupe == gid then out[#out + 1] = v end end
    table.sort(out, function(a, b) return (a.nom or "") < (b.nom or "") end)
    return out
end
local function DansParc(gid)
    local p = Parc()
    if not p then return false end
    for _, g in ipairs(p.groupes) do if g == gid then return true end end
    return false
end
local function Infos(classe) return istable(RCD.VehiclesList) and RCD.VehiclesList[classe] or {} end
local function Modele(classe) local m = Infos(classe).Model return isstring(m) and m or "" end

-- Postes du serveur (DarkRP), plus ceux déjà écrits dans les groupes
local function Postes()
    local vus, out = {}, {}
    for id, t in pairs(team.GetAllTeams()) do
        if id > 0 and id < 1000 and isstring(t.Name) and not vus[t.Name] then vus[t.Name] = true out[#out + 1] = t.Name end
    end
    for _, g in ipairs(G.d.groupes) do for _, p in ipairs(g.postes) do if not vus[p] then vus[p] = true out[#out + 1] = p end end end
    table.sort(out)
    return out
end

local function EnvoyerParc(p, nom, modele, groupes)
    local liste = {}
    for k = 1, math.min(#groupes, 200) do liste[k] = groupes[k] end
    Envoyer("parc_enregistrer", { id = p.id, nom = Couper(nom or p.nom, 192), modele = Couper(modele or p.modele, 255), groupes = liste })
end
local function EnvoyerGroupe(g, nom, tous, postes)
    local liste = {}
    for k = 1, math.min(#postes, 120) do liste[k] = Couper(postes[k], 255) end
    Envoyer("groupe_enregistrer", { id = g and g.id or 0, nom = Couper(nom, 160), tous = tous == true, postes = liste })
end

--------------------------------------------------------------------------------
-- Catalogue des véhicules du serveur (pour « Ajouter un véhicule »)
--------------------------------------------------------------------------------
local function Categorie(classe, infos)
    if P.VidDe(infos.Model) then return "Chars" end
    if LBDH_Avions and LBDH_Avions.IsPlaneClass and LBDH_Avions.IsPlaneClass(isstring(infos.Class) and infos.Class or classe) then return "Avions" end
    if string.StartWith(classe, "lvs_") then return "LVS" end
    if istable(infos.Members) then return "Simfphys" end
    return "Autres"
end
-- véhicules de Half-Life 2 (chaises, sièges, APC, buggy, hydroglisseur) : hors catalogue du parc (vus en tête le 29/10)
local HL2 = { prop_vehicle_prisoner_pod = true, prop_vehicle_jeep = true, prop_vehicle_jeep_old = true, prop_vehicle_airboat = true, prop_vehicle_apc = true }
local function EstVehicule(classe, infos)
    if istable(infos.Members) then return true end
    if (list.Get("Vehicles") or {})[classe] then return not HL2[string.lower(tostring(infos.Class or ""))] end
    if scripted_ents.Get(classe) then
        for _, base in ipairs({ "lvs_base", "lunasflightschool_basescript", "lvs_base_wheeldrive", "lvs_base_fighterplane" }) do
            if scripted_ents.IsBasedOn(classe, base) then return true end
        end
    end
    return LBDH_Avions and LBDH_Avions.IsPlaneClass and LBDH_Avions.IsPlaneClass(classe) or false
end
local catalogue
I.Lier("catalogue", function(v) catalogue = v end)
local function Catalogue()
    if catalogue then return catalogue end
    catalogue = {}
    for classe, infos in pairs(RCD.VehiclesList or {}) do
        if isstring(classe) and istable(infos) and isstring(infos.Model) and EstVehicule(classe, infos) then
            catalogue[#catalogue + 1] = { classe = classe, nom = isstring(infos.Name) and infos.Name or classe, cat = Categorie(classe, infos),
                icone = P.IconeVehicule and P.IconeVehicule(classe, infos.Model, infos) or nil }
        end
    end
    table.sort(catalogue, function(a, b) return a.nom < b.nom end)
    return catalogue
end

--------------------------------------------------------------------------------
-- Pose dans le monde : PNJ ou plateformes
--------------------------------------------------------------------------------
local fantome
local autres = {} -- fantômes des plateformes (32 au plus)
local function Fantome(modele)
    local e = ClientsideModel(modele, RENDERGROUP_TRANSLUCENT)
    if not IsValid(e) then return end
    e:SetRenderMode(RENDERMODE_TRANSCOLOR)
    e:SetNoDraw(true) -- montré une fois placé (Think)
    e:DrawShadow(false)
    return e
end
local function FinPose(enregistrer)
    local pose = G and G.pose
    if not pose then return end
    hook.Remove("PlayerBindPress", "LBDH_Parc_Pose")
    hook.Remove("PostDrawTranslucentRenderables", "LBDH_Parc_Pose")
    hook.Remove("HUDPaint", "LBDH_Parc_Pose")
    hook.Remove("Think", "LBDH_Parc_Pose")
    hook.Remove("Think", "LBDH_Parc_Pose_Fantomes")
    if IsValid(fantome) then fantome:Remove() end
    for k, e in pairs(autres) do if IsValid(e) then e:Remove() end autres[k] = nil end
    if enregistrer and pose.type == "plateformes" then
        local liste = {}
        for k = 1, math.min(#pose.liste, 32) do liste[k] = { pos = pose.liste[k].pos, lacet = pose.liste[k].lacet } end
        Envoyer("plateformes", { id = pose.id, liste = liste })
    end
    G.pose = nil
    if IsValid(G.frame) then G.frame:SetVisible(true) G.frame:MakePopup() end
end

local function Visee()
    local lp = LocalPlayer()
    local tr = util.TraceLine({ start = lp:EyePos(), endpos = lp:EyePos() + lp:EyeAngles():Forward() * 1500, filter = lp })
    return tr.HitPos, tr.Hit, tr
end

-- Le plus gros véhicule du parc montre la place à garder : modèle et décalage de lacet (SpawnAngleOffset)
local function GrosVehicule(parc)
    local meilleur, taille = nil, -1
    for _, gid in ipairs(parc and parc.groupes or {}) do
        for _, v in ipairs(VehiculesDe(gid)) do
            local m = Modele(v.classe)
            if m ~= "" then
                local info = util.GetModelInfo(m)
                local t = info and info.HullMax and info.HullMin and (info.HullMax - info.HullMin):Length() or 0
                if t > taille then meilleur, taille = v, t end
            end
        end
    end
    if not meilleur then return "models/props_junk/wood_pallet001a.mdl", 0 end
    return Modele(meilleur.classe), tonumber(Infos(meilleur.classe).SpawnAngleOffset) or 0
end

-- Endroit visé valable ? Mêmes bornes que le serveur (server/20_gestion.lua : PNJ à 600 u au plus du staff,
-- plateformes à 6000 u au plus du PNJ), plus un sol à peu près plat. Rend ok, raison.
local PORTEE_PNJ, PORTEE_PLATEFORME = 590, 5990
local function Valide(type, parc, tr)
    if not tr or not tr.Hit or tr.HitSky then return false, "Vise le sol" end
    if tr.HitNormal.z < 0.7 then return false, "Sol trop en pente" end
    if type == "parc" or type == "deplacer" then
        if tr.HitPos:Distance(LocalPlayer():GetPos()) > PORTEE_PNJ then return false, "Trop loin : approche-toi (11 m au plus)" end
    elseif parc and parc.pos then
        local pnj = Vector(parc.pos[1], parc.pos[2], parc.pos[3])
        if tr.HitPos:Distance(pnj) > PORTEE_PLATEFORME then return false, "Trop loin du PNJ (114 m au plus)" end
    end
    return true
end

-- Pose debout du PNJ fantôme (sans séquence, un modèle de joueur reste bras en croix)
local function Debout(ent)
    for _, nom in ipairs({ "idle_all_01", "idle_subtle", "idle01", "idle" }) do
        local s = ent:LookupSequence(nom)
        if s and s > 0 then ent:ResetSequence(s) ent:SetCycle(0) return end
    end
end

local function Pose(type, parc)
    if G.pose then return end
    local modele = "models/breen.mdl"
    local decalage = 0
    if type == "parc" then
        modele = LocalPlayer():GetModel()
    elseif type == "deplacer" then
        modele = isstring(parc.modele) and parc.modele ~= "" and parc.modele or LocalPlayer():GetModel()
    else
        modele, decalage = GrosVehicule(parc)
    end
    local liste, plats = {}, {}
    for _, p in ipairs(parc and parc.plateformes or {}) do
        local x = { pos = Vector(p[1], p[2], p[3]), lacet = p[4] }
        if type == "plateformes" then liste[#liste + 1] = x else plats[#plats + 1] = x end
    end
    G.pose = { type = type, id = parc and parc.id, liste = liste, tour = 0, decalage = decalage, modele = modele, parc = parc, plats = plats }
    -- Fantômes = vrais modèles visibles, teintés et transparents (comme le fantôme de l'outil de GMod),
    -- déplacés à chaque image. Dessiner à la main un modèle caché (SetNoDraw + DrawModel) ne s'affichait pas.
    fantome = Fantome(modele)
    if IsValid(fantome) and type ~= "plateformes" then Debout(fantome) end
    -- déplacer le PNJ : ses plateformes restent où elles sont, montrées avec le véhicule qui en sortira
    G.pose.modeleVeh, G.pose.decalageVeh = modele, decalage
    if type == "deplacer" and #plats > 0 then
        G.pose.modeleVeh, G.pose.decalageVeh = GrosVehicule(parc)
    end
    G.frame:SetVisible(false)
    gui.EnableScreenClicker(false)
    P.Son("ouvrir")
    local function Lacet()
        local y = LocalPlayer():EyeAngles().y
        if type == "parc" or type == "deplacer" then return y + 180 + G.pose.tour end
        return y - 90 + G.pose.tour -- même convention que l'outil d'origine (rcd_npc_config)
    end
    hook.Add("PlayerBindPress", "LBDH_Parc_Pose", function(_, bind, presse)
        if not presse or not G or not G.pose then return end
        if string.find(bind, "+attack2", 1, true) then
            if type == "parc" or type == "deplacer" then FinPose(false) P.Son("fermer")
            elseif #G.pose.liste > 0 then table.remove(G.pose.liste) P.Son("retour") end
            return true
        elseif string.find(bind, "+attack", 1, true) then
            local pos, _, tr = Visee()
            local ok, raison = Valide(type, parc, tr)
            if not ok then P.Son("clic") Toast(raison) return true end
            if type == "parc" then
                local lacet = Lacet()
                Envoyer("parc_poser", { pos = pos, lacet = lacet })
                G.nouveau = true
                FinPose(false)
            elseif type == "deplacer" then
                local lacet, id = Lacet(), G.pose.id
                Envoyer("pnj_deplacer", { id = id, pos = pos, lacet = lacet })
                FinPose(false)
            elseif #G.pose.liste < 32 then
                G.pose.liste[#G.pose.liste + 1] = { pos = pos, lacet = Lacet() }
            end
            P.Son("piece")
            return true
        elseif string.find(bind, "invnext", 1, true) then
            G.pose.tour = G.pose.tour - 15
            return true
        elseif string.find(bind, "invprev", 1, true) then
            G.pose.tour = G.pose.tour + 15
            return true
        end
    end)
    hook.Add("Think", "LBDH_Parc_Pose", function()
        if not G or not G.pose then return end
        if input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER) then
            if type == "plateformes" then FinPose(true) P.Son("enregistrer") end
        elseif input.IsKeyDown(KEY_BACKSPACE) then
            FinPose(false) P.Son("fermer")
        end
    end)
    -- disque au sol (polygone pré-calculé, 32 côtés) et flèche de la direction regardée
    local disque = {}
    for i = 0, 31 do
        local a = math.rad(i / 32 * 360)
        disque[#disque + 1] = { x = math.cos(a) * 100, y = math.sin(a) * 100 }
    end
    local fleche = { { x = 150, y = 0 }, { x = 105, y = 26 }, { x = 105, y = -26 } }
    local function Marque(pos, lacet, couleur, avecFleche)
        cam.Start3D2D(pos + Vector(0, 0, 1.5), Angle(0, lacet, 0), 0.32)
            draw.NoTexture()
            surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 55)
            surface.DrawPoly(disque)
            if avecFleche then
                surface.SetDrawColor(couleur.r, couleur.g, couleur.b, 230)
                surface.DrawPoly(fleche)
            end
        cam.End3D2D()
    end
    -- placement et teinte des fantômes, à chaque image
    local OR, VERT, ROUGE = Color(255, 210, 115, 130), Color(140, 255, 150, 190), Color(255, 100, 95, 150)
    local function Placer(ent, pos, lacet, coul)
        ent:SetPos(pos)
        ent:SetAngles(Angle(0, lacet, 0))
        ent:SetColor(coul)
        ent:SetNoDraw(false)
    end
    hook.Add("Think", "LBDH_Parc_Pose_Fantomes", function()
        if not G or not G.pose then return end
        local liste = type == "plateformes" and G.pose.liste or G.pose.plats
        local dec = type == "plateformes" and G.pose.decalage or (G.pose.decalageVeh or 0)
        for k = 1, 32 do
            local pl = liste[k]
            if pl then
                local e = autres[k]
                if not IsValid(e) then e = Fantome(G.pose.modeleVeh) autres[k] = e end
                if IsValid(e) then Placer(e, pl.pos, pl.lacet + dec, OR) end
            elseif IsValid(autres[k]) then
                autres[k]:SetNoDraw(true)
            end
        end
        if not IsValid(fantome) then return end
        local pos, _, tr = Visee()
        local ok, raison = Valide(type, parc, tr)
        G.pose.raison = not ok and raison or nil
        G.pose.vise = tr and tr.Hit and { pos = pos, ok = ok, lacet = Lacet() } or nil
        if G.pose.vise then
            Placer(fantome, pos, G.pose.vise.lacet + (type == "plateformes" and G.pose.decalage or 0), ok and VERT or ROUGE)
        else
            fantome:SetNoDraw(true)
        end
    end)
    -- marques au sol et numéros (3D2D)
    hook.Add("PostDrawTranslucentRenderables", "LBDH_Parc_Pose", function(prof, ciel)
        if prof or ciel or not G or not G.pose then return end
        local UI = P.UI()
        local function Numero(pos, k)
            if not UI then return end
            -- police de la lib doublée, échelle réduite de moitié (le chiffre reste net de près)
            cam.Start3D2D(pos + Vector(0, 0, 90), Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.15)
                draw.SimpleText(tostring(k), UI.Font(48, 700), 0, 0, UI.Colors.Accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
        -- plateformes déjà posées (fantômes en or), numérotées
        for k, pl in ipairs(type == "plateformes" and G.pose.liste or G.pose.plats) do Numero(pl.pos, k) end
        -- l'endroit visé : vert s'il est valable, rouge sinon (avec sa raison en bas de l'écran)
        local v = G.pose.vise
        if v then
            local C = UI and UI.Colors
            local coul = v.ok and (C and C.Ok or Color(61, 220, 151)) or (C and C.Bad or Color(239, 95, 103))
            -- flèche : le regard du PNJ ; pour une plateforme, le véhicule fantôme suffit (son avant varie selon la base)
            Marque(v.pos, v.lacet, coul, type ~= "plateformes")
        end
    end)
    -- aide de la pose, en bas de l'écran : pilule de la lib (cachée avec le HUD, cl_drawhud 0)
    hook.Add("HUDPaint", "LBDH_Parc_Pose", function()
        if not G or not G.pose then return end
        local hud = GetConVar("cl_drawhud")
        if hud and not hud:GetBool() then return end
        local UI = P.UI()
        if not UI then return end
        local C = UI.Colors
        local w, h = ScrW(), ScrH()
        local txt = (type == "parc" or type == "deplacer") and "Clic : poser le PNJ ici  ·  Molette : tourner  ·  Clic droit : annuler"
            or ("Clic : poser  ·  Clic droit : retirer la dernière  ·  Molette : tourner  ·  Entrée : enregistrer (" .. #G.pose.liste .. ")  ·  Retour : annuler")
        local f13, f14 = UI.Font(13, 600), UI.Font(14, 700)
        local tw = UI.TextW(txt, f13) + S(48)
        local x = math.Round((w - tw) / 2)
        P.Cadre(x, h - S(120), tw, S(46), S(23), C.Surface1, C.Line)
        UI.TextMid(txt, f13, w / 2, h - S(97), C.Text, TEXT_ALIGN_CENTER)
        UI.TextMid(type == "parc" and "Nouveau parc" or (type == "deplacer" and "Déplacer le PNJ" or "Plateformes"), f14, x + S(24), h - S(140), C.Accent)
        -- endroit visé refusé : la raison, en rouge, au-dessus de l'aide
        if G.pose.raison then
            UI.TextMid(G.pose.raison, f14, w / 2, h - S(172), C.Bad, TEXT_ALIGN_CENTER)
        end
    end)
end

--------------------------------------------------------------------------------
-- Pièces de l'écran (composants de la lib, cadres et textes de la lib ; couleurs lues au dessin)
--------------------------------------------------------------------------------
local function Titre(p, x, y, t)
    local UI = Limule.UI
    local l = vgui.Create("Panel", p)
    l:SetPos(x, y - S(3))
    l:SetSize(S(600), S(24))
    l:SetMouseInputEnabled(false)
    l.Paint = function(_, w, h) UI.TextMid(t, UI.Font(14, 700), 0, h / 2, UI.Colors.Text) end
    return l
end

-- Bouton de la lib posé en (x, y) ; largeur w, ou ajustée à son libellé si w est nil
local function BoutonLib(parent, x, y, w, h, libelle, icone, variante, clic)
    local b = vgui.Create("LimuleUIButton", parent)
    b:SetVariant(variante or "secondary")
    if icone then b:SetIcon(P.Ph(icone)) end
    b:SetLabel(libelle or "")
    b:SetPos(x, y)
    b:SetSize(w or b:GetWide(), h)
    b.DoClick = clic
    return b
end
-- Bouton rouge (retirer, supprimer)
local function Rouge(b)
    local UI = Limule.UI
    local C = UI.Colors
    b:SetColors(UI.Mix(C.Surface1, C.Bad, 0.14), UI.Mix(C.Surface1, C.Bad, 0.24), C.Bad)
    return b
end

-- Question de la lib (pont LBDH : bouton or, case « J'ai compris » pour le danger), sinon UI.Confirm. La fenêtre
-- coupe ses textes en lignes avant de les dessiner : la version anglaise ne les verrait pas, ils sont traduits ici.
local function Demander(opts)
    for _, k in ipairs({ "title", "text", "confirm", "cancel" }) do
        if isstring(opts[k]) then opts[k] = P.Tr(opts[k]) end
    end
    local M = LBDH_Limule3
    if M and M.Confirmer and (not M.V3Pret or M.V3Pret()) then return M.Confirmer(opts) end
    return Limule.UI.Confirm(opts)
end

-- Cadre d'une colonne : fond Surface1, bord Line
local function Colonne(f, x, y, w, h)
    local UI = Limule.UI
    local c = vgui.Create("Panel", f)
    c:SetPos(x, y)
    c:SetSize(w, h)
    c.Paint = function(_, ww, hh) P.Cadre(0, 0, ww, hh, S(16), UI.Colors.Surface1, UI.Colors.Line) end
    return c
end

local function Carte(parent, h, dessin, clic, sel)
    local UI = Limule.UI
    local b = parent:Add("DButton")
    b:Dock(TOP)
    b:DockMargin(0, 0, S(8), S(8))
    b:SetTall(h)
    b:SetText("")
    b.DoClick = function(s) clic(s) end
    b.Paint = function(s, w, hh)
        local C = UI.Colors
        local on = sel()
        if on then
            UI.RoundRect(0, 0, w, hh, S(10), C.Accent)
            UI.RoundRect(S(2), S(2), w - S(4), hh - S(4), S(8), UI.Mix(C.Surface2, C.Accent, 0.16))
        else
            P.Cadre(0, 0, w, hh, S(10), s:IsHovered() and C.Hover or C.Surface2, s:IsHovered() and C.Line2 or C.Line)
        end
        dessin(s, w, hh)
        return true
    end
    return b
end

--------------------------------------------------------------------------------
-- Un parc = une liste (29/10, sa demande : « parcs de la carte puis groupes dedans, ça sert à quoi ? » ;
-- ébauche Desktop\Claude code\GESTION-PARC-SIMPLE-EBAUCHE.html validée) : à gauche les parcs, au milieu le parc
-- choisi (qui peut sortir, ses véhicules), à droite le catalogue, les postes, le véhicule ou le réglage du parc.
-- Le groupe du RCD reste en coulisse, un par parc (op 12 : créer ou réunir les listes d'un parc).
--------------------------------------------------------------------------------
local function Liste() -- la liste unique du parc choisi (nil : aucune, ou plusieurs à réunir)
    local p = Parc()
    if not p or #p.groupes ~= 1 then return nil end
    return Par(G.d.groupes, p.groupes[1])
end

-- noms des postes du F4, pour signaler un poste mal écrit (« Mannshaft » sans c)
local function NomsPostes()
    local t = {}
    for id, tm in pairs(team.GetAllTeams()) do if id > 0 and id < 1000 and isstring(tm.Name) then t[tm.Name] = true end end
    return t
end
local function Ecart(a, b) -- distance d'édition entre deux libellés courts
    local ca, cb = {}, {}
    for _, c in utf8.codes(a) do ca[#ca + 1] = c end
    for _, c in utf8.codes(b) do cb[#cb + 1] = c end
    if math.abs(#ca - #cb) > 3 then return 99 end
    local prec = {}
    for j = 0, #cb do prec[j] = j end
    for i = 1, #ca do
        local cur = { [0] = i }
        for j = 1, #cb do cur[j] = math.min(prec[j] + 1, cur[j - 1] + 1, prec[j - 1] + (ca[i] == cb[j] and 0 or 1)) end
        prec = cur
    end
    return prec[#cb]
end
local function Correction(poste, noms)
    local meilleur, d = nil, 4
    for n in pairs(noms) do
        local e = Ecart(poste, n)
        if e < d then meilleur, d = n, e end
    end
    return meilleur
end
local function Mort(classe) return not (RCD.VehiclesList or {})[classe] end
-- Nom d'un poste à l'écran : traduit d'abord (la version anglaise connaît le nom entier), puis sans le symbole du
-- camp en tête (✠, ✪ : Manrope ne les a pas, ils sortaient en petit rectangle). Le camp se lit à gauche.
local function Affiche(j)
    local s = P.Tr(j)
    for _, pre in ipairs({ "✪", "✠" }) do if string.sub(s, 1, #pre) == pre then s = string.Trim(string.sub(s, #pre + 1)) end end
    return s
end

-- nombre de problèmes d'un parc (point rouge) : listes à régler, postes introuvables, lignes mortes
local function Problemes(p, noms)
    local n = #p.groupes ~= 1 and 1 or 0
    for _, gid in ipairs(p.groupes) do
        local g = Par(G.d.groupes, gid)
        if g and not g.tous then for _, j in ipairs(g.postes) do if not noms[j] then n = n + 1 end end end
        for _, v in ipairs(VehiculesDe(gid)) do if Mort(v.classe) then n = n + 1 end end
    end
    return n
end
local function CampDe(p)
    local axe, us = false, false
    for _, gid in ipairs(p.groupes) do
        local g = Par(G.d.groupes, gid)
        for _, j in ipairs(g and g.postes or {}) do
            if string.sub(j, 1, 3) == "✠" then axe = true elseif string.sub(j, 1, 3) == "✪" then us = true end
        end
    end
    if axe ~= us then return axe and "Axe" or "Alliés" end
end

-- Colonne de gauche : les parcs de la carte, « Placer un parc ici », réglages
local function Colonne1(f)
    local UI = Limule.UI
    local H = f:GetTall()
    local col = Colonne(f, S(40), S(118), S(380), H - S(118) - S(40))
    local cw = col:GetWide() - S(32)
    Titre(col, S(16), S(20), "Parcs de la carte")
    local sc = vgui.Create("LimuleUIScroll", col)
    sc:SetPos(S(16), S(44))
    sc:SetSize(cw + S(8), col:GetTall() - S(44) - S(132))
    local noms = NomsPostes()
    for _, p in ipairs(G.d.parcs) do
        local nv = 0
        for _, gid in ipairs(p.groupes) do nv = nv + #VehiculesDe(gid) end
        local pb, camp = Problemes(p, noms), CampDe(p)
        Carte(sc, S(68), function(s, w, h)
            local C = UI.Colors
            local f14, f13, f13m = UI.Font(14, 600), UI.Font(13, 600), UI.Font(13, 500)
            UI.TextMid(UI.Ellipsis(p.nom, f14, w - S(60)), f14, S(16), h / 2 - S(11), C.Text)
            if pb > 0 then P.Disque(w - S(26), h / 2 - S(11), S(4), C.Bad) end
            local x = S(16)
            if camp then
                local axe = camp == "Axe"
                local k = axe and C.Bad or C.Info
                local tw = UI.TextW(camp, f13) + S(16)
                UI.Pill(x, h / 2 + S(2), tw, S(22), UI.Mix(C.Surface2, k, 0.25))
                UI.TextMid(camp, f13, x + tw / 2, h / 2 + S(13), k, TEXT_ALIGN_CENTER)
                x = x + tw + S(8)
            end
            -- un gabarit entier par forme (singulier, pluriel) : la version anglaise le retrouve par motif
            local np = #p.plateformes
            UI.TextMid(string.format((nv > 1 and "%d véhicules" or "%d véhicule") .. " · " .. (np > 1 and "%d plateformes" or "%d plateforme"), nv, np),
                f13m, x, h / 2 + S(13), C.Text2)
        end, function() G.parc, G.droite, G.veh = p.id, "catalogue", nil P.Son("page") Rendre() end, function() return G.parc == p.id end)
    end
    if #G.d.parcs == 0 then
        local l = sc:Add("Panel") l:Dock(TOP) l:SetTall(S(30))
        l.Paint = function(_, w, h) UI.TextMid("Aucun parc sur cette carte.", UI.Font(14, 500), 0, h / 2, UI.Colors.Text2) end
    end
    local y = col:GetTall() - S(116)
    BoutonLib(col, S(16), y, cw, S(46), "Placer un parc ici", "cle", "primary", function() Pose("parc") end)
    y = y + S(58)
    BoutonLib(col, S(16), y, cw, S(36), "Réglages du concessionnaire", "info", "ghost", function() if RCD.Settings then RCD.Settings() end end)
end

-- une tuile de la grille des véhicules du parc
local function LigneVeh(parent, v)
    local UI = Limule.UI
    local b = vgui.Create("DButton", parent)
    b:SetTall(S(74))
    b:SetText("")
    local mort = Mort(v.classe)
    local icone = not mort and P.IconeVehicule and P.IconeVehicule(v.classe, Modele(v.classe), Infos(v.classe)) or nil
    -- réservé à des escouades (11/11) : leurs noms à la place de la classe, en or
    local esc
    if not mort and v.escouades and #v.escouades > 0 then
        local types, noms = RCD.LBDH_TypesEscouade(), {}
        for _, t in ipairs(v.escouades) do noms[#noms + 1] = P.Tr((types[t] or {}).label or t) end
        esc = P.Tr("Escouades") .. " : " .. table.concat(noms, ", ")
    end
    b.DoClick = function() G.veh, G.droite = v.id, "veh" P.Son("page") Rendre() end
    b.Paint = function(s, ww, hh)
        local C = UI.Colors
        local on = G.droite == "veh" and G.veh == v.id
        if on then
            UI.RoundRect(0, 0, ww, hh, S(10), C.Accent)
            UI.RoundRect(S(2), S(2), ww - S(4), hh - S(4), S(8), UI.Mix(C.Surface2, C.Accent, 0.16))
        else
            local fond = mort and UI.Mix(C.Surface2, C.Bad, 0.14) or (s:IsHovered() and C.Hover or C.Surface2)
            P.Cadre(0, 0, ww, hh, S(10), fond, s:IsHovered() and C.Line2 or C.Line)
        end
        if icone then
            render.PushFilterMin(TEXFILTER.ANISOTROPIC)
            render.PushFilterMag(TEXFILTER.LINEAR)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(icone)
            surface.DrawTexturedRect(S(8), (hh - S(64)) / 2, S(64), S(64))
            render.PopFilterMag()
            render.PopFilterMin()
        end
        local tx = S(84)
        local f14, f13 = UI.Font(14, 600), UI.Font(13, 500)
        UI.TextMid(UI.Ellipsis(v.nom or v.classe, f14, ww - tx - S(14)), f14, tx, hh / 2 - S(11), C.Text)
        UI.TextMid(UI.Ellipsis(mort and "Classe absente du serveur : ligne morte" or (esc or v.classe), f13, ww - tx - S(14)), f13,
            tx, hh / 2 + S(12), mort and C.Bad or (esc and C.Accent or C.Text3))
        return true
    end
    return b
end

-- Centre : le parc choisi, ses outils, qui peut sortir, ses véhicules
local function Centre(f)
    local UI = Limule.UI
    local W, H = f:GetWide(), f:GetTall()
    local col = Colonne(f, S(432), S(118), W - S(432) - S(482), H - S(118) - S(40))
    local x0, cw = S(20), col:GetWide() - S(40)
    local p = Parc()
    if not p then
        local l = vgui.Create("Panel", col)
        l:SetPos(x0, S(20))
        l:SetSize(cw, S(60))
        l.Paint = function(_, w, h) UI.TextMid("Aucun parc sur cette carte : « Placer un parc ici » pour commencer.", UI.Font(14, 500), 0, h / 2, UI.Colors.Text2) end
        return
    end
    -- en-tête du parc et ses outils
    local t = vgui.Create("Panel", col)
    t:SetPos(x0, S(16))
    t:SetSize(cw, S(64))
    t:SetMouseInputEnabled(false)
    t.Paint = function(_, w)
        local C = UI.Colors
        local f24 = UI.Font(24, 700)
        UI.TextMid(UI.Ellipsis(p.nom, f24, w), f24, 0, S(18), C.Text)
        local np = #p.plateformes
        UI.TextMid(string.format(np > 1 and "PNJ concessionnaire · %d plateformes de sortie" or "PNJ concessionnaire · %d plateforme de sortie", np),
            UI.Font(14, 500), 0, S(48), C.Text2)
    end
    local bx = x0
    local function Outil(txt, ico, clic)
        local b = BoutonLib(col, bx, S(88), nil, S(36), txt, ico, "secondary", clic)
        bx = bx + b:GetWide() + S(8)
        return b
    end
    Outil("Aller au PNJ", "retour", function() Envoyer("parc_aller", { id = p.id }) end)
    Outil("Déplacer le PNJ", "cle", function() Pose("deplacer", p) end)
    Outil("Plateformes de sortie", "garage", function() Pose("plateformes", p) end)
    Outil("Renommer", "lettre", function() G.droite = "parc" Rendre() end)
    -- 11/11 (sa demande) : supprimer le parc d'ici, plus seulement depuis « Renommer »
    Rouge(Outil("Supprimer", "corbeille", function() I.SupprimerParc(p) end))
    local y = S(146)

    local g = Liste()
    if not g then
        -- aucune liste, ou plusieurs (ancien réglage) : un bouton règle ça
        local n = #p.groupes
        local bloc = vgui.Create("Panel", col)
        bloc:SetPos(x0, y)
        bloc:SetSize(cw, S(124))
        bloc.Paint = function(_, w, h)
            local C = UI.Colors
            P.Cadre(0, 0, w, h, S(12), UI.Mix(C.Surface1, C.Bad, 0.12))
            local f14, f13 = UI.Font(14, 600), UI.Font(13, 500)
            UI.TextMid(n == 0 and "Ce parc n'a pas encore de liste de véhicules." or ("Ce parc mélange " .. n .. " listes (ancien réglage)."), f14, S(18), S(28), C.Text)
            UI.TextMid(UI.Ellipsis(n == 0 and "Crée-la : tu choisiras ensuite qui peut sortir et quels véhicules."
                or "Réunis-les : postes additionnés, véhicules regroupés (copiés si une liste sert aussi à un autre parc).", f13, w - S(36)), f13, S(18), S(54), C.Text2)
        end
        local b = BoutonLib(bloc, S(18), S(76), nil, S(34), n == 0 and "Créer la liste du parc" or "Réunir en une liste", "coche", "primary", function()
            P.Son("enregistrer")
            Envoyer("liste_unique", { id = p.id })
        end)
        b.noClickSound = true
        return
    end

    -- qui peut sortir : les postes en pilules ; mal écrit = rouge, un clic le remplace par le bon
    Titre(col, x0, y, "Qui peut sortir ces véhicules")
    y = y + S(28)
    local noms = NomsPostes()
    local items = {}
    if g.tous then
        items[1] = { t = "tous", l = "Tous les postes" }
    else
        for _, j in ipairs(g.postes) do
            local faux = not noms[j]
            items[#items + 1] = { t = "job", j = j, l = Affiche(j), faux = faux, bon = faux and Correction(j, noms) or nil }
        end
        table.sort(items, function(a, b) return a.l < b.l end)
    end
    items[#items + 1] = { t = "ajout", l = "+ Ajouter un poste" }
    local function NoteFaux(q) return q.bon and ("introuvable · remplacer par « " .. P.NomPoste(q.bon) .. " »") or "poste introuvable" end
    local fP = UI.Font(13, 500)
    local cx, cy = 0, 0
    for _, q in ipairs(items) do
        local w = UI.TextW(q.l, fP) + S(28) + (q.t == "job" and S(24) or 0)
        if q.faux then w = w + UI.TextW(NoteFaux(q), fP) + S(12) end
        w = math.min(w, cw)
        if cx > 0 and cx + w > cw then cx, cy = 0, cy + S(40) end
        q.x, q.y, q.w = cx, cy, w
        cx = cx + w + S(8)
    end
    local zone = vgui.Create("Panel", col)
    zone:SetPos(x0, y)
    zone:SetSize(cw, cy + S(34))
    zone:SetCursor("hand")
    zone.Paint = function(s)
        local C = UI.Colors
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, q in ipairs(items) do
            local survol = s:IsHovered() and mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + S(32)
            local fond
            if q.faux then fond = UI.Mix(C.Surface2, C.Bad, survol and 0.40 or 0.30)
            elseif q.t == "ajout" then fond = UI.Mix(C.Surface2, C.Accent, survol and 0.22 or 0.10)
            else fond = survol and C.Hover or C.Surface3 end
            UI.Pill(q.x, q.y, q.w, S(32), fond)
            if q.t == "ajout" then
                UI.TextMid(q.l, fP, q.x + q.w / 2, q.y + S(16), survol and C.AccentHover or C.Accent, TEXT_ALIGN_CENTER)
            else
                local tw = UI.TextW(q.l, fP)
                UI.TextMid(q.l, fP, q.x + S(14), q.y + S(16), q.faux and C.Bad or C.Text)
                if q.faux then
                    UI.TextMid(NoteFaux(q), fP, q.x + S(14) + tw + S(10), q.y + S(16), UI.Mix(C.Bad, C.Text, 0.35))
                end
                if q.t == "job" then
                    P.Icone("croix", q.x + q.w - S(18), q.y + S(16), 14, survol and C.Text or C.Text3)
                end
            end
        end
    end
    zone.OnMousePressed = function(s)
        local mx, my = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        for _, q in ipairs(items) do
            if mx >= q.x and mx <= q.x + q.w and my >= q.y and my <= q.y + S(32) then
                if q.t == "ajout" then G.droite = "postes" P.Son("ouvrir") Rendre() return end
                if q.t ~= "job" then return end
                local retirer = mx >= q.x + q.w - S(34)
                if not retirer and not q.bon then return end
                local l = {}
                for _, j in ipairs(g.postes) do
                    if j ~= q.j then l[#l + 1] = j elseif not retirer then l[#l + 1] = q.bon end
                end
                table.sort(l)
                P.Son(retirer and "retour" or "enregistrer")
                if #l == 0 then Toast("Plus aucun poste : ce parc est ouvert à tous") end
                EnvoyerGroupe(g, g.nom, #l == 0, l)
                return
            end
        end
    end
    y = y + zone:GetTall() + S(22)

    -- les véhicules du parc, sur deux colonnes (LimuleUIGrid) dans une zone qui défile
    local vs = VehiculesDe(g.id)
    Titre(col, x0, y, "Véhicules du parc (" .. #vs .. ")")
    y = y + S(28)
    local sc = vgui.Create("LimuleUIScroll", col)
    sc:SetPos(x0, y)
    sc:SetSize(cw + S(10), col:GetTall() - y - S(16))
    local grille = vgui.Create("LimuleUIGrid", sc)
    grille:SetColumns(2)
    grille.gap = S(8)
    grille:Dock(TOP)
    grille:DockMargin(0, 0, S(12), 0)
    for _, v in ipairs(vs) do LigneVeh(grille, v) end
    local plus = vgui.Create("DButton", grille)
    plus:SetTall(S(74))
    plus:SetText("")
    plus.DoClick = function() G.droite = "catalogue" P.Son("ouvrir") Rendre() end
    plus.Paint = function(s, ww, hh)
        local C = UI.Colors
        UI.RoundRect(0, 0, ww, hh, S(10), UI.Mix(C.Surface2, C.Accent, s:IsHovered() and 0.22 or 0.10))
        UI.TextMid("+ Ajouter un véhicule", UI.Font(14, 600), ww / 2, hh / 2, s:IsHovered() and C.AccentHover or C.Accent, TEXT_ALIGN_CENTER)
        return true
    end
end

-- Partagé avec les fichiers suivants du parc
I.Envoyer, I.Toast, I.Par, I.Parc, I.Veh = Envoyer, Toast, Par, Parc, Veh
I.Modele, I.Postes, I.EnvoyerParc, I.EnvoyerGroupe, I.Catalogue, I.FinPose = Modele, Postes, EnvoyerParc, EnvoyerGroupe, Catalogue, FinPose
I.Titre, I.BoutonLib, I.Rouge, I.Demander, I.Colonne, I.Liste = Titre, BoutonLib, Rouge, Demander, Colonne, Liste
I.Mort, I.Colonne1, I.Centre = Mort, Colonne1, Centre

