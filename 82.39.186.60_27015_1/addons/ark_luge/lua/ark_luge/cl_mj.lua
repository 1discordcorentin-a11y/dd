-- oink.industries
-- lua source: addons/ark_luge/lua/ark_luge/cl_mj.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────

-- LA COLONNE DE L'ANIMATEUR : mise, places, délai, partage ; ouvrir, lancer, annuler. Le serveur revérifie tout.

if SERVER then return end

local L = ARK_LUGE
local S, COL, PH, K = L.S, L.COL, L.PHASE, L.COURSE
local GA, DR, CE, HA = TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP

-- gardés d'une ouverture à l'autre, le temps de la soirée
local R = { mise = 200, places = 8, delai = 180, parts = 1 }
local PARTS = { { 60, 25, 15 }, { 50, 30, 20 }, { 70, 20, 10 }, { 100, 0, 0 } }

local function Duree(s) return s < 60 and (s .. " s") or string.format("%d min%s", math.floor(s / 60), s % 60 > 0 and " " .. (s % 60) or "") end

--- Un réglage : moins, valeur, plus. Maintenu, il défile.
local function Reglage(parent, nom, cle, mini, maxi, pas, texte)
    local p = vgui.Create("EditablePanel", parent)
    p:SetSize(parent:GetWide(), S(40))
    function p:Paint(w, h)
        L.Ecrire(isfunction(nom) and nom() or nom, "ARK_Luge_Corps", 0, h / 2 - 1, COL.MUET, GA, CE)
        L.Ecrire(texte(R[cle]), "ARK_Luge_Chiffre", w - S(84), h / 2 - 1, COL.TEXTE, CE, CE)
    end
    local function Changer(sens)
        local v, maxi = R[cle], isfunction(maxi) and maxi() or maxi
        R[cle] = math.Clamp((sens > 0 and math.floor(v / pas) or math.ceil(v / pas)) * pas + sens * pas, mini, maxi)
    end
    for _, sens in ipairs({ -1, 1 }) do
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetSize(S(32), S(32))
        b:SetPos(sens < 0 and p:GetWide() - S(168) or p:GetWide() - S(32), S(4))
        function b:Paint(w, h)
            local UI = ARK_UI
            if UI then UI.Draw(S(6), 0, 0, w, h, L.C(COL.BLANC, self:IsHovered() and 34 or 16)) end
            L.Ecrire(sens < 0 and "-" or "+", "ARK_Luge_Moyen", w / 2, h / 2 - 1, COL.TEXTE, CE, CE)
            return true
        end
        function b:OnDepressed() Changer(sens) surface.PlaySound("ark_peche/ui_clic.wav") self.suite = RealTime() + 0.4 end
        function b:Think()
            if self:IsDown() and RealTime() > (self.suite or 0) then Changer(sens) self.suite = RealTime() + 0.05 end
        end
    end
    return p
end

-- ce que l'animateur doit savoir, selon le moment
local NOTES = {
    [PH.INSCRIPTION] = {
        "Départ automatique à la fin du délai.",
        "Moins de deux inscrits : tout est rendu.",
        "",
        "La croix retire un inscrit et le rembourse.",
        "",
        "Au départ, un inscrit mort, menotté,",
        "en combat ou en cellule est remboursé.",
    },
    [PH.DEPART] = { "Les coureurs sont sur la grille." },
    [PH.COURSE] = {
        "La course se ferme peu après le premier",
        "arrivé, ou au bout du temps maximal.",
        "",
        "La croix exclut un coureur et lui rend",
        "sa mise.",
        "",
        "Annuler rend toutes les mises et ramène",
        "chacun là où il était.",
    },
    [PH.PODIUM] = { "Les gains sont versés.", "Prochaine course dans quelques secondes." },
}

--- Les trois interrupteurs du staff, dans l'entête : ils suivent l'état réel du serveur.
function L.Interrupteurs(parent, w)
    local p = vgui.Create("EditablePanel", parent)
    p:SetSize(w, S(34))
    for i, q in ipairs({ { "Course", 0, L.Actif }, { "Patins", 1, L.PatinsOuverts }, { "Cases", 2, L.KartPermis } }) do
        local lw = (w - S(24)) / 3
        local b = vgui.Create("DButton", p)
        b:SetText("")
        b:SetSize(lw, S(34))
        b:SetPos((i - 1) * (lw + S(12)), 0)
        function b:Paint(bw, bh)
            local UI = ARK_UI
            local oui = q[3]()
            self.pos = Lerp(math.min(1, RealFrameTime() * 14), self.pos or (oui and 1 or 0), oui and 1 or 0)
            local iw, ih = S(38), S(20)
            local ix, iy = bw - iw - S(10), (bh - ih) / 2
            UI.Draw(S(8), 0, 0, bw, bh, L.C(COL.BLANC, self:IsHovered() and 24 or 12))
            UI.Draw(ih / 2, ix, iy, iw, ih, L.C(COL.BLANC, 34))
            UI.Draw(ih / 2, ix, iy, iw, ih, L.C(COL.GLACE, 215 * self.pos))
            UI.Draw(ih / 2 - S(3), ix + S(3) + (iw - ih) * self.pos, iy + S(3), ih - S(6), ih - S(6), L.C(COL.BLANC, 245))
            local txt = (self.sur or 0) > RealTime() and "Sûr ?" or q[1]
            L.Ecrire(txt, "ARK_Luge_Corps", S(12), bh / 2 - 1, oui and COL.TEXTE or COL.MUET, GA, CE)
            return true
        end
        function b:DoClick()
            surface.PlaySound("ark_peche/ui_clic.wav")
            local oui = not q[3]()
            -- éteindre pendant une course l'annule pour tout le monde : un second clic confirme
            if not oui and (q[2] == 0 or q[2] == 2 and L.Etat.kart) and L.Etat.phase ~= PH.FERMEE and (self.sur or 0) < RealTime() then
                self.sur = RealTime() + 3
                return
            end
            self.sur = 0
            L.DemanderMJ(L.MJ.ALLUMER, function() net.WriteUInt(q[2], 2) net.WriteBool(oui) end)
        end
    end
    return p
end

function L.ColonneMJ(parent, grille)
    local c = vgui.Create("EditablePanel", parent)
    function c:Paint(w, h)
        surface.SetDrawColor(COL.FILET)
        surface.DrawRect(-S(18), 0, 1, h)
        L.Ecrire("Animation", "ARK_Luge_Fort", 0, 0, COL.TEXTE, GA, HA)
        if not L.Actif() then
            L.Ecrire("La course est éteinte : le comptoir", "ARK_Luge_Petit", 0, S(34), COL.MUET, GA, HA)
            L.Ecrire("n'est pas sur la map.", "ARK_Luge_Petit", 0, S(54), COL.MUET, GA, HA)
        elseif grille == 0 then
            L.Ecrire("Aucune piste sur cette map.", "ARK_Luge_Petit", 0, S(34), COL.ROUGE, GA, HA)
        end
        for i, t in ipairs(NOTES[L.Etat.phase] or {}) do L.Ecrire(t, "ARK_Luge_Petit", 0, S(34) + (i - 1) * S(20), COL.MUET, GA, HA) end
    end
    function c:Construire()
        local y, w = S(34), self:GetWide()
        local maxi = grille > 0 and grille or K.PLACES_MAX
        R.places, R.mise = math.min(R.places, maxi), math.min(R.mise, L.MiseMax())
        local lignes = {
            Reglage(self, function() return L.MiseMax() > 0 and "Mise" or "Sans mise" end, "mise", 0, L.MiseMax, 50, function(v) return v == 0 and "gratuit" or L.Ryos(v) end),
            Reglage(self, "Places", "places", K.PLACES_MIN, maxi, 1, tostring),
            Reglage(self, "Départ dans", "delai", K.DELAI_MIN, K.DELAI_MAX, 30, Duree),
        }
        for _, l in ipairs(lignes) do l:SetPos(0, y) y = y + S(44) end
        local parts = {}
        for i, p in ipairs(PARTS) do
            local b = vgui.Create("DButton", self)
            b:SetText("")
            b:SetSize((w - S(8)) / 2, S(34))
            b:SetPos((i - 1) % 2 * ((w - S(8)) / 2 + S(8)), y + S(30) + math.floor((i - 1) / 2) * S(42))
            local txt = p[1] == 100 and "Tout au 1er" or table.concat(p, " / ")
            function b:Paint(bw, bh)
                local UI = ARK_UI
                local sel = R.parts == i
                if UI then
                    UI.Draw(S(6), 0, 0, bw, bh, L.C(COL.BLANC, sel and 30 or (self:IsHovered() and 22 or 12)))
                    if sel then UI.Out(S(6), 0, 0, bw, bh, L.C(COL.GLACE, 170), 1) end
                end
                L.Ecrire(txt, "ARK_Luge_Chiffre", bw / 2, bh / 2 - 1, sel and COL.TEXTE or COL.MUET, CE, CE)
                return true
            end
            function b:DoClick() R.parts = i surface.PlaySound("ark_peche/ui_clic.wav") end
            parts[i] = b
        end
        local tp = vgui.Create("EditablePanel", self)
        tp:SetSize(w, S(26))
        tp:SetPos(0, y + S(4))
        function tp:Paint(_, h) L.Ecrire("Partage du pot", "ARK_Luge_Corps", 0, h / 2 - 1, COL.MUET, GA, CE) end

        local bh, bas = S(46), self:GetTall()
        local ouvrir = L.Bouton(self, "Ouvrir les inscriptions", "or", function()
            local p = PARTS[R.parts]
            L.DemanderMJ(L.MJ.OUVRIR, function()
                net.WriteUInt(R.mise, 16)
                net.WriteUInt(R.places, 5)
                net.WriteUInt(R.delai, 10)
                for i = 1, 3 do net.WriteUInt(p[i], 7) end
            end)
        end)
        ouvrir:SetSize(w, bh)
        ouvrir:SetPos(0, bas - bh)
        local lancer = L.Bouton(self, "Lancer maintenant", "or", function() L.DemanderMJ(L.MJ.LANCER) end)
        lancer:SetSize(w, bh)
        lancer:SetPos(0, bas - bh * 2 - S(10))
        local annuler = L.Bouton(self, "Annuler et tout rendre", "rouge", function(b)
            -- un second clic confirme : la course de tout le monde s'arrête
            if (b.sur or 0) < RealTime() then
                b.sur = RealTime() + 3
                return
            end
            b.sur = 0
            L.DemanderMJ(L.MJ.ANNULER)
        end)
        annuler.texte = function() return (annuler.sur or 0) > RealTime() and "Clique encore pour annuler" or "Annuler et tout rendre" end
        annuler:SetSize(w, bh)
        annuler:SetPos(0, bas - bh)
        function self:Think()
            local ph = L.Etat.phase
            local libre = ph == PH.FERMEE and L.Actif() and grille > 0
            ouvrir:SetVisible(libre)
            lancer:SetVisible(ph == PH.INSCRIPTION)
            lancer:SetEnabled(#L.Etat.inscrits >= K.PLACES_MIN)
            annuler:SetVisible(ph ~= PH.FERMEE and ph ~= PH.PODIUM)
            for _, x in ipairs(lignes) do x:SetVisible(libre) end
            for _, x in ipairs(parts) do x:SetVisible(libre) end
            tp:SetVisible(libre)
        end
    end
    return c
end

