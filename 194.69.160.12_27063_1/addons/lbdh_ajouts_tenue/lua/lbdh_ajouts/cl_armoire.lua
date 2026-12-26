-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/lbdh_ajouts/cl_armoire.lua
--[[
    LBDH - Ajouts de tenue dans l'armoire (closetter, « points sur le soldat »).
    Chaque groupe d'insignes devient un point de l'armoire pose ou va l'insigne ; les decorations (rubans, badges) sont
    reunies sous UN point « Décorations » (une vignette par decoration, on la porte ou non), et chaque decoration portee
    qui a des agrafes recoit son point « Agrafes … ». Les vignettes montrent la piece seule. Ne sont proposees que les
    pieces qui vont avec ce que porte le soldat : la variante suit le vetement (sh_ajouts.lua).
    L'armoire appelle ces fonctions si LBDH_Ajouts.Armoire existe (dependance souple dans les deux sens) ; la tenue de
    l'armoire porte en plus aj = { [groupe] = numero brut }.
]]

local math = math
local AJ = LBDH_Ajouts
local AR = AJ.Armoire or {}
AJ.Armoire = AR

-- place du point (ordre de l'armoire : < 10 tete, < 30 poitrine et bras), camera de la vignette (lacet : 0 = de face,
-- 90 = cote gauche du soldat) et glyphe
local GROUPES = {
    ["Insigne de branche"] = { ordre = 21, lacet = 10, glyphe = "etoile" },
    ["Badge de tir"] = { ordre = 23, lacet = 15, glyphe = "medaille" },
    ["Barrette de tir"] = { ordre = 24, lacet = 15, glyphe = "medaille" },
    ["Grade (chemise)"] = { ordre = 25, lacet = 15, glyphe = "medaille" },
    ["Ecusson (chemise)"] = { ordre = 26, lacet = 75, glyphe = "etoile" },
    ["Barrettes outre-mer"] = { ordre = 27, lacet = 80, glyphe = "etoile" },
}
-- moins de points (28/10, son retour) : le badge de tir rejoint les Badges ; barrettes de tir et outre-mer = un point
local AVEC_BADGES = { ["Badge de tir"] = true }
local BARRETTES = { ["Barrette de tir"] = true, ["Barrettes outre-mer"] = true }

local function Cat(modele) return AJ.Catalogue[string.lower(modele or "")] end
-- modele, bodygroup et valeur d'une entree : piece de la veste longue (e.v) sur le modele annexe du groupe
local function Chemin(cat, g, e)
    if e and e.v then return cat[AJ.Annexes[g.vm]], g.vbg end
    -- 17/11 : un groupe peut vivre sur n'importe quel modele annexe (Air Medal : modele 4, celui de la veste longue)
    return AJ.Annexes[g.modele or 1] and cat[AJ.Annexes[g.modele]] or cat.ajouts, g.bg
end

-- choix bruts du joueur pour la tenue qu'il porte (nil si la tenue n'a pas d'ajouts)
function AR.ChoixBruts(ply)
    local _, cat, vals = AJ.ChoixDe(ply)
    if not cat or not AJ.ModeleExiste(cat.ajouts) then return nil end
    return vals
end

-- valeur (adaptee au vetement) portee dans la tenue `t` pour le groupe
local function Porte(t, a, ctx)
    return AJ.Variante(a.g, (t.aj or {})[a.i] or 0, ctx)
end

local function PremiereQuiVa(g, ctx)
    for k, e in ipairs(g.entrees) do if AJ.Va(e, ctx) then return k end end
    return 0
end

-- numero de l'entree (variante k, agrafe `agrafe`) sur la vareuse : Variante() la bascule sur la chemise au besoin
local function Entree(g, k, agrafe)
    for n, e in ipairs(g.entrees) do
        if e.k == k and e.agrafe == agrafe and e.si == "vareuse" then return n end
    end
    return 0
end

-- un seul point par piece portee sur la vareuse ET sur la chemise / veste longue (28/10 soir, son retour : « 2 onglets
-- grade, fais un sous-onglet grade chemise, veste longue dans l'onglet grade » ; 29/10 : « rassembler les ecussons dans
-- la meme categorie ») : l'armoire nous laisse le bodygroup de la tenue (piece de la vareuse) quand la tenue a la meme
-- piece pour la chemise / veste longue ; les deux vont sous un point a sous-onglets
local FUSIONS = {
    { aj = "Grade (chemise)", bgs = { rank = true }, champ = "lbdh_grRang", nom = "Grade", ordre = 20, glyphe = "medaille",
      vide = "Sans grade", rien = "Comme la vareuse", repli = "Grade" },
    { aj = "Ecusson (chemise)", bgs = { patch = true, patchinsignia = true }, champ = "lbdh_grPatch", nom = "Écussons", ordre = 50,
      glyphe = "etoile", vide = "Sans écusson", rien = "Aucun", repli = "Écusson" },
}

function AR.Absorber(fr, groupes, modele)
    for _, f in ipairs(FUSIONS) do fr[f.champ] = nil end
    local cat = Cat(modele)
    if not cat then return groupes end
    -- sans les modeles d'ajouts (contenu pas encore recu), pas de point a sous-onglets : on rend les bodygroups
    if not AJ.ModeleExiste(cat.ajouts) then return groupes end
    for _, f in ipairs(FUSIONS) do
        local avec = false
        for _, g in ipairs(cat.groupes) do if g.id == f.aj then avec = true end end
        if avec then
            local reste = {}
            for _, gr in ipairs(groupes) do
                if not fr[f.champ] and f.bgs[string.lower(gr.g.name or "")] then fr[f.champ] = gr else reste[#reste + 1] = gr end
            end
            groupes = reste
        end
    end
    return groupes
end

local function Fusion(fr, g)
    for _, f in ipairs(FUSIONS) do if g.id == f.aj and fr[f.champ] then return f end end
end

-- un point par groupe d'insignes, un point « Décorations », un point « Agrafes » par decoration portee
function AR.Points(fr)
    local cat = Cat(fr.tenue and fr.tenue.modele)
    if not cat or not AJ.ModeleExiste(cat.ajouts) then return {} end
    -- le serveur n'enregistre les ajouts que pour soi : pas de points sur l'armoire d'un autre joueur (admin)
    if fr.ply ~= LocalPlayer() then return {} end
    local G = LDT_Closetter.Pieces.Glyphes
    local pts, decos, badges, barrettes = {}, {}, {}, {}
    for i, g in ipairs(cat.groupes) do
        local a = { i = i, g = g, cat = cat }
        if (g.decoration and string.find(g.id, "Badge", 1, true)) or AVEC_BADGES[g.id] then
            badges[#badges + 1] = a
        elseif g.decoration then
            decos[#decos + 1] = a
        elseif BARRETTES[g.id] then
            barrettes[#barrettes + 1] = a
        elseif Fusion(fr, g) then
            local f = Fusion(fr, g)
            pts[#pts + 1] = { ajout = a, rang = fr[f.champ], fusion = f, nom = f.nom, ordre = f.ordre, glyphe = G[f.glyphe] or G.etoile }
        else
            local d = GROUPES[g.id] or { ordre = g.ordre, lacet = g.lacet, glyphe = g.glyphe }   -- tenues allemandes : place lue dans le catalogue
            pts[#pts + 1] = { ajout = a, nom = g.titre, ordre = d.ordre or 28, glyphe = G[d.glyphe or "etoile"] or G.etoile }
        end
    end
    if #decos > 0 then
        pts[#pts + 1] = { ajoutMulti = decos, cat = cat, nom = "Décorations", ordre = 50, glyphe = G.medaille }
        pts[#pts + 1] = { ajoutMulti = decos, agrafes = true, cat = cat, nom = "Agrafes", ordre = 51, glyphe = G.medaille }
    end
    if #badges > 0 then pts[#pts + 1] = { ajoutMulti = badges, badges = true, cat = cat, nom = "Badges", ordre = 53, glyphe = G.etoile } end
    if #barrettes > 0 then pts[#pts + 1] = { ajoutMulti = barrettes, barrettes = true, cat = cat, nom = "Barrettes", ordre = 24, glyphe = G.medaille } end
    return pts
end

-- decorations portees qui ont des agrafes : { { a, e (entree portee), v } }
local function AvecAgrafes(point, tenue, ctx)
    local out = {}
    for _, a in ipairs(point.ajoutMulti) do
        local v = Porte(tenue, a, ctx)
        local e = a.g.entrees[v]
        if e then
            local n = 0
            for _, x in ipairs(a.g.entrees) do if x.k == e.k and x.si == "vareuse" then n = n + 1 end end
            if n > 1 then out[#out + 1] = { a = a, e = e, v = v } end
        end
    end
    return out
end

-- piece du modele d'ajouts / de decorations pour une entree
local function Piece(cat, g, v)
    local PZ = LDT_Closetter.Pieces
    local e = g.entrees[v]
    if not e then return nil end
    local chemin, bg = Chemin(cat, g, e)
    if not chemin then return nil end
    return PZ.Obtenir(chemin, bg, e.bgv or v, 0)
end

-- ancrage du point sur le soldat ; nil = pas de point (rien ne va avec ce que porte le soldat, decoration non portee)
function AR.Ancre(ent, tenue, p)
    local PZ = LDT_Closetter.Pieces
    local ctx = AJ.Contexte(ent, tenue.bg)
    if p.ajoutMulti then
        if p.agrafes then
            local l = AvecAgrafes(p, tenue, ctx)
            if #l == 0 then return nil end
            local pc = Piece(p.cat, l[1].a.g, l[1].v)
            if pc and pc.centre then return PZ.Position(ent, pc) + Vector(0, 0, -1.5) end
            return PZ.Repli(ent, "Décorations", 55) + Vector(0, 0, -2)
        end
        for _, a in ipairs(p.ajoutMulti) do
            local v = Porte(tenue, a, ctx)
            if v > 0 then
                local pc = Piece(p.cat, a.g, v)
                if pc and pc.centre then return PZ.Position(ent, pc) end
            end
        end
        if p.barrettes then
            -- rien de porte : la premiere barrette qui va avec le vetement ; aucune ne va = pas de point
            for _, a in ipairs(p.ajoutMulti) do
                local v = PremiereQuiVa(a.g, ctx)
                local pc = v > 0 and Piece(p.cat, a.g, v)
                if pc and pc.centre then return PZ.Position(ent, pc) end
            end
            return nil
        end
        return PZ.Repli(ent, "Décorations", 55) + (p.badges and Vector(0, 0, -4) or Vector(0, 0, 0))
    end
    if p.rang then
        -- piece portee : celle de la chemise / veste longue s'il y en a une, sinon celle de la vareuse
        local v = Porte(tenue, p.ajout, ctx)
        local pc = v > 0 and Piece(p.ajout.cat, p.ajout.g, v)
        if pc and pc.centre then return PZ.Position(ent, pc) end
        local gr = p.rang
        local bv = tenue.bg[gr.g.id] or 0
        if bv ~= gr.vide then
            pc = PZ.Obtenir(ent:GetModel(), gr.g.id, bv, gr.vide or PZ.Autres(gr.g.num, bv))
            if pc and pc.centre then return PZ.Position(ent, pc) end
        end
        return PZ.Repli(ent, p.fusion.repli, p.ordre)
    end
    local a = p.ajout
    local v = Porte(tenue, a, ctx)
    if v == 0 then
        v = PremiereQuiVa(a.g, ctx)
        if v == 0 then return nil end
    end
    local pc = Piece(a.cat, a.g, v)
    if pc and pc.centre then return PZ.Position(ent, pc) end
    if pc and pc.rien then return nil end
    return PZ.Repli(ent, p.nom, p.ordre)
end

-- prepare les ajouts de la tenue sur `ent` (le soldat de l'armoire) : modeles colles par bonemerge et regles ;
-- `porteur` garde les modeles. A appeler avant ent:DrawModel(), puis AR.Dessiner apres.
function AR.Avant(porteur, ent, tenue)
    porteur.lbdh_ajPret = nil
    -- en chemise, pas de grade d'epaule (11/11) : retire le temps du dessin, remis dans AR.Dessiner
    if not porteur.lbdh_rangMasque then
        local id, v = AJ.MasquerRang(ent)
        if id then porteur.lbdh_rangMasque = { ent, id, v } end
    end
    if not tenue.aj then return end
    local cat = Cat(ent:GetModel())
    if not cat then return end
    local csm = porteur.lbdh_aj
    if not IsValid(csm) or csm.lbdh_chemin ~= cat.ajouts then
        AJ.Detruire(csm)
        porteur.lbdh_aj = nil
        if not AJ.ModeleExiste(cat.ajouts) then return end
        csm = ClientsideModel(cat.ajouts, RENDERGROUP_OPAQUE)
        if not IsValid(csm) then return end
        csm:SetNoDraw(true)
        csm.lbdh_chemin = cat.ajouts
        porteur.lbdh_aj = csm
    end
    if csm:GetParent() ~= ent then AJ.Coller(csm, ent) end
    local q1 = AJ.Appliquer(csm, cat, tenue.aj, ent)
    for _, c in pairs(csm.lbdh_aux or {}) do
        if IsValid(c) and c:GetParent() ~= ent then AJ.Coller(c, ent) end
    end
    porteur.lbdh_ajPret = { q1 }
end

function AR.Dessiner(porteur, ent, tenue)
    local m = porteur.lbdh_rangMasque
    if m then porteur.lbdh_rangMasque = nil AJ.RemettreRang(m[1], m[2], m[3]) end
    local p = porteur.lbdh_ajPret
    local csm = porteur.lbdh_aj
    if not p or not IsValid(csm) then return end
    if p[1] then csm:DrawModel() end
    AJ.DessinerAnnexes(csm, ent)
end

function AR.Liberer(porteur)
    AJ.Detruire(porteur.lbdh_aj); porteur.lbdh_aj = nil
    AJ.Detruire(porteur.lbdh_ajVig); porteur.lbdh_ajVig = nil
    for _, c in pairs(porteur.lbdh_ajVigs or {}) do AJ.Detruire(c) end
    porteur.lbdh_ajVigs = nil
end

-- vignette : la piece seule (modele d'ajouts ou de decorations avec ce seul groupe), sur le soldat des vignettes
function AR.Vignette(pnl, par, a, v, x, y, w, h, rogne)
    local A, PZ = LDT_Closetter.Arm, LDT_Closetter.Pieces
    local ent = par:Modele()
    local g, e = a.g, a.g.entrees[v]
    local pc = Piece(a.cat, g, v)
    if not IsValid(ent) or not e or not pc or not pc.centre then return end
    local chemin = Chemin(a.cat, g, e)
    -- 16/12 : un modele par chemin, garde jusqu'a la fermeture (il etait detruit et recree a chaque vignette d'un
    -- autre modele : ajouts, decorations, veste… alternent dans une meme boite)
    par.lbdh_ajVigs = par.lbdh_ajVigs or {}
    local csm = par.lbdh_ajVigs[chemin]
    if not IsValid(csm) then
        csm = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
        if not IsValid(csm) then return end
        csm:SetNoDraw(true)
        csm.lbdh_chemin = chemin
        par.lbdh_ajVigs[chemin] = csm
    end
    if csm:GetParent() ~= ent then AJ.Coller(csm, ent) end
    -- tous les bodygroups de ce modele a 0 sauf la piece : ceux des pieces de veste (vm) ET ceux des groupes qui y vivent
    -- (modele) ; les deux se croisent sur le modele 4 depuis la Air Medal (17/11)
    local cm = e.v and g.vm or (g.modele or 1)
    for _, g2 in ipairs(a.cat.groupes) do
        if g2.vm == cm then csm:SetBodygroup(g2.vbg, (e.v and g2 == g) and e.bgv or 0) end
        if (g2.modele or 1) == cm then csm:SetBodygroup(g2.bg, (not e.v and g2 == g) and (e.bgv or v) or 0) end
    end
    csm.lbdh_sub = nil
    if e.materiau and e.vmt then
        local idx = AJ.IndexMateriau(csm, e.materiau)
        if idx then csm.lbdh_sub = { [idx] = e.vmt } end
    end
    local sx, sy = pnl:LocalToScreen(x, y)
    local lacet = (GROUPES[g.id] or {}).lacet or g.lacet or (g.decoration and 5 or 15)
    local pos, ang, cible, fov
    if PZ.CadrageVignette then
        pos, ang, cible, fov = PZ.CadrageVignette(ent, pc, w, h, lacet)
    else
        cible = PZ.Position(ent, pc)
        local dist = math.max(pc.rayon or 1, 0.9) * 2.4 / math.min(1, h / math.max(w, 1))
        pos = cible + Angle(6, lacet, 0):Forward() * dist
        ang, fov = (cible - pos):Angle(), 30
    end
    cam.Start3D(pos, ang, fov, sx, sy, w, h, 0.3, 2000)
    if istable(rogne) then
        render.SetScissorRect(math.max(sx, rogne.x1), math.max(sy, rogne.y1), math.min(sx + w, rogne.x2), math.min(sy + h, rogne.y2), true)
    end
    A.Eclairer(cible)
    local sur = AJ.Surcharger(csm)
    csm:DrawModel()
    if sur then render.MaterialOverrideByIndex() end
    render.SuppressEngineLighting(false)
    cam.End3D()
end

-- envoie les choix bruts de la tenue de l'armoire (le dernier clic d'une rafale part seul, cf. PANEL:Envoyer)
function AR.Envoyer(par)
    par:Envoyer("ajouts", function()
        local t = par.tenue
        local cat = Cat(t.modele)
        if not cat then return end
        local vals = t.aj or {}
        net.Start("lbdh_ajouts_choix")
            net.WriteString(string.lower(t.modele))
            net.WriteInt(par.closetID or -1, 9)
            net.WriteUInt(#cat.groupes, 5)
            for i = 1, #cat.groupes do net.WriteUInt(math.Clamp(vals[i] or 0, 0, 127), 7) end
        net.SendToServer()
    end)
end

function AR.Choisir(par, a, v)
    par.tenue.aj = par.tenue.aj or {}
    par.tenue.aj[a.i] = v
    par.apercu = nil
    LDT_Closetter.Arm.Son()
    AR.Envoyer(par)
end

-- texte de l'en-tete : ce qui est porte pour ce point
function AR.Portee(par, p)
    local ent = par:Modele()
    if not IsValid(ent) then return "" end
    local ctx = AJ.Contexte(ent, par.tenue.bg)
    if p.ajoutMulti then
        if p.agrafes then
            local n = 0
            for _, it in ipairs(AvecAgrafes(p, par.tenue, ctx)) do if it.e.agrafe ~= "Clear" then n = n + 1 end end
            return n == 0 and "Aucune" or (n .. " agrafe" .. (n > 1 and "s" or ""))
        end
        local n = 0
        for _, a in ipairs(p.ajoutMulti) do if Porte(par.tenue, a, ctx) > 0 then n = n + 1 end end
        return n == 0 and "Aucune portée" or (n .. " portée" .. (n > 1 and "s" or ""))
    end
    if p.rang then
        local gr = p.rang
        local bv = par.tenue.bg[gr.g.id] or 0
        local brut = (par.tenue.aj or {})[p.ajout.i] or 0
        local e = p.ajout.g.entrees[brut]
        local f = p.fusion
        return "Vareuse : " .. ((bv == gr.vide) and string.lower(f.vide) or (gr.noms[bv] or "?")) ..
            " · Chemise, veste : " .. (e and e.texte or string.lower(f.rien))
    end
    local a = p.ajout
    local v = Porte(par.tenue, a, ctx)
    if v == 0 then return "Aucun" end
    return a.g.entrees[v].texte
end

-- icone PNG de l'entree (pack Military Stuff 1, generee en jeu) : la meme piece sur vareuse, chemise ou veste partage
-- sa cle ; l'agrafe fait partie de la cle
function AR.CleIcone(e)
    if not e or not e.cle then return nil end
    return "aj_" .. util.CRC(e.cle .. "|" .. (e.k or ""))
end

local function Tuile(par, grille, a, v, legende, vide, choisi, clic)
    local essai = function(t) t.aj = t.aj or {} t.aj[a.i] = v end
    local vig = grille:Add("LDT_Closetter_Tuile")
    vig:SetDonnees({ armoire = par, legende = legende, vide = vide,
        -- 16/12 : cle stable de l'image (la meme vignette d'une boite rouverte reprend son image)
        cle = "aj|" .. a.i .. "|" .. v,
        icone = (not vide) and AR.CleIcone(a.g.entrees[v]) or nil,
        dessin = (not vide) and function(pnl, x, y, w, h, rogne) AR.Vignette(pnl, par, a, v, x, y, w, h, rogne) end or nil,
        essai = essai, choisi = choisi, clic = clic,
        survol = function(entre) if entre then par:Apercevoir(essai) else par:Apercevoir(nil) end end })
    return vig
end

-- points « Grade » et « Écussons » : sous-onglets « Vareuse » (bodygroup de la tenue, « Sans grade / écusson » compris)
-- et « Chemise, veste longue » (piece des ajouts ; grade : « Comme la vareuse » = pas de choix a part)
local ONGLETS = { "Vareuse", "Chemise, veste longue" }
local function MontrerFusion(rp, sc, point, colonnes, hauteur, ctx)
    local A, PZ = LDT_Closetter.Arm, LDT_Closetter.Pieces
    local par = rp.parent
    local c = ctx()
    local f = point.fusion
    local cle = "lbdh_onglet_" .. f.champ
    if not par[cle] then par[cle] = (c.chemise or c.veste) and 2 or 1 end
    local rangee = sc:Add("DPanel")
    rangee:Dock(TOP)
    rangee:DockMargin(0, 0, 0, A.S(10))
    rangee:SetTall(A.S(34))
    rangee.Paint = nil
    local x = 0
    for i, texte in ipairs(ONGLETS) do
        local p = rangee:Add("LDT_Closetter_Pilule")
        p:SetDonnees({ texte = texte, actif = function() return par[cle] == i end,
            clic = function() par[cle] = i rp:Montrer(point) end })
        p:SetPos(x, 0)
        x = x + p:GetWide() + A.S(8)
    end
    -- la boite est dimensionnee sur les vignettes : place pour la rangee d'onglets
    timer.Simple(0, function()
        if IsValid(rp) and rp.point == point and rp.hauteur then rp.hauteur = rp.hauteur + A.S(44) rp:InvalidateLayout() end
    end)
    if par[cle] == 1 then
        local gr = point.rang
        local modele = par.tenue.modele
        A.Grille(sc, colonnes, hauteur, #gr.permis, function(g, i)
            local v = gr.permis[i]
            local vig = g:Add("LDT_Closetter_Tuile")
            local vide = (v == gr.vide)
            local autre = gr.vide or PZ.Autres(gr.g.num, v)
            local function piece() return PZ.Obtenir(modele, gr.g.id, v, autre) end
            vig:SetDonnees({ armoire = par, legende = vide and f.vide or gr.noms[v], vide = vide, cadrage = "buste",
                cle = "gf|" .. gr.g.id .. "|" .. v,
                piece = (not vide) and piece or nil,
                icone = (not vide) and function() return A.CleIconePiece(gr.g.submodels and gr.g.submodels[v], piece()) end or nil,
                essai = par:Essai(gr, v),
                choisi = function() return par.tenue.bg[gr.g.id] == v end,
                clic = function() par:Choisir(gr, v) end,
                survol = function(entre) if entre then par:Apercevoir(par:Essai(gr, v)) else par:Apercevoir(nil) end end })
            return vig
        end)
        return #gr.permis
    end
    -- pieces de la chemise / veste longue : celles du vetement porte, sinon celles de la chemise
    local a = point.ajout
    local liste = {}
    for k, e in ipairs(a.g.entrees) do if AJ.Va(e, c) then liste[#liste + 1] = k end end
    if #liste == 0 then
        for k, e in ipairs(a.g.entrees) do if e.si == "chemise" then liste[#liste + 1] = k end end
    end
    liste[#liste + 1] = 0
    A.Grille(sc, colonnes, hauteur, #liste, function(g, idx)
        local v = liste[idx]
        return Tuile(par, g, a, v, v > 0 and a.g.entrees[v].texte or f.rien, v == 0,
            function() return ((par.tenue.aj or {})[a.i] or 0) == v end,
            function() AR.Choisir(par, a, v) end)
    end)
    return #liste
end

-- options du point ; rend le nombre de vignettes
function AR.Montrer(rp, sc, point, colonnes, hauteur)
    local A = LDT_Closetter.Arm
    local par = rp.parent
    local ent = par:Modele()
    if not IsValid(ent) then return 0 end
    local function ctx() return AJ.Contexte(ent, par.tenue.bg) end
    if point.rang then return MontrerFusion(rp, sc, point, colonnes, hauteur, ctx) end
    if point.ajoutMulti and point.agrafes then
        local liste = {}
        for _, it in ipairs(AvecAgrafes(point, par.tenue, ctx())) do
            for n, x in ipairs(it.a.g.entrees) do
                if x.k == it.e.k and x.si == "vareuse" then
                    liste[#liste + 1] = { a = it.a, v = n, agrafe = x.agrafe, texte = it.a.g.titre .. " : " .. ((x.agrafe == "Clear") and "aucune" or x.texte) }
                end
            end
        end
        A.Grille(sc, colonnes, hauteur, #liste, function(g, idx)
            local it = liste[idx]
            return Tuile(par, g, it.a, it.v, it.texte, false,
                function() local vv = Porte(par.tenue, it.a, ctx()) local ee = it.a.g.entrees[vv] return ee and ee.agrafe == it.agrafe end,
                function() AR.Choisir(par, it.a, it.v) end)
        end)
        return #liste
    end
    if point.ajoutMulti and (point.badges or point.barrettes) then
        -- une vignette par piece de chaque groupe (badges : CIB, CMB... et badges de tir ; barrettes : de tir et
        -- outre-mer) ; cliquer la porte ou l'enleve, une seule par groupe
        local liste, c = {}, ctx()
        for _, a in ipairs(point.ajoutMulti) do
            if a.g.decoration then
                local vus = {}
                for _, e in ipairs(a.g.entrees) do
                    if e.si == "vareuse" and e.agrafe == "Clear" and not vus[e.k] then
                        vus[e.k] = true
                        liste[#liste + 1] = { a = a, k = e.k, v = Entree(a.g, e.k, "Clear"), texte = (e.texte == "Portée") and a.g.titre or (a.g.titre .. " — " .. string.gsub(e.texte, " — Portée", "")) }
                    end
                end
            else
                for k, e in ipairs(a.g.entrees) do
                    if AJ.Va(e, c) then liste[#liste + 1] = { a = a, v = k, texte = a.g.titre .. " — " .. e.texte } end
                end
            end
        end
        A.Grille(sc, colonnes, hauteur, #liste, function(g, idx)
            local it = liste[idx]
            local function porte()
                local v = Porte(par.tenue, it.a, ctx())
                if not it.a.g.decoration then return v == it.v end
                local e = it.a.g.entrees[v] return e and e.k == it.k
            end
            return Tuile(par, g, it.a, it.v, it.texte, false, porte, function()
                if porte() then AR.Choisir(par, it.a, 0) else AR.Choisir(par, it.a, it.v) end
            end)
        end)
        return #liste
    end
    if point.ajoutMulti then
        -- une vignette par decoration (et par variante : legionnaire / officier) ; cliquer la porte ou l'enleve
        local liste = {}
        for _, a in ipairs(point.ajoutMulti) do
            local vus = {}
            for _, e in ipairs(a.g.entrees) do
                if e.si == "vareuse" and e.agrafe == "Clear" and not vus[e.k] then
                    vus[e.k] = true
                    liste[#liste + 1] = { a = a, k = e.k, v = Entree(a.g, e.k, "Clear"), texte = a.g.titre .. ((e.texte ~= "Portée") and (" — " .. string.gsub(e.texte, " — Portée", "")) or "") }
                end
            end
        end
        A.Grille(sc, colonnes, hauteur, #liste, function(g, idx)
            local it = liste[idx]
            local function porteK() local v = Porte(par.tenue, it.a, ctx()) local e = it.a.g.entrees[v] return e and e.k == it.k end
            return Tuile(par, g, it.a, it.v, it.texte, false, porteK, function()
                -- deja portee avec une agrafe : on garde l'agrafe ; sinon bascule
                if porteK() then AR.Choisir(par, it.a, 0) else AR.Choisir(par, it.a, it.v) end
            end)
        end)
        return #liste
    end
    local a = point.ajout
    local liste = {}
    local c = ctx()
    for k, e in ipairs(a.g.entrees) do if AJ.Va(e, c) then liste[#liste + 1] = k end end
    liste[#liste + 1] = 0
    A.Grille(sc, colonnes, hauteur, #liste, function(g, idx)
        local v = liste[idx]
        return Tuile(par, g, a, v, v > 0 and a.g.entrees[v].texte or "Aucun", v == 0,
            function() return Porte(par.tenue, a, ctx()) == v end,
            function() AR.Choisir(par, a, v) end)
    end)
    return #liste
end

