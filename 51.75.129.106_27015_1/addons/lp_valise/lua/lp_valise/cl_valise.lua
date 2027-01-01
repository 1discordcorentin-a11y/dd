-- oink.industries
-- lua source: addons/lp_valise/lua/lp_valise/cl_valise.lua
--[[-------------------------------------------------------------------------
    lp_valise : mini-jeu de désamorçage (client). Ne décide de rien : chaque étape est validée par le serveur.
    Étape 1 : 4 vis sur le couvercle, maintenir le clic gauche sur chacune (anneau de progression).
    Étape 2 : 6 fils colorés, dont un fil piège (0,0 V). Clic droit maintenu 1 s = mesure de la tension (donnée par le
      serveur) ; clic gauche = couper. Ordre tiré pour chaque valise (plus haut → plus bas ou l'inverse), affiché sur la
      consigne. Mauvais fil : −45 s ; 3e erreur ou fil piège : explosion.
    Fermeture : croix / Échap / « Abandonner », trop loin, valise disparue, ou ordre du serveur.
    1.3.0 : entre le couvercle et les fils, épreuves tirées au hasard par le serveur (LPValise.Module) :
      Simon (répéter la séquence lumineuse), interrupteurs (allumer tous les voyants), fréquence (superposer les signaux).
---------------------------------------------------------------------------]]
local V = LPValise
local cfg = V.Config

local P, LH = {}, {}
local policesFaites = false
local function polices()
    local H = LPHud
    if not H then return false end
    P.Titre   = H.Police("LPValTitre", 800, 18)
    P.Chrono  = H.Police("LPValChrono", 900, 34)
    P.Texte   = H.Police("LPValTexte", 600, 13)
    P.Petit   = H.Police("LPValPetit", 600, 11)
    P.Mesure  = H.Police("LPValMesure", 800, 22)
    P.Grand   = H.Police("LPValGrand", 900, 26)
    P.Bouton  = H.Police("LPValBouton", 800, 13)
    for k, v in pairs(P) do LH[k] = H.Hauteur(v) end
    policesFaites = true
    return true
end
hook.Add("LPHud_Echelle", "LPValise.Polices", function() if policesFaites then polices() end end)

local NUIT   = { 11, 20, 40 }
local CARTE  = { 19, 30, 54 }
local BORD   = { 34, 48, 77 }
local IVOIRE = { 243, 239, 227 }
local GRIS   = { 155, 164, 185 }
local ROUGE  = { 229, 60, 60 }
local VERT   = { 70, 200, 110 }
local METAL  = { 92, 98, 108 }
-- 1.3.0 : Simon ; 1.4.0 : 6 voyants, démonstration plus rapide (Config.Modules.Simon.Lecture)
local PADS   = { { 214, 60, 60 }, { 60, 180, 90 }, { 60, 120, 230 }, { 235, 196, 50 }, { 170, 80, 220 }, { 240, 140, 50 } }
local NOTES  = { 80, 92, 104, 118, 132, 148 }

local fen        -- fenêtre ouverte
local jeu        -- état du mini-jeu

local function son(chemin) if chemin then surface.PlaySound(chemin) end end
local function fermer()
    if IsValid(fen) then fen:Remove() end
    fen, jeu = nil, nil
end
local function envoyer(action, idx)
    if not jeu then return end
    net.Start("LPValise.Action")
    net.WriteEntity(jeu.ent)
    net.WriteUInt(action, 8)
    net.WriteUInt(idx or 0, 8)
    net.SendToServer()
end

---------------------------------------------------------------- fenêtre
local function ouvrir(ent, fils, couvercle, coupes, regle, erreurs)
    local H = LPHud
    if not H or (not policesFaites and not polices()) then return end
    fermer()
    local S = H.S
    jeu = {
        ent = ent, fils = fils, coupes = coupes,
        vis = { 0, 0, 0, 0 }, visFaites = couvercle and 4 or 0,
        couvercle = couvercle, couvercleT = couvercle and 0 or nil,
        attente = false, fini = nil, finT = 0, flash = 0, survol = nil,
        regle = regle, erreurs = erreurs or 0, mesures = {}, mesureIdx = nil, mesureP = 0, mesureEnvoi = false,
        mod = nil, hit = {}, reussiT = 0,             -- 1.3.0 : épreuve en cours (reçue du serveur)
    }
    local W, Hh = S(720), S(470)
    fen = vgui.Create("EditablePanel")
    fen:SetSize(W, Hh)
    fen:Center()
    fen:MakePopup()
    fen:SetKeyboardInputEnabled(false)
    fen.Ouvert = RealTime()

    -- zone de travail (planche)
    local zx, zy, zw, zh = S(24), S(92), W - S(48), Hh - S(92) - S(70)

    -- positions des vis (coins du couvercle) et des fils
    local function visPos(i)
        local m = S(30)
        local xs = { zx + m, zx + zw - m, zx + m, zx + zw - m }
        local ys = { zy + m, zy + m, zy + zh - m, zy + zh - m }
        return xs[i], ys[i]
    end
    local function filY(i) return zy + S(36) + (i - 1) * (zh - S(72)) / math.max(1, #fils - 1) end
    local filX1, filX2 = zx + S(70), zx + zw - S(210)

    function fen:Paint(w, h)
        local t = RealTime()
        self:SetAlpha(255 * math.Clamp((t - self.Ouvert) / 0.15, 0, 1))
        H.BoiteBord(0, 0, w, h, S(16), NUIT, BORD, 250)

        -- en-tête
        H.Texte("VALISE SUSPECTE", P.Titre, S(24), S(18), IVOIRE, 255)
        local sous = jeu.fini == "ok" and "Désamorcée." or (jeu.fini == "vide" and "Fausse alerte." or
            (jeu.couvercle and (jeu.mod and jeu.mod.type ~= 4 and jeu.mod.titre or "Mesurez chaque fil, puis coupez-les dans l'ordre de la consigne.")
            or "Maintenez le clic sur chaque vis, sans en sortir, pour ouvrir le couvercle."))
        H.Texte(sous, P.Texte, S(24), S(18) + LH.Titre + S(2), GRIS, 255)
        local reste = IsValid(jeu.ent) and math.max(0, jeu.ent:GetNW2Float("LPValiseFin", 0) - CurTime()) or 0
        local chrono = string.format("%02d:%02d", math.floor(reste / 60), math.floor(reste % 60))
        local cc = jeu.fini and (jeu.fini == "ok" and VERT or GRIS) or ROUGE
        local clign = (not jeu.fini and reste < 20 and (t % 0.5) < 0.25) and 120 or 255
        H.Texte(jeu.fini and "--:--" or chrono, P.Chrono, w - S(24), S(16), cc, clign, TEXT_ALIGN_RIGHT)
        if t - jeu.flash < 1.2 then
            H.Texte("−" .. cfg.Penalite .. " s", P.Mesure, w - S(24), S(16) + LH.Chrono, ROUGE, 255 * (1 - (t - jeu.flash) / 1.2), TEXT_ALIGN_RIGHT)
        end

        -- planche
        H.BoiteBord(zx, zy, zw, zh, S(10), CARTE, BORD, 255)

        if jeu.couvercle then
            if jeu.fini == "vide" then
                H.Texte("Aucun explosif : la valise est vide.", P.Grand, zx + zw / 2, zy + zh / 2 - LH.Grand, IVOIRE, 255, TEXT_ALIGN_CENTER)
                H.Texte("Fausse alerte. Le périmètre peut être levé.", P.Texte, zx + zw / 2, zy + zh / 2 + S(6), GRIS, 255, TEXT_ALIGN_CENTER)
            elseif jeu.mod and jeu.mod.type ~= 4 then
                jeu.dessinerModule(self, t, zx, zy, zw, zh)
            elseif not jeu.mod then
                H.Texte("Connexion au détonateur…", P.Texte, zx + zw / 2, zy + zh / 2 - LH.Texte / 2, GRIS, 255, TEXT_ALIGN_CENTER)
            else
                -- boîtier, détonateur
                H.BoiteBord(filX2 + S(16), zy + S(20), S(170), zh - S(40), S(8), { 40, 44, 52 }, BORD, 255)
                H.Texte("DÉTECTEUR", P.Petit, filX2 + S(101), zy + S(32), GRIS, 255, TEXT_ALIGN_CENTER)
                local cx = filX2 + S(101)
                local mesure, cm = "?,? V", { 120, 240, 150 }
                if jeu.mesureIdx then
                    mesure = jeu.mesureEnvoi and "…" or string.rep("·", 1 + math.floor(jeu.mesureP * 5))
                elseif jeu.survol and jeu.mesures[jeu.survol] then
                    mesure = (string.format("%.1f V", jeu.mesures[jeu.survol] / 10):gsub("%.", ","))
                    if jeu.mesures[jeu.survol] == 0 then cm = ROUGE end
                end
                H.Boite(filX2 + S(30), zy + S(54), S(142), S(46), S(6), { 10, 24, 14 }, 255)
                if jeu.mesureIdx then
                    surface.SetDrawColor(120, 240, 150, 60)
                    surface.DrawRect(filX2 + S(30), zy + S(54) + S(40), S(142) * jeu.mesureP, S(6))
                end
                H.Texte(mesure, P.Mesure, cx, zy + S(54) + (S(46) - LH.Mesure) / 2, cm, 255, TEXT_ALIGN_CENTER)
                -- consigne
                H.Texte("CONSIGNE", P.Petit, cx, zy + S(110), GRIS, 255, TEXT_ALIGN_CENTER)
                H.Texte(jeu.regle == 2 and "Du plus BAS" or "Du plus HAUT", P.Texte, cx, zy + S(126), IVOIRE, 255, TEXT_ALIGN_CENTER)
                H.Texte(jeu.regle == 2 and "au plus HAUT" or "au plus BAS", P.Texte, cx, zy + S(126) + LH.Texte, IVOIRE, 255, TEXT_ALIGN_CENTER)
                H.Texte("0,0 V : NE PAS COUPER", P.Petit, cx, zy + S(130) + LH.Texte * 2, ROUGE, 255, TEXT_ALIGN_CENTER)
                local ce = jeu.erreurs > 0 and ROUGE or GRIS
                H.Texte("Erreurs : " .. jeu.erreurs .. " / " .. cfg.ErreursMax, P.Texte, cx, zy + S(138) + LH.Texte * 2 + LH.Petit, ce, 255, TEXT_ALIGN_CENTER)
                -- bloc d'explosif
                H.Boite(filX2 + S(36), zy + zh - S(66), S(130), S(40), S(6), jeu.fini == "ok" and { 60, 70, 60 } or { 170, 120, 60 }, 255)
                local led = jeu.fini == "ok" and VERT or ((t % 0.6) < 0.3 and ROUGE or { 80, 20, 20 })
                H.Rond(filX2 + S(101), zy + zh - S(46), S(7), led, 255)

                -- fils
                local mx, my = self:CursorPos()
                jeu.survol = nil
                for i, f in ipairs(fils) do
                    local y = filY(i)
                    local c = cfg.Couleurs[f.couleur] and cfg.Couleurs[f.couleur][2] or GRIS
                    local survol = not jeu.fini and not jeu.coupes[i] and mx >= filX1 - S(20) and mx <= filX2 and math.abs(my - y) <= S(14)
                    if survol then jeu.survol = i end
                    local ep = survol and S(10) or S(7)
                    local m = jeu.mesures[i]
                    H.Texte(m and (string.format("%.1f", m / 10):gsub("%.", ",")) or "?", P.Petit, zx + S(12), y - LH.Petit / 2,
                        m == 0 and ROUGE or (m and IVOIRE or GRIS), 255)
                    H.Rond(filX1 - S(14), y, S(7), METAL, 255)
                    H.Rond(filX2 + S(16), y, S(7), METAL, 255)
                    surface.SetDrawColor(c[1], c[2], c[3], 255)
                    if jeu.coupes[i] then
                        local milieu = (filX1 + filX2) / 2
                        surface.DrawRect(filX1 - S(14), y - ep / 2, milieu - S(12) - filX1 + S(14), ep)
                        surface.DrawRect(milieu + S(12), y - ep / 2 + S(3), filX2 + S(16) - milieu - S(12), ep)
                    else
                        surface.DrawRect(filX1 - S(14), y - ep / 2, filX2 - filX1 + S(30), ep)
                        if survol then
                            surface.SetDrawColor(255, 255, 255, 60)
                            surface.DrawOutlinedRect(filX1 - S(18), y - ep / 2 - S(3), filX2 - filX1 + S(38), ep + S(6), S(2))
                        end
                    end
                end
            end
        end

        -- couvercle (glisse vers le bas une fois dévissé)
        local dec = 0
        if jeu.couvercle then dec = math.Clamp((t - (jeu.couvercleT or 0)) / 0.5, 0, 1) end
        if dec < 1 then
            local oy = zy + dec * dec * (zh + S(40))
            local hc = math.min(zh, zy + zh - oy)
            if hc > 0 then
                H.BoiteBord(zx, oy, zw, hc, S(10), { 110, 116, 126 }, { 70, 75, 84 }, 255)
                surface.SetDrawColor(255, 255, 255, 14)
                for k = 0, 6 do surface.DrawRect(zx + S(20), oy + S(40) + k * S(34), zw - S(40), S(2)) end
                H.Texte("NE PAS OUVRIR", P.Grand, zx + zw / 2, oy + zh / 2 - LH.Grand / 2, { 60, 64, 72 }, 200, TEXT_ALIGN_CENTER)
                local mx, my = self:CursorPos()
                for i = 1, 4 do
                    local vx, vy = visPos(i)
                    vy = vy + (oy - zy)
                    local p = jeu.vis[i]
                    if vy > oy + hc - S(12) then
                        -- vis sortie de la planche (couvercle qui glisse)
                    elseif p < 1 then
                        local survol = not jeu.couvercle and (mx - vx) ^ 2 + (my - vy) ^ 2 <= S(20) ^ 2
                        H.Rond(vx, vy, S(16), survol and { 200, 205, 214 } or { 168, 172, 182 }, 255)
                        H.Rond(vx, vy, S(12), { 120, 124, 134 }, 255)
                        -- fente qui tourne
                        local a = math.rad(p * 720 + 30)
                        local dx, dy = math.cos(a) * S(10), math.sin(a) * S(10)
                        surface.SetDrawColor(40, 42, 48, 255)
                        for s = -1, 1, 0.25 do surface.DrawRect(vx + dx * s - S(1), vy + dy * s - S(1), S(3), S(3)) end
                        if p > 0 then
                            -- anneau de progression
                            surface.SetDrawColor(VERT[1], VERT[2], VERT[3], 255)
                            local n = math.floor(p * 32)
                            for k = 0, n do
                                local b = math.rad(k / 32 * 360 - 90)
                                surface.DrawRect(vx + math.cos(b) * S(21) - S(2), vy + math.sin(b) * S(21) - S(2), S(4), S(4))
                            end
                        end
                    else
                        H.Rond(vx, vy, S(10), { 50, 52, 58 }, 255)     -- trou vide
                    end
                end
            end
        end

        -- résultat
        if jeu.fini == "ok" then
            local f = math.Clamp((t - jeu.finT) / 0.3, 0, 1)
            H.Boite(zx + zw / 2 - S(170), zy + zh / 2 - S(36), S(340), S(72), S(12), { 20, 60, 34 }, 235 * f)
            H.Texte("DÉSAMORCÉE", P.Grand, zx + zw / 2, zy + zh / 2 - LH.Grand / 2, VERT, 255 * f, TEXT_ALIGN_CENTER)
        end

        -- pied
        local consigne = jeu.fini and "Fermeture…" or (jeu.attente and "Vérification…" or
            (jeu.couvercle and (jeu.mod and jeu.mod.type ~= 4 and jeu.mod.aide or "Clic droit maintenu sur un fil : mesurer (1 s).   Clic gauche : couper.")
            or "Clic gauche maintenu sur une vis (1,5 s)."))
        H.Texte(consigne, P.Petit, S(24), h - S(44), GRIS, 255)
    end

    -- vis : maintien du clic
    function fen:Think()
        if not jeu then return end
        if not IsValid(jeu.ent) or LocalPlayer():GetPos():DistToSqr(jeu.ent:GetPos()) > (cfg.Distance + 20) ^ 2 or not LocalPlayer():Alive() then
            return fermer()
        end
        if jeu.fini then
            if RealTime() - jeu.finT > 3 then fermer() end
            return
        end
        if input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            envoyer(3)
            return fermer()
        end
        if jeu.couvercle and jeu.mod and jeu.mod.type == 3 then
            local m = jeu.mod
            if m.glisse and input.IsMouseDown(MOUSE_LEFT) and m.curseur then
                local mx = self:CursorPos()
                local c = m.curseur
                m.v = math.Clamp(math.Round((mx - c[1]) / c[3] * 100), 0, 100)
            else
                m.glisse = false
            end
            return
        end
        if jeu.couvercle and jeu.mod and jeu.mod.type ~= 4 then return end
        if jeu.couvercle then
            -- mesure : clic droit maintenu sur le même fil
            local i = jeu.survol
            if jeu.mesureEnvoi then
                if RealTime() - (jeu.mesureEnvoiT or 0) > 1.5 then jeu.mesureEnvoi, jeu.mesureIdx, jeu.mesureP = false, nil, 0 end
                return
            end
            if input.IsMouseDown(MOUSE_RIGHT) and i and not jeu.coupes[i] then
                if jeu.mesureIdx ~= i then jeu.mesureIdx, jeu.mesureP = i, 0 end
                jeu.mesureP = math.min(1, jeu.mesureP + FrameTime() / cfg.TempsMesure)
                if jeu.mesureP >= 1 then
                    jeu.mesureEnvoi, jeu.mesureEnvoiT = true, RealTime()
                    envoyer(4, i)
                end
            else
                jeu.mesureIdx, jeu.mesureP = nil, 0
            end
            return
        end
        if jeu.attente then return end
        local mx, my = self:CursorPos()
        local tient = input.IsMouseDown(MOUSE_LEFT)
        for i = 1, 4 do
            if jeu.vis[i] < 1 then
                local vx, vy = visPos(i)
                if tient and (mx - vx) ^ 2 + (my - vy) ^ 2 <= S(15) ^ 2 then
                    if jeu.vis[i] == 0 then son(cfg.Sons.Vis) end
                    jeu.vis[i] = math.min(1, jeu.vis[i] + FrameTime() / cfg.TempsVis)
                    if jeu.vis[i] >= 1 then
                        jeu.visFaites = jeu.visFaites + 1
                        son(cfg.Sons.Vis)
                        if jeu.visFaites >= 4 then
                            jeu.attente = true
                            envoyer(1)
                        end
                    end
                elseif jeu.vis[i] > 0 then
                    jeu.vis[i] = 0                                           -- lâchée ou curseur sorti : elle se resserre
                end
            end
        end
    end

    function fen:OnMousePressed(code)
        if code ~= MOUSE_LEFT or not jeu or jeu.fini or not jeu.couvercle then return end
        if jeu.mod and jeu.mod.type ~= 4 then return jeu.clicModule(self) end
        if jeu.attente then return end
        if jeu.survol and not jeu.coupes[jeu.survol] then
            jeu.attente = true
            envoyer(2, jeu.survol)
        end
    end

    function fen:OnMouseWheeled(delta)
        local m = jeu and jeu.mod
        if m and m.type == 3 and not jeu.fini then m.v = math.Clamp((m.v or 50) + (delta > 0 and 1 or -1), 0, 100) return true end
    end

    ------------------------------------------------------------ 1.3.0 : épreuves
    local function zone(x, y, w, h, genre, i) jeu.hit[#jeu.hit + 1] = { x, y, w, h, genre, i } end
    local function dans(mx, my, z) return mx >= z[1] and mx <= z[1] + z[3] and my >= z[2] and my <= z[2] + z[4] end

    function jeu.dessinerModule(pnl, t, zx, zy, zw, zh)
        local m = jeu.mod
        jeu.hit = {}
        local mx, my = pnl:CursorPos()
        -- bandeau : épreuve n / total, erreurs
        H.Texte("ÉPREUVE " .. m.rang .. " / " .. m.total .. " · " .. string.upper(m.nom), P.Petit, zx + S(16), zy + S(12), GRIS, 255)
        H.Texte("Erreurs : " .. jeu.erreurs .. " / " .. cfg.ErreursMax, P.Petit, zx + zw - S(16), zy + S(12), jeu.erreurs > 0 and ROUGE or GRIS, 255, TEXT_ALIGN_RIGHT)
        local cx, cy = zx + zw / 2, zy + zh / 2 + S(8)

        if m.type == 1 then                                 -- Simon
            local LECTURE = cfg.Modules.Simon.Lecture or 0.62
            local nv = math.Clamp(cfg.Modules.Simon.Voyants or 4, 2, 8)
            local tl = t - m.lectureT
            local actif, enLecture = nil, tl < #m.seq * LECTURE + 0.2
            if enLecture and tl >= 0 then
                local k = math.floor(tl / LECTURE) + 1
                if k <= #m.seq and (tl % LECTURE) < LECTURE * 0.7 then
                    actif = m.seq[k]
                    if m.dernierSon ~= k then m.dernierSon = k LocalPlayer():EmitSound("buttons/blip1.wav", 75, NOTES[actif], 0.6) end
                end
            end
            m.enLecture = enLecture
            local cols = nv <= 4 and 2 or 3
            local ligs = math.ceil(nv / cols)
            local taille, ecart = S(cols == 2 and 92 or 80), S(14)
            for i = 1, nv do
                local col, lig = (i - 1) % cols, math.floor((i - 1) / cols)
                local x = cx - (cols * taille + (cols - 1) * ecart) / 2 + col * (taille + ecart)
                local y = cy - (ligs * taille + (ligs - 1) * ecart) / 2 + lig * (taille + ecart) + S(6)
                local c = PADS[i]
                local allume = actif == i or (t - (m.appuiT[i] or -9)) < 0.25
                local survol = not enLecture and not jeu.attente and dans(mx, my, { x, y, taille, taille })
                local k = allume and 1 or (survol and 0.55 or 0.32)
                H.Boite(x, y, taille, taille, S(14), { c[1] * k, c[2] * k, c[3] * k }, 255)
                if allume then H.BoiteBord(x - S(3), y - S(3), taille + S(6), taille + S(6), S(16), { 0, 0, 0 }, IVOIRE, 60) end
                zone(x, y, taille, taille, "pad", i)
            end
            local etatTxt = enLecture and "Regardez la séquence…" or ("À vous : " .. m.saisis .. " / " .. #m.seq)
            H.Texte("Manche " .. m.manche .. " / " .. m.manches .. " · " .. etatTxt, P.Texte, cx, zy + zh - S(34), enLecture and GRIS or IVOIRE, 255, TEXT_ALIGN_CENTER)

        elseif m.type == 2 then                             -- interrupteurs
            local n = m.n
            local larg = math.min(S(96), (zw - S(80)) / n)
            local x0 = cx - larg * n / 2
            for i = 1, n do
                local on = bit.band(m.etat, bit.lshift(1, i - 1)) ~= 0
                local x = x0 + (i - 1) * larg + larg / 2
                -- voyant
                H.Rond(x, cy - S(66), S(17), { 11, 20, 40 }, 255)
                H.Rond(x, cy - S(66), S(13), on and VERT or { 60, 26, 26 }, 255)
                if on then H.Rond(x, cy - S(66), S(22), VERT, 30) end
                -- interrupteur (levier qui bascule à chaque appui)
                local bx, by, bw, bh = x - S(20), cy - S(30), S(40), S(92)
                local survol = not jeu.attente and dans(mx, my, { bx, by, bw, bh })
                H.BoiteBord(bx, by, bw, bh, S(8), { 36, 40, 48 }, survol and IVOIRE or BORD, 255)
                local haut = (m.leviers[i] or 0) % 2 == 0
                H.Boite(bx + S(7), haut and (by + S(8)) or (by + bh - S(44)), bw - S(14), S(36), S(6), survol and { 200, 205, 214 } or { 155, 164, 185 }, 255)
                H.Texte(tostring(i), P.Petit, x, by + bh + S(6), GRIS, 255, TEXT_ALIGN_CENTER)
                zone(bx, by, bw, bh, "inter", i)
            end
            H.Texte("Manipulations : " .. m.coups .. " / " .. cfg.Modules.Interrupteurs.CoupsMax, P.Texte, cx, zy + zh - S(34),
                m.coups >= cfg.Modules.Interrupteurs.CoupsMax - 3 and ROUGE or GRIS, 255, TEXT_ALIGN_CENTER)

        elseif m.type == 3 then                             -- fréquence
            local ox, oy, ow, oh = zx + S(40), zy + S(36), zw - S(80), zh - S(150)
            H.Boite(ox, oy, ow, oh, S(8), { 8, 18, 12 }, 255)
            surface.SetDrawColor(40, 90, 55, 70)
            for k = 1, 7 do surface.DrawRect(ox + k * ow / 8, oy + S(4), 1, oh - S(8)) end
            surface.DrawRect(ox + S(4), oy + oh / 2, ow - S(8), 1)
            local function onde(v, c, a, bruit)
                local cycles = 1.5 + v / 100 * 5
                local px, py
                surface.SetDrawColor(c[1], c[2], c[3], a)
                for k = 0, 120 do
                    local u = k / 120
                    local x = ox + S(6) + u * (ow - S(12))
                    local y = oy + oh / 2 - math.sin(u * cycles * math.pi * 2 + t * 1.2) * (oh * 0.36)
                        + (bruit and math.sin(u * 47 + t * 9) * S(2) or 0)
                    if px then
                        surface.DrawLine(px, py, x, y)
                        surface.DrawLine(px, py + 1, x, y + 1)
                    end
                    px, py = x, y
                end
            end
            onde(m.cible, ROUGE, 200, true)
            onde(m.v, { 120, 240, 150 }, 255, false)
            -- curseur
            local sx, sy, sw = zx + S(60), zy + zh - S(88), zw - S(300)
            H.Boite(sx, sy, sw, S(8), S(4), { 50, 54, 62 }, 255)
            local kx = sx + sw * m.v / 100
            H.Rond(kx, sy + S(4), S(12), m.glisse and IVOIRE or { 200, 205, 214 }, 255)
            m.curseur = { sx, sy - S(14), sw, S(36) }
            zone(sx - S(12), sy - S(14), sw + S(24), S(36), "curseur", 0)
            H.Texte("Signal : " .. m.v, P.Petit, sx, sy + S(18), GRIS, 255)
            -- bouton verrouiller
            local pret = (t - m.debutT) >= 1.6 and not jeu.attente
            local bx, by, bw, bh = zx + zw - S(220), sy - S(18), S(180), S(44)
            local survol = pret and dans(mx, my, { bx, by, bw, bh })
            H.BoiteBord(bx, by, bw, bh, S(10), survol and { 60, 90, 70 } or { 40, 60, 48 }, pret and VERT or BORD, pret and 255 or 120)
            H.Texte("VERROUILLER", P.Bouton, bx + bw / 2, by + (bh - LH.Bouton) / 2, IVOIRE, pret and 255 or 120, TEXT_ALIGN_CENTER)
            if pret then zone(bx, by, bw, bh, "verrou", 0) end
        end

        -- épreuve réussie : bref bandeau
        if t - jeu.reussiT < 0.9 then
            local f = 1 - (t - jeu.reussiT) / 0.9
            H.Boite(cx - S(150), zy + zh / 2 - S(28), S(300), S(56), S(12), { 20, 60, 34 }, 230 * f)
            H.Texte("ÉPREUVE RÉUSSIE", P.Grand, cx, zy + zh / 2 - LH.Grand / 2, VERT, 255 * f, TEXT_ALIGN_CENTER)
        end
    end

    function jeu.clicModule(pnl)
        local m = jeu.mod
        local mx, my = pnl:CursorPos()
        for _, z in ipairs(jeu.hit) do
            if dans(mx, my, z) then
                if z[5] == "pad" and m.type == 1 and not m.enLecture and not jeu.attente then
                    m.appuiT[z[6]] = RealTime()
                    LocalPlayer():EmitSound("buttons/blip1.wav", 75, NOTES[z[6]], 0.7)
                    jeu.attente = true
                    return envoyer(5, z[6])
                elseif z[5] == "inter" and m.type == 2 and not jeu.attente then
                    m.leviers[z[6]] = (m.leviers[z[6]] or 0) + 1
                    son("buttons/lightswitch2.wav")
                    jeu.attente = true
                    return envoyer(6, z[6])
                elseif z[5] == "curseur" and m.type == 3 then
                    m.glisse = true
                    return
                elseif z[5] == "verrou" and m.type == 3 then
                    son("buttons/button9.wav")
                    jeu.attente = true
                    return envoyer(7, m.v)
                end
            end
        end
    end

    local ab = vgui.Create("DButton", fen)
    ab:SetText("")
    ab:SetSize(S(130), S(36))
    ab:SetPos(W - S(130) - S(24), Hh - S(36) - S(18))
    ab.Paint = function(s, w, h)
        H.BoiteBord(0, 0, w, h, S(10), s:IsHovered() and BORD or CARTE, BORD, 255)
        H.Texte(jeu and jeu.fini and "Fermer" or "Abandonner", P.Bouton, w / 2, (h - LH.Bouton) / 2, IVOIRE, 255, TEXT_ALIGN_CENTER)
    end
    ab.DoClick = function()
        surface.PlaySound("ui/buttonclick.wav")
        if jeu and not jeu.fini then envoyer(3) end
        fermer()
    end
end

---------------------------------------------------------------- réseau
net.Receive("LPValise.Ouvrir", function()
    local ent = net.ReadEntity()
    local nb = math.min(net.ReadUInt(8), 12)
    local fils = {}
    for i = 1, nb do fils[i] = { couleur = net.ReadUInt(8) } end
    local couvercle = net.ReadBool()
    local coupes = {}
    for i = 1, nb do coupes[i] = net.ReadBool() end
    local regle = net.ReadUInt(2)
    local erreurs = net.ReadUInt(3)
    if not IsValid(ent) then return end
    ouvrir(ent, fils, couvercle, coupes, regle, erreurs)
end)

-- 1.3.0 : épreuve en cours
local NOMS = { "Séquence", "Interrupteurs", "Fréquence", "Fils" }
local TITRES = {
    "Mémorisez la séquence lumineuse, puis reproduisez-la dans le même ordre.",
    "Chaque interrupteur inverse son voyant ET ceux d'à côté. Allumez tous les voyants.",
    "Superposez votre signal (vert) à celui du détonateur (rouge), puis verrouillez.",
}
local AIDES = {
    "Clic gauche sur les voyants. Une erreur rejoue la séquence (−" .. cfg.Penalite .. " s).",
    "Clic gauche sur un interrupteur. Trop de manipulations = erreur et nouvelle combinaison.",
    "Molette ou glisser le curseur. Verrouiller sur un mauvais signal = erreur.",
}
net.Receive("LPValise.Module", function()
    local ent = net.ReadEntity()
    local typ, rang, total = net.ReadUInt(3), net.ReadUInt(3), net.ReadUInt(3)
    local m = { type = typ, rang = rang, total = total, nom = NOMS[typ] or "?", titre = TITRES[typ], aide = AIDES[typ] }
    if typ == 1 then
        m.manche, m.manches = net.ReadUInt(3), net.ReadUInt(3)
        local n = net.ReadUInt(4)
        m.seq = {}
        for i = 1, n do m.seq[i] = net.ReadUInt(3) + 1 end
        m.saisis, m.appuiT, m.lectureT = 0, {}, RealTime() + 0.7
    elseif typ == 2 then
        m.n, m.etat, m.coups, m.leviers = net.ReadUInt(3), net.ReadUInt(8), 0, {}
    elseif typ == 3 then
        m.cible, m.v, m.debutT = net.ReadUInt(7), 50, RealTime()
    else
        m.regle = net.ReadUInt(2)
    end
    if not jeu or jeu.ent ~= ent then return end
    local ancien = jeu.mod
    if ancien and ancien.type == 2 and typ == 2 and ancien.rang == rang then m.leviers = ancien.leviers end
    jeu.mod = m
    jeu.attente = false
    if typ == 4 then jeu.regle = m.regle end
end)

net.Receive("LPValise.Etat", function()
    local ent = net.ReadEntity()
    local code = net.ReadUInt(8)
    local idx = net.ReadUInt(8)
    if not jeu or jeu.ent ~= ent then return end
    jeu.attente = false
    local valeur = net.ReadUInt(8)
    if code == 1 then                               -- couvercle ouvert
        jeu.couvercle, jeu.couvercleT = true, RealTime()
        jeu.regle = valeur
    elseif code == 2 then                           -- vide
        jeu.couvercle, jeu.couvercleT = true, RealTime()
        jeu.fini, jeu.finT = "vide", RealTime() + 2
    elseif code == 3 then                           -- bon fil
        jeu.coupes[idx] = true
        son(cfg.Sons.Couper)
    elseif code == 4 then                           -- mauvais fil (valeur = erreurs ; 255 = fil piège)
        jeu.flash = RealTime()
        if valeur < 255 then jeu.erreurs = valeur end
        -- interrupteurs : après une erreur le serveur tire une nouvelle combinaison (compteur remis à zéro)
        if jeu.mod and jeu.mod.type == 2 then jeu.mod.coups = -1 jeu.mod.leviers = {} end
        son(cfg.Sons.Erreur)
    elseif code == 7 then                           -- mesure
        jeu.mesures[idx] = valeur
        jeu.mesureEnvoi, jeu.mesureIdx, jeu.mesureP = false, nil, 0
        son(cfg.Sons.Bip)
    elseif code == 12 then                          -- Simon : bon voyant
        if jeu.mod and jeu.mod.type == 1 then jeu.mod.saisis = jeu.mod.saisis + 1 end
    elseif code == 13 then                          -- Simon : erreur (la séquence va être rejouée)
        son(cfg.Sons.Erreur)
    elseif code == 14 then                          -- interrupteurs : nouvel état
        if jeu.mod and jeu.mod.type == 2 then jeu.mod.etat = valeur jeu.mod.coups = jeu.mod.coups + 1 end
    elseif code == 16 then                          -- épreuve réussie (la suivante arrive par LPValise.Module)
        jeu.reussiT = RealTime()
        son(cfg.Sons.Reussite)
    elseif code == 5 then                           -- désamorcée
        jeu.coupes[idx] = true
        son(cfg.Sons.Couper)
        son(cfg.Sons.Reussite)
        jeu.fini, jeu.finT = "ok", RealTime()
    else                                            -- fermé par le serveur
        fermer()
    end
end)

---------------------------------------------------------------- 1.4.0 : grand effet d'explosion (dessiné par chaque joueur)
-- Flash blanc selon la distance et la vue, lumière orange, boule de feu, champignon de fumée qui monte, anneau de
-- poussière au sol, débris incandescents. Matériaux du jeu de base (rien à télécharger). Coût : quelques centaines
-- de particules pendant ~12 s, seulement chez les joueurs à moins de Config.Explosion.Spectacle.
local flash = { t = -99, force = 0 }
local MAT_FEU, MAT_FUMEE, MAT_ETINCELLE = "effects/fire_cloud1", "particle/particle_smokegrenade", "effects/spark"

net.Receive("LPValise.Boum", function()
    local pos = net.ReadVector()
    local moi = LocalPlayer()
    if not IsValid(moi) then return end
    local dist = moi:EyePos():Distance(pos)
    -- flash : plus fort si proche et si on regarde vers l'explosion
    local vue = math.max(0, moi:GetAimVector():Dot((pos - moi:EyePos()):GetNormalized()))
    flash.t, flash.force = RealTime(), math.Clamp(1.15 - dist / 4000, 0, 1) * (0.35 + 0.65 * vue)

    local dl = DynamicLight(0x5A11)
    if dl then
        dl.pos, dl.r, dl.g, dl.b = pos + Vector(0, 0, 80), 255, 150, 60
        dl.brightness, dl.size, dl.decay, dl.dietime = 8, 2200, 1500, CurTime() + 2
    end

    local em = ParticleEmitter(pos, false)
    if not em then return end
    -- boule de feu
    for i = 1, 45 do
        local p = em:Add(MAT_FEU, pos + VectorRand() * 30 + Vector(0, 0, 30))
        if p then
            local v = VectorRand():GetNormalized() * math.Rand(250, 700)
            v.z = math.abs(v.z) * 0.8 + 120
            p:SetVelocity(v) p:SetAirResistance(140)
            p:SetDieTime(math.Rand(1.2, 2.4)) p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(90, 150)) p:SetEndSize(math.Rand(220, 340))
            p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-1, 1))
            p:SetColor(255, math.random(140, 210), 90)
        end
    end
    -- colonne et chapeau du champignon (fumée qui monte puis s'étale)
    for i = 1, 70 do
        local haut = i > 40
        local p = em:Add(MAT_FUMEE, pos + Vector(math.Rand(-60, 60), math.Rand(-60, 60), haut and 400 or math.Rand(20, 300)))
        if p then
            local v = haut and Vector(math.Rand(-1, 1), math.Rand(-1, 1), 0):GetNormalized() * math.Rand(120, 320) + Vector(0, 0, math.Rand(60, 140))
                or Vector(math.Rand(-40, 40), math.Rand(-40, 40), math.Rand(180, 420))
            p:SetVelocity(v) p:SetAirResistance(haut and 40 or 70) p:SetGravity(Vector(0, 0, haut and 8 or 20))
            p:SetDieTime(math.Rand(8, 12)) p:SetStartAlpha(math.random(190, 235)) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(110, 180)) p:SetEndSize(math.Rand(320, 520))
            p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.2, 0.2))
            local g = math.random(38, 70)
            p:SetColor(g, g, g)
        end
    end
    -- anneau de poussière au sol (onde de choc)
    for i = 1, 40 do
        local a = i / 40 * math.pi * 2
        local dir = Vector(math.cos(a), math.sin(a), 0)
        local p = em:Add(MAT_FUMEE, pos + dir * 40 + Vector(0, 0, 10))
        if p then
            p:SetVelocity(dir * math.Rand(900, 1400)) p:SetAirResistance(230)
            p:SetDieTime(math.Rand(4, 6)) p:SetStartAlpha(170) p:SetEndAlpha(0)
            p:SetStartSize(80) p:SetEndSize(math.Rand(260, 380))
            p:SetColor(120, 108, 92)
        end
    end
    -- débris incandescents projetés
    for i = 1, 50 do
        local p = em:Add(MAT_ETINCELLE, pos + Vector(0, 0, 30))
        if p then
            local v = VectorRand():GetNormalized() * math.Rand(500, 1300)
            v.z = math.abs(v.z) + 300
            p:SetVelocity(v) p:SetGravity(Vector(0, 0, -600)) p:SetCollide(true) p:SetBounce(0.3)
            p:SetDieTime(math.Rand(1.5, 3.5)) p:SetStartAlpha(255) p:SetEndAlpha(0)
            p:SetStartSize(math.Rand(4, 8)) p:SetEndSize(1) p:SetStartLength(math.Rand(20, 50)) p:SetEndLength(4)
            p:SetColor(255, 190, 110)
        end
    end
    em:Finish()
end)

hook.Add("HUDPaint", "LPValise.Flash", function()
    local dt = RealTime() - flash.t
    if dt > 1.6 or flash.force <= 0 then return end
    local a = flash.force * 255 * (dt < 0.12 and 1 or math.max(0, 1 - (dt - 0.12) / 1.48))
    surface.SetDrawColor(255, 246, 230, a)
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

