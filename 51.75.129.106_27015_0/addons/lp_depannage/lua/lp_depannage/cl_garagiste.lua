-- oink.industries
-- lua source: addons/lp_depannage/lua/lp_depannage/cl_garagiste.lua
--[[-------------------------------------------------------------------------
    lp_depannage : garagiste PNJ (client) — 1.4.0 (05/11/2026)
    - Fenêtre du devis (kit LPBanque.UI : bleu nuit, Manrope) : un bloc par véhicule garé devant le garagiste
      (carrosserie, moteur, pneus, feu, durée) et « Réparer · X € ». Le serveur revérifie et encaisse.
    - Pendant l'intervention, pour tous les joueurs proches : étincelles, éclairs de soudure (lumière bleue),
      sons de carrosserie / soudure / outils selon l'avancement, panneau « Réparation · 64 % » au-dessus du véhicule.
    Coût : liste des garagistes relue 1×/s ; effets seulement < 1 500 u et pendant une intervention.
---------------------------------------------------------------------------]]
local D = LPDep
local G = D.Config.Garagiste

local function UI() local B = LPBanque and LPBanque.UI if B and B.Pret and B.Pret() then return B end end
local function argent(n) return (LPHud and LPHud.Argent) and LPHud.Argent(n) or (string.Comma(n) .. " €") end

---------------------------------------------------------------- fenêtre du devis
local MESSAGES = {
    [1] = "Un dépanneur est en service : appelle le 16 depuis ton téléphone.",
    [2] = "Le garagiste est déjà occupé, reviens dans un instant.",
    [3] = "Gare ton véhicule abîmé juste devant le garagiste (vide et à l'arrêt).",
}

local function barre(H, B, x, y, w, titre, valeur, couleur)
    local S, C, P, LH = B.S, B.C, B.P, B.LH
    H.Texte(titre, P.Label, x, y, C.Doux)
    H.Texte(valeur .. " %", P.Gras, x + w, y - S(2), C.Texte, 255, 2)
    H.Boite(x, y + LH.Label + S(5), w, S(6), S(3), C.Champ)
    H.Boite(x, y + LH.Label + S(5), math.max(S(6), w * valeur / 100), S(6), S(3), couleur)
end

local function ouvrir(pnj, liste)
    if IsValid(D.FenetreGaragiste) then D.FenetreGaragiste:Fermer() end
    local B = UI()
    if not B then   -- secours Derma
        local v = liste[1]
        local ouvrirDialogue = LPHud and LPHud.Confirmer or Derma_Query
        ouvrirDialogue(string.format("%s : %d € (≈ %d s)", v.nom, v.prix, v.duree), "Garagiste", "Réparer", function()
            net.Start("LPDep_GaragisteOp") net.WriteEntity(pnj) net.WriteEntity(v.v) net.SendToServer()
        end, "Annuler")
        return
    end
    local S, C, P, LH, H = B.S, B.C, B.P, B.LH, LPHud
    local W = S(520)
    local carte = S(132)
    local Hh = S(96) + #liste * (carte + S(12)) + S(54)
    local voile, f = B.Ouvrir(W, Hh, { garder = function()
        return IsValid(pnj) and IsValid(LocalPlayer()) and LocalPlayer():Alive()
            and LocalPlayer():GetPos():DistToSqr(pnj:GetPos()) <= (G.Distance + 60) ^ 2
    end })
    D.FenetreGaragiste = voile
    f.Paint = function(self, w, h)
        H.Boite(0, 0, w, h, S(18), C.Fond, 250)
        H.Texte("Garagiste", P.Titre, S(24), S(20), C.Texte)
        H.Texte("Remise à neuf complète : carrosserie, moteur et pneus.", P.Petit, S(24), S(20) + LH.Titre + S(2), C.Gris)
        H.Texte("Moins cher avec un dépanneur (16) quand il y en a un en ville.", P.Petit, S(24), h - S(34), C.Doux)
    end
    local y = S(96)
    for _, v in ipairs(liste) do
        local p = vgui.Create("EditablePanel", f)
        p:SetPos(S(24), y)
        p:SetSize(W - S(48), carte)
        p.Paint = function(self, w, h)
            H.Boite(0, 0, w, h, S(14), C.Carte)
            H.Texte(v.nom, P.Moyen, S(18), S(14), C.Texte)
            local info = string.format("≈ %d s", v.duree)
            if v.creves > 0 then info = string.format("%d pneu%s crevé%s · %s", v.creves, v.creves > 1 and "s" or "", v.creves > 1 and "s" or "", info) end
            if v.feu then info = "Moteur en feu · " .. info end
            H.Texte(info, P.Petit, w - S(18), S(18), v.feu and C.RougeC or C.Gris, 255, 2)
            local bw = (w - S(18) * 2 - S(20)) / 2
            local function teinte(n) return n < 35 and C.Rouge or (n < 70 and C.Ambre or C.Vert) end
            barre(H, B, S(18), S(48), bw, "CARROSSERIE", v.carrosserie, teinte(v.carrosserie))
            barre(H, B, S(18) + bw + S(20), S(48), bw, "MOTEUR", v.moteur, teinte(v.moteur))
        end
        local b = B.Bouton(p, "Réparer · " .. argent(v.prix), "succes", function()
            net.Start("LPDep_GaragisteOp") net.WriteEntity(pnj) net.WriteEntity(v.v) net.SendToServer()
            voile:Fermer()
        end)
        b:SetSize(S(220), S(38))
        b:SetPos(W - S(48) - S(18) - S(220), carte - S(38) - S(14))
        y = y + carte + S(12)
    end
end

net.Receive("LPDep_Garagiste", function()
    local pnj, etat = net.ReadEntity(), net.ReadUInt(2)
    if etat ~= 0 then
        surface.PlaySound("buttons/button10.wav")
        notification.AddLegacy(MESSAGES[etat] or "Indisponible.", NOTIFY_ERROR, 5)
        return
    end
    local liste = {}
    for _ = 1, net.ReadUInt(3) do
        liste[#liste + 1] = { v = net.ReadEntity(), nom = net.ReadString(), carrosserie = net.ReadUInt(7), moteur = net.ReadUInt(7),
            creves = net.ReadUInt(4), feu = net.ReadBool(), prix = net.ReadUInt(16), duree = net.ReadUInt(8) }
    end
    if #liste == 0 or not IsValid(pnj) then return end
    surface.PlaySound("buttons/button17.wav")
    ouvrir(pnj, liste)
end)

---------------------------------------------------------------- effets de l'intervention
local garagistes = {}
timer.Create("LPDep.Garagistes", 1, 0, function() garagistes = ents.FindByClass("lp_depannage_garagiste") end)

local SONS = {
    carrosserie = { "physics/metal/metal_solid_impact_hard1.wav", "physics/metal/metal_solid_impact_hard4.wav",
                    "physics/metal/metal_solid_impact_hard5.wav", "physics/metal/metal_sheet_impact_hard2.wav",
                    "physics/metal/metal_sheet_impact_hard6.wav" },
    soudure     = { "ambient/energy/spark1.wav", "ambient/energy/spark2.wav", "ambient/energy/spark3.wav",
                    "ambient/energy/spark4.wav", "ambient/energy/spark5.wav", "ambient/energy/spark6.wav" },
    outils      = { "weapons/crowbar/crowbar_impact1.wav", "weapons/crowbar/crowbar_impact2.wav",
                    "physics/metal/metal_box_impact_soft1.wav", "physics/metal/metal_box_impact_soft2.wav" },
}
local function au_hasard(t) return t[math.random(#t)] end

-- point de travail sur la carrosserie : trace depuis le garagiste vers le véhicule, un peu au hasard
local function pointSurVehicule(pnj, v)
    local depart = pnj:GetPos() + Vector(0, 0, math.Rand(14, 38))
    local cible = v:WorldSpaceCenter() + VectorRand() * 22
    local tr = util.TraceLine({ start = depart, endpos = cible, filter = pnj })
    if tr.Entity == v then return tr.HitPos, tr.HitNormal end
    return LerpVector(0.35, depart, cible), (depart - cible):GetNormalized()
end

local function etincelles(pos, normale, force)
    local e = EffectData()
    e:SetOrigin(pos)
    e:SetNormal(normale)
    e:SetMagnitude(force)
    e:SetScale(1)
    e:SetRadius(force * 2)
    util.Effect(force >= 2 and "ManhackSparks" or "MetalSpark", e, true, true)
end

local function eclair(pnj, pos)
    local dl = DynamicLight(pnj:EntIndex() + 4096)
    if not dl then return end
    dl.pos = pos
    dl.r, dl.g, dl.b = 140, 190, 255
    dl.brightness = math.Rand(2, 4)
    dl.Decay = 2200
    dl.Size = math.Rand(110, 170)
    dl.DieTime = CurTime() + 0.12
end

hook.Add("Think", "LPDep.GaragisteEffets", function()
    if #garagistes == 0 then return end
    local oeil = EyePos()
    for _, pnj in ipairs(garagistes) do
        if IsValid(pnj) and pnj:GetNW2Int("LPGPhase", 0) == 2 and pnj:GetPos():DistToSqr(oeil) < 1500 ^ 2 then
            local v = pnj:GetNW2Entity("LPGVehicule")
            if IsValid(v) and CurTime() >= (pnj.LPProchainEffet or 0) then
                local debut, fin = pnj:GetNW2Float("LPGDebut", 0), pnj:GetNW2Float("LPGFin", 1)
                local k = math.Clamp((CurTime() - debut) / math.max(0.1, fin - debut), 0, 1)
                local pos, n = pointSurVehicule(pnj, v)
                if k < 0.35 then                                   -- débosselage
                    etincelles(pos, n, 1)
                    sound.Play(au_hasard(SONS.carrosserie), pos, 68, math.random(90, 110), 0.55)
                    pnj.LPProchainEffet = CurTime() + math.Rand(0.35, 0.7)
                elseif k < 0.75 then                               -- soudure
                    etincelles(pos, n, 3)
                    eclair(pnj, pos + n * 6)
                    if math.random() < 0.6 then sound.Play(au_hasard(SONS.soudure), pos, 70, math.random(95, 125), 0.5) end
                    pnj.LPProchainEffet = CurTime() + math.Rand(0.08, 0.22)
                else                                               -- finitions, roues
                    if math.random() < 0.4 then etincelles(pos, n, 1) end
                    sound.Play(au_hasard(SONS.outils), pos, 66, math.random(95, 115), 0.5)
                    pnj.LPProchainEffet = CurTime() + math.Rand(0.4, 0.8)
                end
                -- fin : petit signal sonore une fois
                if k >= 0.99 and not pnj.LPFinJouee then
                    pnj.LPFinJouee = true
                    sound.Play("buttons/lever6.wav", v:WorldSpaceCenter(), 70, 100, 0.6)
                    sound.Play("items/suitchargeok1.wav", v:WorldSpaceCenter(), 70, 110, 0.5)
                end
            end
        elseif IsValid(pnj) then
            pnj.LPFinJouee = nil
        end
    end
end)

---------------------------------------------------------------- panneau au-dessus du véhicule
surface.CreateFont("LPDep.Garagiste", { font = "LP Manrope Bold", size = 34, weight = 700, extended = true })
surface.CreateFont("LPDep.GaragistePetit", { font = "LP Manrope SemiBold", size = 24, weight = 600, extended = true })

hook.Add("PostDrawTranslucentRenderables", "LPDep.Garagiste", function(profondeur, ciel)
    if profondeur or ciel or #garagistes == 0 then return end
    local oeil = EyePos()
    for _, pnj in ipairs(garagistes) do
        local phase = IsValid(pnj) and pnj:GetNW2Int("LPGPhase", 0) or 0
        local v = phase ~= 0 and pnj:GetNW2Entity("LPGVehicule")
        if IsValid(v) and v:GetPos():DistToSqr(oeil) < 900 ^ 2 then
            local debut, fin = pnj:GetNW2Float("LPGDebut", 0), pnj:GetNW2Float("LPGFin", 1)
            local k = phase == 2 and math.Clamp((CurTime() - debut) / math.max(0.1, fin - debut), 0, 1) or (phase == 3 and 1 or 0)
            local etape = phase == 1 and "Le garagiste arrive…" or (phase == 3 and "Terminé"
                or (k < 0.35 and "Carrosserie" or (k < 0.75 and "Soudure" or "Roues et finitions")))
            local _, mx = v:GetRenderBounds()
            local pos = v:GetPos() + Vector(0, 0, mx.z + 26)
            local ang = Angle(0, EyeAngles().y - 90, 90)
            cam.Start3D2D(pos, ang, 0.08)
                local w, h = 420, 108
                draw.RoundedBox(20, -w / 2, -h, w, h, Color(11, 20, 40, 225))
                draw.SimpleText("Garagiste · " .. etape, "LPDep.GaragistePetit", -w / 2 + 22, -h + 16, Color(155, 164, 185))
                draw.SimpleText(math.floor(k * 100) .. " %", "LPDep.Garagiste", w / 2 - 22, -h + 10, color_white, TEXT_ALIGN_RIGHT)
                draw.RoundedBox(6, -w / 2 + 22, -h + 66, w - 44, 14, Color(34, 48, 77))
                draw.RoundedBox(6, -w / 2 + 22, -h + 66, math.max(14, (w - 44) * k), 14, Color(70, 190, 110))
            cam.End3D2D()
        end
    end
end)

