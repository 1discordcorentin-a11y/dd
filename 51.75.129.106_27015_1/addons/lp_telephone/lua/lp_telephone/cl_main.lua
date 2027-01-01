-- oink.industries
-- lua source: addons/lp_telephone/lua/lp_telephone/cl_main.lua
--[[-------------------------------------------------------------------------
    lp_telephone : téléphone tenu en main, visible par les autres (CLIENT) — v1.1
    - Pose « regarder son téléphone » : la main droite tient le téléphone devant
      le torse, écran tourné vers le visage ; le bras gauche reste libre.
      Petit solveur à deux segments (épaule → coude → main) exécuté dans le rappel
      BuildBonePositions, à partir des positions réelles du squelette (même
      méthode que les menottes : indépendant des axes propres à chaque modèle).
    - Pendant un appel (NW2 « LPTel.Oreille ») : téléphone contre l'oreille droite,
      passage en douceur d'une pose à l'autre.
    - Le modèle est dessiné à l'endroit calculé, coque = skin, écran = fond
      générique (jamais le contenu réel du téléphone).
    - Réglage : lp_tel_main_editeur (superadmin), enregistré pour tout le serveur.
---------------------------------------------------------------------------]]
local cfg = LPTel.Config

net.Receive("LPTel.Main", function()
    local p, a, e, m = net.ReadVector(), net.ReadAngle(), net.ReadFloat(), net.ReadVector()
    local op, oi = net.ReadVector(), net.ReadFloat()
    LPTel.ReglageMain = { Os = cfg.Main.Os, Pos = p, Ang = a, Echelle = e, Main = m, Oreille = { Pos = op, Incl = oi } }
end)

---------------------------------------------------------------- squelette
local OS = {
    RU = "ValveBiped.Bip01_R_UpperArm", RF = "ValveBiped.Bip01_R_Forearm", RH = "ValveBiped.Bip01_R_Hand",
    LU = "ValveBiped.Bip01_L_UpperArm", TETE = "ValveBiped.Bip01_Head1", DOIGT = "ValveBiped.Bip01_R_Finger2",
}
local OS_PLUS = { DOIGT2 = "ValveBiped.Bip01_R_Finger21", INDEX = "ValveBiped.Bip01_R_Finger1", AURICULAIRE = "ValveBiped.Bip01_R_Finger4" }
local VERT = Vector(0, 0, 1)
local function UI_DOUX(t) return t * t * (3 - 2 * t) end

local arbres = {}
local function descendants(ent, id)
    local mdl = ent:GetModel() or ""
    arbres[mdl] = arbres[mdl] or {}
    local c = arbres[mdl][id]
    if c then return c end
    c = {}
    for i = 0, ent:GetBoneCount() - 1 do
        local p = ent:GetBoneParent(i)
        while p and p >= 0 do
            if p == id then c[#c + 1] = i break end
            p = ent:GetBoneParent(p)
        end
    end
    arbres[mdl][id] = c
    return c
end

local function position(ent, id)
    local m = id and ent:GetBoneMatrix(id)
    return m and m:GetTranslation()
end

-- tourne l'os « id » (et ses descendants) pour que la direction « actuelle » devienne « voulue »
local function aligner(ent, id, actuelle, voulue)
    local m = ent:GetBoneMatrix(id)
    if not m or actuelle:LengthSqr() < 0.01 or voulue:LengthSqr() < 0.01 then return end
    local a, b = actuelle:GetNormalized(), voulue:GetNormalized()
    local dot = math.Clamp(a:Dot(b), -1, 1)
    if dot > 0.99995 then return end
    local axe = a:Cross(b)
    if axe:LengthSqr() < 1e-8 then return end
    axe:Normalize()
    local deg = math.deg(math.acos(dot))
    local test = a:Angle()
    test:RotateAroundAxis(axe, deg)
    if test:Forward():Dot(b) < 0.99 then deg = -deg end
    local ang = m:GetAngles()
    ang:RotateAroundAxis(axe, deg)
    local nouveau = Matrix()
    nouveau:Set(m)
    nouveau:SetAngles(ang)
    local delta = nouveau * m:GetInverseTR()
    ent:SetBoneMatrix(id, nouveau)
    for _, i in ipairs(descendants(ent, id)) do
        local mi = ent:GetBoneMatrix(i)
        if mi then ent:SetBoneMatrix(i, delta * mi) end
    end
end

---------------------------------------------------------------- poses
local cvApercu = CreateClientConVar("lp_tel_apercu_oreille", "0", false, false, "Éditeur : montre ton personnage le téléphone à l'oreille")

-- « regarder son téléphone » : devant le torse, écran vers les yeux
local function poseMain(r, epaules, avant, droite, tete)
    local P = epaules + avant * r.Pos.x + droite * r.Pos.y + VERT * r.Pos.z
    local n = (tete + avant * 3 - P)
    if n:LengthSqr() < 1 then return end
    n:Normalize()
    local haut = avant - n * avant:Dot(n)
    if haut:LengthSqr() < 1e-4 then haut = VERT - n * VERT:Dot(n) end
    haut:Normalize()
    -- repère « tenue » : avant = haut réel du téléphone, dessus = écran (avec l'inclinaison réglée)
    local tenue = haut:AngleEx(n)
    tenue:RotateAroundAxis(tenue:Right(), r.Ang.p)
    return P, tenue, droite * 0.7 - VERT * 1 - avant * 0.15 -- coude vers le bas et un peu dehors
end

-- à l'oreille droite (appel) : écran contre la joue, haut du téléphone penché vers l'arrière de la tête
local function poseOreille(r, avant, droite, tete)
    local o = r.Oreille or cfg.Main.Oreille
    local P = tete + avant * o.Pos.x + droite * o.Pos.y + VERT * o.Pos.z
    local a = math.rad(o.Incl or 30)
    local haut = VERT * math.cos(a) - avant * math.sin(a)
    return P, haut:AngleEx(-droite), droite * 1 - VERT * 0.5 + avant * 0.25 -- coude levé sur le côté
end

local function poser(ent)
    local poids = ent.LPTelPoids or 0
    if poids <= 0.01 then ent.LPTelPose = nil return end
    local id = {}
    for k, nom in pairs(OS) do id[k] = ent:LookupBone(nom) end
    if not (id.RU and id.RF and id.RH and id.LU) then return end
    local pRU, pLU = position(ent, id.RU), position(ent, id.LU)
    if not pRU or not pLU then return end
    local droite = pRU - pLU
    droite.z = 0
    if droite:LengthSqr() < 1 then return end
    droite:Normalize()
    local avant = VERT:Cross(droite)
    local epaules = (pRU + pLU) * 0.5
    local r = LPTel.ReglageMain

    -- position et orientation du téléphone : en main, à l'oreille, ou entre les deux pendant le passage
    local tete = position(ent, id.TETE) or (epaules + VERT * 8)
    local ko = ent.LPTelOreille or 0
    local P, tenue, pole
    if ko < 0.999 then
        P, tenue, pole = poseMain(r, epaules, avant, droite, tete)
        if not P then return end
    end
    if ko > 0.001 then
        local P2, t2, pole2 = poseOreille(r, avant, droite, tete)
        if ko >= 0.999 then P, tenue, pole = P2, t2, pole2
        else
            local k = UI_DOUX(ko)
            P, tenue, pole = LerpVector(k, P, P2), LerpAngle(k, tenue, t2), LerpVector(k, pole, pole2)
        end
    end
    local n
    -- le modèle dessiné reçoit en plus la correction de rotation / roulis (axes du modèle compilé)
    local ang = Angle(tenue.p, tenue.y, tenue.r)
    ang:RotateAroundAxis(ang:Up(), r.Ang.y)
    ang:RotateAroundAxis(ang:Forward(), r.Ang.r)

    -- prise d'une main : poignet contre le bord droit, doigts qui passent derrière vers le bord gauche,
    -- paume contre le dos du téléphone
    local f, u, droiteTel = tenue:Forward(), tenue:Up(), tenue:Right()
    n = u
    local ech = r.Echelle or 1
    local dm = r.Main or cfg.Main.Main
    local cible = P + f * dm.x * ech + droiteTel * dm.y * ech - u * dm.z
    local doigts = -droiteTel
    local S, E0, H0 = position(ent, id.RU), position(ent, id.RF), position(ent, id.RH)
    if not S or not E0 or not H0 then return end
    local L1, L2 = S:Distance(E0), E0:Distance(H0)
    if L1 < 1 or L2 < 1 then return end
    local T = LerpVector(poids, H0, cible)
    local v = T - S
    local d = v:Length()
    local maxi = (L1 + L2) * 0.98
    if d > maxi then v = v * (maxi / d) d = maxi T = S + v end
    if d < 1 then return end
    local dir = v / d
    local a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
    local h = math.sqrt(math.max(0, L1 * L1 - a * a))
    pole = pole - dir * pole:Dot(dir)
    if pole:LengthSqr() < 1e-4 then pole = -VERT end
    pole:Normalize()
    aligner(ent, id.RU, E0 - S, (S + dir * a + pole * h) - S)
    local E1, H1 = position(ent, id.RF), position(ent, id.RH)
    if E1 and H1 then aligner(ent, id.RF, H1 - E1, T - E1) end
    -- doigts le long du téléphone
    local Hm, Dm = position(ent, id.RH), position(ent, id.DOIGT)
    if Hm and Dm then aligner(ent, id.RH, Dm - Hm, LerpVector(poids, Dm - Hm, doigts)) end
    -- paume tournée vers le dos du téléphone (rotation autour de l'axe des doigts)
    Hm, Dm = position(ent, id.RH), position(ent, id.DOIGT)
    if Hm and Dm then
        local fd = (Dm - Hm):GetNormalized()
        local cote
        local p21 = position(ent, ent:LookupBone(OS_PLUS.DOIGT2))
        if p21 then -- les doigts se plient vers la paume : le 2e segment indique le côté de la paume
            local c = p21 - Dm
            c = c - fd * c:Dot(fd)
            if c:LengthSqr() > 0.04 then cote = c end
        end
        if not cote then
            local p1, p4 = position(ent, ent:LookupBone(OS_PLUS.INDEX)), position(ent, ent:LookupBone(OS_PLUS.AURICULAIRE))
            if p1 and p4 then cote = fd:Cross(p1 - p4) end
        end
        local voulu = n - fd * n:Dot(fd)
        if cote and voulu:LengthSqr() > 1e-4 then aligner(ent, id.RH, cote, LerpVector(poids, cote, voulu)) end
    end

    ent.LPTelPose = { pos = P, ang = ang, poids = poids, main = cible, epaule = S }
end

local function tient(ply) return ply:Alive() and ply:GetNW2Bool("LPTel.Sorti", false) end

hook.Add("PrePlayerDraw", "LPTel.Pose", function(ply)
    local cible = tient(ply) and 1 or 0
    local poids = ply.LPTelPoids or 0
    local oreille = ply:GetNW2Bool("LPTel.Oreille", false) or (ply == LocalPlayer() and cvApercu:GetBool())
    ply.LPTelOreille = math.Approach(ply.LPTelOreille or 0, oreille and 1 or 0, FrameTime() * 3)
    if poids == cible and cible == 0 then return end
    ply.LPTelPoids = math.Approach(poids, cible, FrameTime() * 4.5)
    if not ply.LPTelRappel then
        ply.LPTelRappel = ply:AddCallback("BuildBonePositions", function(ent)
            if IsValid(ent) then poser(ent) end
        end)
    end
end)

---------------------------------------------------------------- modèle en main
local modele, idxEcran
local function obtenirModele()
    if IsValid(modele) then return modele end
    if not LPTel.ModelePresent() then return nil end
    modele = ClientsideModel(cfg.Modele, RENDERGROUP_OPAQUE)
    if not IsValid(modele) then return nil end
    modele:SetNoDraw(true)
    idxEcran = nil
    for i, m in ipairs(modele:GetMaterials() or {}) do
        if string.find(m, "telephone/ecran", 1, true) then idxEcran = i - 1 break end
    end
    return modele
end

hook.Add("PostPlayerDraw", "LPTel.Main", function(ply)
    local pose = ply.LPTelPose
    if not pose or pose.poids < 0.65 then return end
    if EyePos():DistToSqr(pose.pos) > cfg.DistanceMain * cfg.DistanceMain then return end
    local mdl = obtenirModele()
    if not mdl then
        if not LPTel.AlerteModele then
            LPTel.AlerteModele = true
            chat.AddText(Color(255, 120, 120), "[Téléphone] ", Color(240, 240, 240),
                "Modèle du téléphone absent sur ton PC : le pack Workshop « Liberty Paris - Téléphone » n'est pas téléchargé.")
        end
        return
    end
    local r = LPTel.ReglageMain
    mdl:SetSkin(ply:GetNW2Int("LPTel.Skin", 0))
    if idxEcran then mdl:SetSubMaterial(idxEcran, "models/libertyparis/telephone/ecran_allume_" .. ply:GetNW2Int("LPTel.Fond", 0)) end
    mdl:SetModelScale(r.Echelle or 1, 0)
    mdl:SetPos(pose.pos)
    mdl:SetAngles(pose.ang)
    mdl:SetupBones()
    mdl:DrawModel()
end)

---------------------------------------------------------------- diagnostic (lp_tel_main_debug 1, lp_tel_diag_main)
local cvDebug = CreateClientConVar("lp_tel_main_debug", "0", false, false, "Affiche où le téléphone tenu en main doit apparaître")
hook.Add("PostDrawTranslucentRenderables", "LPTel.MainDebug", function(_, ciel)
    if ciel or not cvDebug:GetBool() then return end
    for _, ply in ipairs(player.GetAll()) do
        local pose = ply.LPTelPose
        if pose then
            render.SetColorMaterial()
            render.DrawSphere(pose.pos, 1, 12, 12, Color(60, 200, 255, 200))
            render.DrawLine(pose.pos, pose.pos + pose.ang:Forward() * 4, Color(255, 80, 80), false)   -- haut du téléphone
            render.DrawLine(pose.pos, pose.pos + pose.ang:Up() * 4, Color(80, 255, 80), false)        -- écran
            if pose.main then render.DrawSphere(pose.main, 0.7, 10, 10, Color(255, 200, 60, 200)) end
            if pose.epaule then render.DrawLine(pose.epaule, pose.main or pose.pos, Color(255, 200, 60), false) end
        end
    end
end)

concommand.Add("lp_tel_diag_main", function()
    local lp = LocalPlayer()
    local r = LPTel.ReglageMain
    local function ligne(t) MsgC(Color(120, 200, 255), "[Téléphone] ", Color(230, 230, 230), t .. "\n") end
    ligne("modèle sur ce PC : " .. (LPTel.ModelePresent() and "présent" or "ABSENT (pack Workshop non téléchargé)"))
    ligne(string.format("réglage : Pos = (%.1f, %.1f, %.1f)  Ang = (%.1f, %.1f, %.1f)  Taille = %.2f", r.Pos.x, r.Pos.y, r.Pos.z, r.Ang.p, r.Ang.y, r.Ang.r, r.Echelle or 1))
    ligne("téléphone sorti (serveur) : " .. tostring(lp:GetNW2Bool("LPTel.Sorti", false)) .. " · poids de la pose : " .. string.format("%.2f", lp.LPTelPoids or 0))
    for _, nom in pairs(OS) do ligne("os " .. nom .. " : " .. (lp:LookupBone(nom) and "trouvé" or "ABSENT")) end
    local pose = lp.LPTelPose
    if pose then
        local rel = pose.pos - lp:GetPos()
        ligne(string.format("téléphone calculé à (%.1f, %.1f, %.1f) des pieds · main visée à %.1f unités du téléphone", rel.x, rel.y, rel.z, pose.main and pose.main:Distance(pose.pos) or -1))
    else
        ligne("aucune pose calculée (passe en 3e personne avec le téléphone sorti)")
    end
end)

hook.Add("ShutDown", "LPTel.Main", function() if IsValid(modele) then modele:Remove() end end)

---------------------------------------------------------------- éditeur de position (superadmin)
concommand.Add("lp_tel_main_editeur", function()
    local lp = LocalPlayer()
    if not lp:IsSuperAdmin() then return LPTel.Info("Réservé aux superadmins.", 1) end
    if IsValid(LPTel.Editeur) then LPTel.Editeur:Remove() end
    local r = LPTel.ReglageMain
    local f = vgui.Create("DFrame")
    LPTel.Editeur = f
    local fond, carte, bord = Color(11,20,40), Color(19,30,54), Color(34,48,77)
    local orLogo, ivoire = Color(198,163,94), Color(243,239,227)
    f.Paint = function(_, w, h)
        draw.RoundedBox(12, 0, 0, w, h, bord)
        draw.RoundedBox(11, 1, 1, w-2, h-2, fond)
        draw.RoundedBoxEx(11, 1, 1, w-2, 25, carte, true, true, false, false)
    end
    f:SetTitle("Téléphone en main (passe en 3e personne et sors ton téléphone)")
    local hf = math.min(ScrH() - 40, 640)
    f:SetSize(480, hf)
    f:SetPos(40, ScrH() / 2 - hf / 2)
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    local rm = r.Main or cfg.Main.Main
    local ro = r.Oreille or cfg.Main.Oreille
    local v = { px = r.Pos.x, py = r.Pos.y, pz = r.Pos.z, ap = r.Ang.p, ay = r.Ang.y, ar = r.Ang.r, e = r.Echelle, mx = rm.x, my = rm.y, mz = rm.z,
        ox = ro.Pos.x, oy = ro.Pos.y, oz = ro.Pos.z, oi = ro.Incl }
    local function appliquer()
        LPTel.ReglageMain = { Os = cfg.Main.Os, Pos = Vector(v.px, v.py, v.pz), Ang = Angle(v.ap, v.ay, v.ar), Echelle = v.e, Main = Vector(v.mx, v.my, v.mz),
            Oreille = { Pos = Vector(v.ox, v.oy, v.oz), Incl = v.oi } }
    end
    local lignes = {
        "EN MAIN",
        { "px", "Distance devant le torse", 0, 30 }, { "py", "Vers la droite", -15, 15 }, { "pz", "Hauteur (sous les épaules)", -30, 10 },
        { "ap", "Inclinaison vers le visage", -90, 90 }, { "ay", "Rotation", -180, 180 }, { "ar", "Roulis", -180, 180 },
        { "e", "Taille", 0.5, 2 },
        "MAIN (en main et à l'oreille)",
        { "mz", "Main : profondeur derrière le téléphone", -1, 6 },
        { "my", "Main : vers le bord droit", -2, 8 },
        { "mx", "Main : vers le haut du téléphone", -6, 6 },
        "À L'OREILLE (pendant un appel)",
        { "ox", "Oreille : vers l'avant", -10, 10 }, { "oy", "Oreille : écart de la tête", -10, 10 },
        { "oz", "Oreille : hauteur", -10, 10 }, { "oi", "Oreille : inclinaison", -90, 90 },
    }
    local zone = vgui.Create("DScrollPanel", f)
    if LPHud and LPHud.StyliserListe then LPHud.StyliserListe(zone) end
    zone:SetPos(8, 28)
    zone:SetSize(464, hf - 28 - 92)
    for _, l in ipairs(lignes) do
        if isstring(l) then
            local t = vgui.Create("DLabel")
            t:SetText(l)
            t:SetTall(26)
            t:Dock(TOP)
            t:SetTextColor(orLogo)
            zone:AddItem(t)
        else
            local s = vgui.Create("DNumSlider")
            s:SetTall(36)
            s:Dock(TOP)
            s:SetText(l[2])
            s:SetMinMax(l[3], l[4])
            s:SetDecimals(1)
            s:SetValue(v[l[1]])
            s.OnValueChanged = function(_, val) v[l[1]] = val appliquer() end
            zone:AddItem(s)
        end
    end
    RunConsoleCommand("lp_tel_main_debug", "1")
    local apercu = vgui.Create("DCheckBoxLabel", f)
    apercu:SetPos(12, hf - 84)
    apercu:SetText("Aperçu à l'oreille (seulement pour toi)")
    apercu:SetValue(cvApercu:GetBool())
    apercu:SizeToContents()
    apercu.OnChange = function(_, val) RunConsoleCommand("lp_tel_apercu_oreille", val and "1" or "0") end
    f.OnClose = function()
        RunConsoleCommand("lp_tel_main_debug", "0")
        RunConsoleCommand("lp_tel_apercu_oreille", "0")
    end
    local raz = vgui.Create("DButton", f)
    raz:SetTextColor(ivoire)
    raz.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and bord or carte) end
    raz:SetText("Valeurs par défaut")
    raz:SetPos(12, hf - 48)
    raz:SetSize(140, 36)
    raz.DoClick = function()
        f:Close()
        RunConsoleCommand("lp_tel_main_reinitialiser")
        timer.Simple(0.6, function() RunConsoleCommand("lp_tel_main_editeur") end)
    end
    local ok = vgui.Create("DButton", f)
    ok:SetTextColor(fond)
    ok.Paint = function(self, w, h) draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and ivoire or orLogo) end
    ok:SetText("Enregistrer pour tout le serveur")
    ok:SetPos(160, hf - 48)
    ok:SetSize(308, 36)
    ok.DoClick = function()
        appliquer()
        local m = LPTel.ReglageMain
        net.Start("LPTel.Main")
            net.WriteVector(m.Pos)
            net.WriteAngle(m.Ang)
            net.WriteFloat(m.Echelle)
            net.WriteVector(m.Main)
            net.WriteVector(m.Oreille.Pos)
            net.WriteFloat(m.Oreille.Incl)
        net.SendToServer()
        print(string.format("[LP Téléphone] Pos = Vector(%.1f, %.1f, %.1f), Ang = Angle(%.1f, %.1f, %.1f), Echelle = %.2f, Main = Vector(%.1f, %.1f, %.1f), Oreille = { Pos = Vector(%.1f, %.1f, %.1f), Incl = %.0f }",
            v.px, v.py, v.pz, v.ap, v.ay, v.ar, v.e, v.mx, v.my, v.mz, v.ox, v.oy, v.oz, v.oi))
        LPTel.Info("Position enregistrée (valeurs aussi dans la console).")
    end
end)

