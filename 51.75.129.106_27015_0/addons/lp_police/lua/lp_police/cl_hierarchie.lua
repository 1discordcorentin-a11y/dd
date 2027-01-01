-- oink.industries
-- lua source: addons/lp_police/lua/lp_police/cl_hierarchie.lua
--[[-------------------------------------------------------------------------
    lp_police : page « Hiérarchie » de la tablette (client, 1.14.7)
    Tous les grades par corps (Police nationale, Commissaires, RAID) : insigne, comment on l'obtient,
    rôle (texte « role » de sh_config) et équipement débloqué (lu dans Config.Dotation : jamais recopié ici).
    Le grade de l'agent qui regarde est mis en avant. Aucune donnée demandée au serveur.
---------------------------------------------------------------------------]]
local H = LPHud
local T = LPPolice.TabletteUI
if not H or not T or not T.Constructeurs then return end
local U = LPPolice.UI
local C = U.C
local S = U.S
local cfg = LPPolice.Config

-- noms affichés des armes de service (sinon : nom de l'arme dans le jeu, sinon sa classe)
local NOMS = {
    swep_spray = "Bombe lacrymogène", tfa_ins2_m9_police = "Pistolet M9", tfa_ins2_ump45_police = "UMP-45",
    tfa_mwr_mp5_police = "MP5", tfa_ins2_m590o_police = "Fusil à pompe M590", lp_taser = "Taser", nc_taser_x26 = "Taser",
    lp_megaphone = "Mégaphone", lp_herse = "Herse", lp_belier = "Bélier", lp_radar = "Jumelles radar",
    bandage = "Bandages", tfa_ins2_glock_p80_police = "Pistolet Glock", heavy_shield = "Bouclier balistique",
    deployable_shield = "Bouclier déployable", realistic_hook = "Grappin", tfa_tear_launcher = "Lanceur lacrymogène",
    riot_shield = "Bouclier anti-émeute", tfa_csgo_flash = "Grenade aveuglante", lp_lbd = "LBD 40",
}
local function nomArme(classe)
    if NOMS[classe] then return NOMS[classe] end
    local w = weapons.GetStored(classe)
    return (w and w.PrintName and w.PrintName ~= "" and w.PrintName ~= "Scripted Weapon") and w.PrintName or classe
end

local CORPS = {
    { id = "police",      nom = "Police nationale" },
    { id = "commissaire", nom = "Commissaires" },
    { id = "raid",        nom = "RAID" },
}

-- équipement débloqué à un grade : { texte, armurerie }
local function debloque(corps, n)
    local l = {}
    local dot = cfg.Dotation and cfg.Dotation.Corps and cfg.Dotation.Corps[corps] or {}
    for _, d in ipairs(dot) do
        if (d.grade or 1) == n then
            l[#l + 1] = { t = nomArme(d.arme), arm = d.armurerie == true }
        end
    end
    return l
end

local function obtention(corps, g, n)
    if g.staff then return "Nommé par la direction du serveur", C.Rouge end
    if g.auto then return g.auto == 0 and "Grade d'entrée" or (g.auto .. " h de service"), C.Vert end
    if g.promo then
        if corps == "raid" then return "Promotion par le Chef du RAID", C.Ambre end
        return corps == "police" and "Promotion par un officier" or "Promotion par la direction", C.Ambre   -- 1.22.0
    end
    if n == 1 then return "Grade d'entrée", C.Vert end
    return "", C.Gris
end

local function insigne(corps, g)
    if g.logo then return U.Mat("lp_police/specialites/" .. g.logo .. ".png") end
    if g.insigne then return U.Mat("lp_police/grades/" .. g.insigne .. ".png") end
    if corps == "raid" then return U.Mat("lp_police/specialites/raid.png") end
end

-- découpe une liste de pastilles en lignes ; renvoie les lignes { {x, w, item} } et la hauteur
local function rangerPastilles(items, largeur, police)
    local lignes, ligne, x = {}, {}, 0
    for _, it in ipairs(items) do
        local w = H.Largeur(it.t, police) + S(it.arm and 92 or 24)
        if x > 0 and x + w > largeur then lignes[#lignes + 1] = ligne ligne, x = {}, 0 end
        ligne[#ligne + 1] = { x = x, w = w, it = it }
        x = x + w + S(6)
    end
    if #ligne > 0 then lignes[#lignes + 1] = ligne end
    return lignes
end

local function pageHierarchie(p)
    T.Outils.entete(p, "Hiérarchie", "Grades, comment les obtenir et ce qu'ils débloquent · promotions par les officiers et la direction")
    local P, LH = U.P, U.LH
    local moiCorps = LPPolice.Corps(LocalPlayer())
    local moiGrade = LocalPlayer():GetNW2Int("LPPol_GradeNum", 0)
    local onglet = moiCorps or "police"
    p.Paint = function(self, w) self.PaintEntete(w) end

    local onglets = vgui.Create("EditablePanel", p)
    onglets:SetPos(0, S(58))
    onglets:SetTall(S(32))
    for _, c in ipairs(CORPS) do
        if cfg.Grades[c.id] then
            local o = vgui.Create("DButton", onglets)
            o:SetText("")
            o:Dock(LEFT)
            o:DockMargin(0, 0, S(6), 0)
            o:SetWide(H.Largeur(c.nom, P.Gras) + S(28))
            o.v = 0
            o.Paint = function(self, w, h)
                self.v = U.Approche(self.v, onglet == c.id and 1 or (self:IsHovered() and 0.25 or 0), 14)
                H.Boite(0, 0, w, h, h / 2, H.Melange(C.Champ, C.Blanc, self.v * 0.92))
                H.Texte(c.nom, P.Gras, w / 2, (h - LH.Gras) / 2, H.Melange(C.Gris, { 17, 17, 17 }, self.v), 255, 1)
            end
            o.DoClick = function() onglet = c.id p:Remplir() surface.PlaySound("ui/buttonclick.wav") end
        end
    end

    local liste = U.Defilement(p)
    liste:SetPos(0, S(102))
    p.PerformLayout = function(self, w, h)
        onglets:SetWide(w)
        liste:SetSize(w, h - S(102))
    end

    -- encadré de bas de liste (texte libre)
    local function note(rang, titre, lignes, couleur)
        local l = liste:Add("DPanel")
        l:Dock(TOP) l:DockMargin(0, S(6), S(8), S(4))
        l:SetTall(S(20) + LH.Label + S(8) + #lignes * (LH.Petit + S(4)) + S(10))
        U.Echelonner(l, rang)
        l.Paint = function(self, w, h)
            local pr = U.Progression(self)
            local a, dx = 255 * pr, (1 - pr) * S(14)
            H.BoiteBord(dx, 0, w - dx, h, S(12), C.Fond, C.Bord, a)
            H.Texte(titre, P.Label, dx + S(16), S(14), couleur or C.Doux, a)
            local y = S(14) + LH.Label + S(8)
            for _, t in ipairs(lignes) do
                H.Texte(H.Couper(t, P.Petit, w - dx - S(32)), P.Petit, dx + S(16), y, C.Gris, a)
                y = y + LH.Petit + S(4)
            end
        end
    end

    function p:Remplir()
        liste:Clear()
        local grades = cfg.Grades[onglet] or {}
        local largeur = p:GetWide() - S(8)
        local txtW = largeur - S(96) - S(24)
        local rang = 0
        for n, g in ipairs(grades) do
            rang = rang + 1
            if g.section then
                -- 1.22.0 : titre du corps (encadrement et application, commandement, conception et direction)
                local t = liste:Add("DPanel")
                t:Dock(TOP) t:SetTall(LH.Label + S(16)) t:DockMargin(S(4), n > 1 and S(8) or 0, S(8), S(2))
                local titre = g.section
                t.Paint = function(_, w, h)
                    H.Boite(0, (h - S(10)) / 2, S(3), S(10), S(1), C.Bleu)
                    H.Texte(titre, P.Label, S(12), (h - LH.Label) / 2, C.BleuC)
                end
            end
            local items = debloque(onglet, n)
            if n == 1 and #items > 0 then
                -- grade d'entrée : l'équipement de base de tout le corps
                for _, it in ipairs(items) do it.base = true end
            end
            local lignes = rangerPastilles(items, txtW, P.Petit)
            local role = g.role and H.Couper(g.role, P.Petit, txtW) or nil
            local haut = S(16) + LH.Moyen + S(6) + (role and (LH.Petit + S(8)) or 0)
                + (#lignes > 0 and (LH.Label + S(6) + #lignes * S(28)) or 0) + S(14)
            haut = math.max(haut, S(96))
            local obt, obtC = obtention(onglet, g, n)
            local moi = onglet == moiCorps and n == moiGrade
            local mat = insigne(onglet, g)

            local l = liste:Add("DPanel")
            l:Dock(TOP) l:SetTall(haut) l:DockMargin(0, 0, S(8), S(6))
            U.Echelonner(l, rang)
            l.Paint = function(self, w, h)
                local pr = U.Progression(self)
                local a, dx = 255 * pr, (1 - pr) * S(14)
                H.BoiteBord(dx, 0, w - dx, h, S(12), moi and H.Melange(C.Carte, C.Bleu, 0.12) or C.Carte, moi and C.Bleu or C.Bord, a)
                -- insigne (ou sigle en attendant le téléchargement de l'image)
                local ix, iy, is = dx + S(18), S(16), S(60)
                mat = mat or insigne(onglet, g)
                if mat then
                    U.Image(mat, ix, iy, is, is, a)
                    if onglet == "raid" and not g.logo then U.MarqueRaid(ix, iy, is, a) end   -- 1.14.21
                else
                    H.Boite(ix, iy, is, is, S(10), C.Champ, a)
                    H.Texte(g.court or "", P.Gras, ix + is / 2, iy + (is - LH.Gras) / 2, C.Texte, a, 1)
                end
                H.Texte(n .. "", P.Label, ix + is / 2, iy + is + S(6), C.Doux, a, 1)
                -- titre
                local x0 = dx + S(96)
                local y = S(14)
                local nx = H.Texte(LPPolice.NomGrade(onglet, n), P.Moyen, x0, y, onglet == "raid" and C.Blanc or C.Texte, a)
                H.Texte(g.court or "", P.Label, x0 + nx + S(10), y + (LH.Moyen - LH.Label) / 2, C.Doux, a)
                if obt ~= "" then
                    local ow = H.Largeur(obt, P.Label) + S(20)
                    local ox = w - S(16) - ow
                    if moi then
                        local mw = H.Largeur("TON GRADE", P.Label) + S(20)
                        H.Boite(ox - mw - S(6), y, mw, S(22), S(11), C.Bleu, a)
                        H.Texte("TON GRADE", P.Label, ox - mw - S(6) + mw / 2, y + (S(22) - LH.Label) / 2, C.Blanc, a, 1)
                    end
                    H.Boite(ox, y, ow, S(22), S(11), { obtC[1] * 0.25, obtC[2] * 0.25, obtC[3] * 0.25 }, a)
                    H.Texte(obt, P.Label, ox + ow / 2, y + (S(22) - LH.Label) / 2, obtC, a, 1)
                end
                y = y + LH.Moyen + S(6)
                if role then
                    H.Texte(role, P.Petit, x0, y, C.Gris, a)
                    y = y + LH.Petit + S(8)
                end
                if #lignes > 0 then
                    H.Texte(n == 1 and "ÉQUIPEMENT DE BASE" or "DÉBLOQUE", P.Label, x0, y, C.Doux, a)
                    y = y + LH.Label + S(6)
                    for _, ligne in ipairs(lignes) do
                        for _, c in ipairs(ligne) do
                            local px = x0 + c.x
                            H.Boite(px, y, c.w, S(22), S(11), C.Champ, a)
                            H.Texte(c.it.t, P.Petit, px + S(12), y + (S(22) - LH.Petit) / 2, C.Texte, a)
                            if c.it.arm then
                                local aw = S(64)
                                H.Boite(px + c.w - aw - S(4), y + S(3), aw, S(16), S(8), C.AmbreF or C.Fond, a)
                                H.Texte("armurerie", P.Label, px + c.w - aw / 2 - S(4), y + S(3) + (S(16) - LH.Label) / 2, C.Ambre, a, 1)
                            end
                        end
                        y = y + S(28)
                    end
                end
            end
        end

        -- encadrés propres à chaque corps
        if onglet == "police" then
            local spe = {
                "Avec une spécialité (BAC, CMP, PJ), bombe lacrymogène dès le premier grade.",
                "LBD 40, lanceur lacrymogène et armes longues : à partir de Brigadier, pour tous, à l'armurerie.",
            }
            for _, id in ipairs(cfg.OrdreSpecialites or {}) do
                local def = cfg.Specialites[id]
                local eq = cfg.Dotation and cfg.Dotation.Specialites and cfg.Dotation.Specialites[id]
                if def and def.corps == "police" then
                    local noms = {}
                    for i, c in ipairs(eq or {}) do noms[i] = nomArme(c) end
                    local t = def.nom .. (#noms > 0 and (" : " .. table.concat(noms, ", ")) or (def.passif and " : mention sur la fiche, sans équipement" or ""))
                    spe[#spe + 1] = t
                end
            end
            spe[#spe + 1] = "La direction nomme un chef pour la BAC, la CMP et la PJ."
            note(rang + 1, "SPÉCIALITÉS (EN PLUS DU GRADE)", spe, C.BleuC)
            note(rang + 2, "MONTÉE EN GRADE", {
                "Jusqu'à Gardien de la paix : automatique, selon les heures passées en service.",
                "À partir de Brigadier : promotion par un officier (tablette, page Effectifs).",
                "Un officier donne les grades jusqu'à un grade sous le sien ; Lieutenant stagiaire : jusqu'à Brigadier-chef.",
                "Mise à pied : par les officiers (Lieutenant stagiaire : 6 h au plus). Blacklist du métier : Commandant et plus.",
                "Spécialités et chefs de spécialité : attribués par un Capitaine, un Commandant ou la direction.",
                "Les armes « armurerie » se prennent au commissariat, elles ne sont pas données à l'apparition.",
            }, C.Ambre)
        elseif onglet == "commissaire" then
            note(rang + 1, "DIRECTION", {
                "Les commissaires (métier sur liste blanche) dirigent la police : promotions, rétrogradations,",
                "nomination des chefs de spécialité, déclenchement du plan Vigipirate.",
                "Équipement : celui d'un Capitaine, armes longues au choix à l'armurerie.",
            }, C.Ambre)
        elseif onglet == "raid" then
            note(rang + 1, "CHEF DU RAID", {
                "Métier sur liste blanche : dirige le RAID, promeut et rétrograde ses opérateurs jusqu'à Commandant,",
                "attribue les spécialités (tireur de haute précision, négociateur, médecin) et peut déclencher le plan Vigipirate.",
                "Arsenal du RAID : grenades aveuglantes et armes à prendre au commissariat.",
            }, C.Ambre)
            note(rang + 2, "GRADES DU RAID", {
                "Le RAID garde sa propre grille de 9 grades, sur une fiche RAID à part : toujours affichés « · RAID », en blanc,",
                "avec le logo du RAID sur l'insigne. Un grade RAID ne change rien au grade PN du personnage, et inversement.",
                "Pas de montée au temps de service : promotions et rétrogradations par le Chef du RAID seulement.",
            }, C.Blanc)
        end
    end
    p:Remplir()
end

T.Constructeurs.hierarchie = pageHierarchie

