-- oink.industries
-- lua source: addons/ark_natures_v2/lua/ark_ntc/cl_ark_nt_hud.lua
-- ───────────────────────────────────────────────────────────────
-- HUD minimal des jutsus (client) : affichages d'origine (AddDisplay :
-- charges, recasts, canalisations, avec leur durée), marqueurs de dégâts,
-- notifications, caméra de cinématique (SetCalcView), voile d'écran
-- (SetPostProcessMaterial -> système PCF collé à la vue, aucun dessin Lua).
-- Aucune commande : les commandes d'essai ark_nt_lancer et ark_nt_relacher sont retirees (12/12/2026).
-- ───────────────────────────────────────────────────────────────

local C = ARK_NTC.Config
local UE = ARK_NTC.UE
local R = ARK_NTC.Reseau

surface.CreateFont("ArkNT_Affichage", {font = "Roboto", size = 20, weight = 600, extended = true})
surface.CreateFont("ArkNT_Marqueur", {font = "Roboto", size = 26, weight = 800, extended = true})

local function Hex(s)
    local r, g, b = tostring(s or ""):match("#?(%x%x)(%x%x)(%x%x)")
    if not r then return Color(255, 255, 255) end
    return Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16))
end

-- Affichages (AddDisplay / EditDisplay / RemoveDisplay) ----------------------------------------

local affichages, ordre = {}, {}

R.InternesCL["GM::AddDisplay"] = function(sID, sMessage, sCouleur, nDuree)
    if type(sID) ~= "string" then return end
    if not affichages[sID] then ordre[#ordre + 1] = sID end
    affichages[sID] = {texte = tostring(sMessage or ""), couleur = Hex(sCouleur), t0 = CurTime(), duree = tonumber(nDuree) or 3}
end
R.InternesCL["GM::RemoveDisplay"] = function(sID)
    affichages[sID] = nil
    for i = #ordre, 1, -1 do if ordre[i] == sID then table.remove(ordre, i) end end
end
R.InternesCL["GM::EditDisplay"] = function(sID, t)
    local a = affichages[sID]
    if not a or type(t) ~= "table" then return end
    if t.sName then a.texte = tostring(t.sName) end
    if t.sColorHex then a.couleur = Hex(t.sColorHex) end
    if t.nTotalTime then a.duree = t.nTotalTime end
    if t.nTimeLeft then a.t0 = CurTime() - (a.duree - t.nTimeLeft) end
end

-- Marqueurs de dégâts, notifications ------------------------------------------------------------

local marqueurs = {}
R.InternesCL["CharacterSimple::HitMarker"] = function(victime, attaquant, sTexte, tData)
    if not victime or not victime.IsValid or not victime:IsValid() then return end
    marqueurs[#marqueurs + 1] = {pos = UE.VersSource(victime:GetLocation()) + Vector(math.Rand(-8, 8), math.Rand(-8, 8), 30),
        texte = tostring(sTexte), t0 = CurTime(), duree = (tData and tData.nDuration) or 1.2}
    if #marqueurs > 30 then table.remove(marqueurs, 1) end
end

R.InternesCL["GM::Notify"] = function(sTexte, sType, nDuree)
    local t = sType == "error" and NOTIFY_ERROR or NOTIFY_GENERIC
    notification.AddLegacy(tostring(sTexte), t, tonumber(nDuree) or 3)
end

-- Caméra de cinématique (SetCalcView d'origine, Doton_09) ---------------------------------------

local vue
R.InternesCL["GM::Character::SetCalcView"] = function(tLoc, tRot, tData)
    if not UE.EstVector(tLoc) then return end
    tData = tData or {}
    vue = {pos = UE.VersSource(tLoc), ang = tRot and UE.AngleVersSource(tRot), t0 = CurTime(), entree = tData.nBlend or 0,
        fin = (tData.nTime and tData.nTime > 0) and CurTime() + tData.nTime or nil, sortie = tData.nBlendOut or 0}
end
R.InternesCL["GM::Character::ClearCalcView"] = function(tData)
    if not vue then return end
    vue.fin = CurTime()
    vue.sortie = (tData and tData.nBlendOut) or vue.sortie
end

hook.Add("CalcView", "ArkNT_Cinematique", function(ply, origine, angles, fov)
    if not vue then return end
    local t = CurTime()
    local a = vue.entree > 0 and math.Clamp((t - vue.t0) / vue.entree, 0, 1) or 1
    if vue.fin and t >= vue.fin then
        a = vue.sortie > 0 and 1 - math.Clamp((t - vue.fin) / vue.sortie, 0, 1) or 0
        if a <= 0 then
            vue = nil
            return
        end
    end
    local ang = vue.ang or angles
    return {origin = LerpVector(a, origine, vue.pos), angles = LerpAngle(a, angles, ang), fov = (ARK_CamFov and ARK_CamFov(fov) or fov), drawviewer = a > 0.5}
end)

-- Voile d'écran (SetPostProcessMaterial d'origine : PostProcess.SetMaterial / RemoveMaterial) ---------------
-- Le matériau de post-traitement est livré comme SYSTÈME PCF (VFX[nom du matériau], ex. M_Vfx_water ->
-- arkaia_nt_m_vfx_water de S1) collé à la vue : CP0 = origine de la vue RENDUE (RenderScene : cinématique
-- SetCalcView comprise), orientation = celle de la vue (avant, droite, haut), reposé à chaque image. Aucun
-- dessin Lua. Retiré par SetPostProcessMaterial() (nil), remplacé par un nouvel appel, et retiré à la mort du
-- joueur local (garde-fou : le GMod ne doit pas garder un voile après une mort sans appel de fin).

local ecran                    -- {fx, nom}

local function PoserEcran(origine, angles)
    if not ecran or not IsValid(ecran.fx) then return end
    ecran.fx:SetControlPoint(0, origine)
    ecran.fx:SetControlPointOrientation(0, angles:Forward(), angles:Right(), angles:Up())
end

local function RetirerEcran()
    if ecran and IsValid(ecran.fx) then ecran.fx:StopEmissionAndDestroyImmediately() end
    ecran = nil
end
ARK_NTC.RetirerEcran = RetirerEcran

R.InternesCL["CharacterSimple::SetPostProcessMaterial"] = function(sMat)
    RetirerEcran()
    if not sMat then return end
    local vfx = ARK_NTC.Resoudre("vfx", sMat)       -- absent : une ligne de journal, rien à l'écran
    if not vfx then return end
    local o, a = ARK_NTC.VueRendue()
    local ok, fx = pcall(CreateParticleSystemNoEntity, vfx.systeme, o, a)
    if not ok or not IsValid(fx) then
        ARK_NTC.LogUnique("pcfref" .. tostring(vfx.systeme), "système PCF refusé par le moteur : " .. tostring(vfx.systeme))
        return
    end
    ecran = {fx = fx, nom = ARK_NTC.NomAsset(sMat)}
    PoserEcran(o, a)
end

-- vue rendue : même instant que le rendu (la particule suit la caméra sans une image de retard)
hook.Add("RenderScene", "ArkNT_Ecran", function(origine, angles)
    if ecran then PoserEcran(origine, angles) end
end)

hook.Add("Think", "ArkNT_Ecran", function()
    if not ecran then return end
    if not IsValid(ecran.fx) then ecran = nil return end
    local ply = LocalPlayer()
    if IsValid(ply) and not ply:Alive() then RetirerEcran() end
end)

-- Dessin -----------------------------------------------------------------------------------------

local SANS_AFFICHAGE = {}   -- liste vide parcourue a la place de `ordre` sous l'ecran vide (aucune table par image)
hook.Add("HUDPaint", "ArkNT_HUD", function()
    -- 19/12 : ecran vide (F6) : les listes se vident a l'heure, rien n'est dessine (cl_ark_ecran_vide.lua)
    local vide = _G.ARK_ECRAN_VIDE
    local t = CurTime()
    local y = 150
    for i = #ordre, 1, -1 do
        local sID = ordre[i]
        local a = affichages[sID]
        if not a or t - a.t0 > a.duree then
            affichages[sID] = nil
            table.remove(ordre, i)
        end
    end
    for _, sID in ipairs(vide and SANS_AFFICHAGE or ordre) do
        local a = affichages[sID]
        local w = 280
        local x = ScrW() / 2 - w / 2
        draw.SimpleTextOutlined(a.texte, "ArkNT_Affichage", ScrW() / 2, y, a.couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
        local r = a.duree > 0 and math.Clamp(1 - (t - a.t0) / a.duree, 0, 1) or 1
        surface.SetDrawColor(0, 0, 0, 160)
        surface.DrawRect(x - 1, y + 3, w + 2, 6)
        surface.SetDrawColor(a.couleur.r, a.couleur.g, a.couleur.b, 230)
        surface.DrawRect(x, y + 4, w * r, 4)
        y = y + 34
    end
    for i = #marqueurs, 1, -1 do
        local m = marqueurs[i]
        local age = t - m.t0
        if age > m.duree then
            table.remove(marqueurs, i)
        elseif not vide then
            local s = (m.pos + Vector(0, 0, age * 30)):ToScreen()
            if s.visible then
                local al = 255 * (1 - age / m.duree)
                draw.SimpleTextOutlined(m.texte, "ArkNT_Marqueur", s.x, s.y, Color(255, 150, 60, al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, al))
            end
        end
    end
end)

-- Lancement depuis le client ----------------------------------------------------------------------

-- appui (lancement) puis relâchement après « maintien » s (nil = tant que la touche est tenue)
function ARK_NTC.LancerClient(sSkill, nMaintien)
    R.EnvoyerServeur("__appui", true)
    R.EnvoyerServeur("__lancer", sSkill)
    if nMaintien then
        timer.Create("ArkNT_Relacher", math.max(nMaintien, 0), 1, function() ARK_NTC.RelacherClient() end)
    end
end

function ARK_NTC.RelacherClient()
    timer.Remove("ArkNT_Relacher")
    R.EnvoyerServeur("__appui", false)
end

-- Arkaia (12/12/2026) : commandes d'essai ark_nt_lancer et ark_nt_relacher retirees (la barre de combat est la seule porte).

