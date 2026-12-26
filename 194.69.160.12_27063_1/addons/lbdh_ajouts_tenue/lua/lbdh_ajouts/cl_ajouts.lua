-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/lbdh_ajouts/cl_ajouts.lua
--[[
    LBDH - Ajouts de tenue : rendu client.
    Pour chaque joueur dont la tenue est au catalogue et qui a choisi des ajouts (NW2 « lbdh_ajouts »), des
    ClientsideModel (modele d'ajouts = insignes ; annexes : decorations = rubans et badges, veste et decorations de la
    veste = les memes pieces posees sur la veste longue) sont colles par bonemerge et
    dessines dans PostPlayerDraw : ils n'apparaissent donc que quand le joueur lui-meme est dessine. Les choix publies
    sont bruts : la variante qui va avec le vetement porte (vareuse ou chemise, calot) est choisie ici (sh_ajouts.lua).
    Les agrafes des rubans sont des materiaux de remplacement poses sur le modele de decorations (SetSubMaterial, qui
    marche sur un ClientsideModel ; pas sur une entite reseau, verifie le 26/10).
    Apres chaque SetParent, position et angles LOCAUX remis a zero : l'eclairage d'un modele se calcule depuis SON origine.
]]

local math = math
local A = LBDH_Ajouts
A.Modeles = A.Modeles or {}   -- [ply] = ClientsideModel des ajouts ; csm.lbdh_aux[k] = modeles annexes (ANNEXES)

-- modeles annexes colles avec le modele d'ajouts (numero = champ `modele` / `vm` du catalogue) : 2 = decorations,
-- 3 = pieces de la veste longue (insignes, galons, ecussons), 4 = decorations sur la veste longue
local ANNEXES = { [2] = "decorations", [3] = "veste", [4] = "veste_decorations" }
A.Annexes = ANNEXES

local function Detruire(csm)
    if not IsValid(csm) then return end
    for _, c in pairs(csm.lbdh_aux or {}) do if IsValid(c) then c:Remove() end end
    csm:Remove()
end
A.Detruire = Detruire

local function Retirer(ply)
    Detruire(A.Modeles[ply])
    A.Modeles[ply] = nil
end
A.Retirer = Retirer

local function Coller(csm, cible)
    csm:SetParent(cible)
    csm:SetLocalPos(vector_origin)
    csm:SetLocalAngles(angle_zero)
    csm:AddEffects(EF_BONEMERGE)
end
A.Coller = Coller

-- "i1,i2,..." -> numeros bruts { [i] = v } bornes au catalogue
local function Lire(cat, liste)
    local brut = string.Explode(",", liste or "")
    local vals = {}
    for i, g in ipairs(cat.groupes) do
        local v = math.floor(tonumber(brut[i] or "0") or 0)
        if v < 0 or v > #g.entrees then v = 0 end
        vals[i] = v
    end
    return vals
end
A.Lire = Lire

-- choix bruts publies pour la tenue portee : modele, catalogue, { [i] = v } (tous a 0 si rien de choisi)
function A.ChoixDe(ply)
    local modele = string.lower(ply:GetModel() or "")
    local cat = A.Catalogue[modele]
    if not cat then return modele end
    local s = ply:GetNW2String("lbdh_ajouts", "")
    local sep = string.find(s, "|", 1, true)
    if not sep or string.sub(s, 1, sep - 1) ~= modele then return modele, cat, Lire(cat, "") end
    return modele, cat, Lire(cat, string.sub(s, sep + 1))
end

-- index (0 = premier) du materiau dont le chemin finit par `nom` sur le modele de `ent`, en cache par modele
local indexMat = {}
local function IndexMateriau(ent, nom)
    local m = ent:GetModel() or ""
    local t = indexMat[m]
    if not t then
        t = {}
        for i, mat in ipairs(ent:GetMaterials() or {}) do
            local fin = string.match(string.lower(mat), "([^/\\]+)$")
            if fin then t[fin] = i - 1 end
        end
        indexMat[m] = t
    end
    return t[string.lower(nom)]
end
A.IndexMateriau = IndexMateriau

local existe = {}
local function ModeleExiste(chemin)
    if not chemin then return false end
    if existe[chemin] == nil then existe[chemin] = file.Exists(chemin, "GAME") end
    return existe[chemin]
end
A.ModeleExiste = ModeleExiste

-- cree (ou retrouve) le modele annexe `k` colle avec le modele d'ajouts (nil si la tenue n'en a pas)
local function Annexe(csm, cat, cible, k)
    csm.lbdh_aux = csm.lbdh_aux or {}
    local chemin = cat[ANNEXES[k]]
    local c = csm.lbdh_aux[k]
    if IsValid(c) and c.lbdh_chemin == chemin then return c end
    if IsValid(c) then c:Remove() end
    csm.lbdh_aux[k] = nil
    if not ModeleExiste(chemin) then return nil end
    c = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
    if not IsValid(c) then return nil end
    c:SetNoDraw(true)
    Coller(c, cible)
    c.lbdh_chemin = chemin
    csm.lbdh_aux[k] = c
    return c
end
A.Annexe = Annexe

-- materiaux de rubans (agrafes) a poser sur `cible` : { [index] = vmt }, appliques au dessin par Surcharger
-- (render.MaterialOverrideByIndex ; SetSubMaterial relu vide meme sur un ClientsideModel, 26/10)
local materiaux = {}
local function Materiaux(cible, sub)
    cible.lbdh_sub = next(sub) and sub or nil
end
function A.Surcharger(cible)
    local s = cible.lbdh_sub
    if not s then return false end
    for idx, vmt in pairs(s) do
        local m = materiaux[vmt]
        if not m then m = Material(vmt) materiaux[vmt] = m end
        render.MaterialOverrideByIndex(idx, m)
    end
    return true
end

-- pose sur les modeles (ajouts + annexes) les numeros bruts adaptes a ce que porte `porteur`. Une entree « v » (piece
-- de la veste longue) va sur le modele annexe g.vm (bodygroup g.vbg) et le bodygroup propre du groupe est remis a 0, et
-- inversement. Chaque annexe garde lbdh_vide (rien a dessiner). Rend : quelque chose sur le modele d'ajouts.
local function Appliquer(csm, cat, vals, porteur)
    local aff = A.Adapter(cat, vals, porteur)
    local cib = A.CIBPorte(cat, aff)
    local cibles = { [1] = csm }
    for k, champ in pairs(ANNEXES) do
        if cat[champ] then cibles[k] = Annexe(csm, cat, porteur, k) end
    end
    local plein, subs = {}, {}
    for i, g in ipairs(cat.groupes) do
        local v = aff[i] or 0
        local e = g.entrees[v]
        local mk = g.modele or 1
        local propre, veste = cibles[mk], g.vm and cibles[g.vm] or nil
        local surVeste = e and e.v
        if IsValid(propre) then
            local bgv = (e and not surVeste) and (e.bgv or v) or 0
            if bgv > 0 and cib and g.haut then bgv = bgv + g.haut end
            propre:SetBodygroup(g.bg or (i - 1), bgv)
            if bgv > 0 then plein[mk] = true end
        end
        if IsValid(veste) then
            local bgv = (e and surVeste) and (e.bgv or 0) or 0
            if bgv > 0 and cib and g.vhaut then bgv = bgv + g.vhaut end
            veste:SetBodygroup(g.vbg or 0, bgv)
            if bgv > 0 then plein[g.vm] = true end
        end
        local cible = surVeste and veste or propre
        if e and e.materiau and IsValid(cible) and cible ~= csm then
            local idx = IndexMateriau(cible, e.materiau)
            if idx then subs[cible] = subs[cible] or {} subs[cible][idx] = e.vmt or "" end
        end
    end
    for k, c in pairs(cibles) do
        if k > 1 and IsValid(c) then
            Materiaux(c, subs[c] or {})
            c.lbdh_vide = not plein[k]
        end
    end
    return plein[1] == true
end
A.Appliquer = Appliquer

-- dessine les modeles annexes non vides de `csm` (agrafes appliquees), en les recollant a `cible` au besoin
local function DessinerAnnexes(csm, cible, flags)
    for k = 2, 4 do
        local c = csm.lbdh_aux and csm.lbdh_aux[k]
        if IsValid(c) and not c.lbdh_vide then
            if c:GetParent() ~= cible then Coller(c, cible) end
            local sur = A.Surcharger(c)
            c:DrawModel(flags)
            if sur then render.MaterialOverrideByIndex() end
        end
    end
end
A.DessinerAnnexes = DessinerAnnexes

local function MettreAJour(ply)
    local s = ply:GetNW2String("lbdh_ajouts", "")
    local brut = ply:GetModel() or ""
    local modele, reste
    if s == "" then
        -- 10/11 : aucun ajout choisi. Le grade par defaut de la chemise / veste longue (pris sur la vareuse) doit quand
        -- meme se voir en jeu, comme dans l'armoire : seulement pour une tenue qui a ce groupe, portee en chemise ou veste.
        modele = string.lower(brut)
        local c = A.Catalogue[modele]
        local aGrade = false
        for _, g in ipairs(c and c.groupes or {}) do
            if g.id == "Grade (chemise)" then aGrade = true break end
        end
        local ctx = aGrade and A.Contexte(ply) or nil
        if not (ctx and ctx.rang and (ctx.chemise or ctx.veste)) then Retirer(ply) return end
        reste = ""
    else
        local sep = string.find(s, "|", 1, true)
        modele = sep and string.sub(s, 1, sep - 1) or ""
        reste = sep and string.sub(s, sep + 1) or ""
        if modele ~= string.lower(brut) then Retirer(ply) return end
    end
    local cat = A.Catalogue[modele]
    if not cat or not ModeleExiste(cat.ajouts) then Retirer(ply) return end
    local csm = A.Modeles[ply]
    if IsValid(csm) and csm.lbdh_chemin ~= cat.ajouts then Retirer(ply) csm = nil end
    if not IsValid(csm) then
        if ply:IsDormant() then return end    -- cree quand le joueur revient dans le PVS
        csm = ClientsideModel(cat.ajouts, RENDERGROUP_OPAQUE)
        if not IsValid(csm) then return end
        csm:SetNoDraw(true)
        Coller(csm, ply)
        csm.lbdh_chemin = cat.ajouts
        csm.lbdh_etat = nil
        A.Modeles[ply] = csm
    end
    csm.lbdh_modele = brut
    -- ce que porte le joueur change la variante affichee : il fait partie de l'etat
    local etat = s .. "|" .. A.Contexte(ply).sig
    if csm.lbdh_etat ~= etat then
        csm.lbdh_etat = etat
        csm.lbdh_vide = not Appliquer(csm, cat, Lire(cat, reste), ply)
    end
end

-- grade d'epaule de la vareuse retire en chemise le temps du dessin du joueur (A.MasquerRang, sh_ajouts.lua). Garde par
-- joueur : un dessin imbrique (csm:DrawModel rappelle les hooks du joueur) ne masque pas deux fois ; remis au Post.
local function Remettre(ply)
    local m = ply.lbdh_rangMasque
    if not m then return end
    ply.lbdh_rangMasque = nil
    -- seulement si le bodygroup est encore celui pose ici (le serveur a pu en envoyer un autre entre-temps)
    if IsValid(ply) and ply:GetBodygroup(m[1]) == m[3] then A.RemettreRang(ply, m[1], m[2]) end
end

hook.Add("PrePlayerDraw", "lbdh_ajouts_rang", function(ply)
    if ply.lbdh_rangMasque then return end
    local id, v = A.MasquerRang(ply)
    if id then ply.lbdh_rangMasque = { id, v, ply:GetBodygroup(id) } end
end)

hook.Add("PostPlayerDraw", "lbdh_ajouts_rang", function(ply)
    Remettre(ply)
end)

timer.Create("lbdh_ajouts_maj", 0.3, 0, function()
    -- secours : un autre addon qui coupe le dessin (PrePlayerDraw qui rend true) empecherait le Post
    for _, ply in player.Iterator() do Remettre(ply) end
    for _, ply in player.Iterator() do MettreAJour(ply) end
    for ply in pairs(A.Modeles) do
        if not IsValid(ply) then Retirer(ply) end
    end
end)

-- 23/12 (FPS) : insignes, rubans et galons font quelques centimetres et coutent jusqu'a 4 modeles par joueur. Au-dela de
-- PORTEE ils ne couvrent plus qu'un ou deux pixels : on ne les dessine plus. La portee grandit avec le zoom (jumelles, lunette).
local PORTEE = 1000

-- Champ de la vue en cours de dessin (90 = vue normale en 16:9). Pas ply:GetFOV() : une lunette ARC9 zoome dans CalcView
-- ou redessine la scene (RenderView) sans toucher au FOV du joueur. Lu une fois par vue, avant les joueurs.
local fovVue = 90
hook.Add("PreDrawOpaqueRenderables", "lbdh_ajouts_zoom", function()
    local vue = render.GetViewSetup(true)
    fovVue = vue and vue.fov or 90
end)

local function TropLoin(ply)
    local moi = LocalPlayer()
    if not IsValid(moi) or ply == moi then return false end
    local portee = PORTEE * math.max(1, 90 / math.max(fovVue, 1))
    return EyePos():DistToSqr(ply:GetPos()) > portee * portee
end

local function Dessiner(ply, flags)
    local csm = A.Modeles[ply]
    if not IsValid(csm) then return end
    if TropLoin(ply) then return end
    if ply:GetModel() ~= csm.lbdh_modele then return end   -- tenue changee : rien jusqu'a la prochaine mise a jour
    if not csm.lbdh_vide then
        if csm:GetParent() ~= ply then Coller(csm, ply) end
        csm:DrawModel(flags)
    end
    DessinerAnnexes(csm, ply, flags)
end

-- csm:DrawModel rappelle PostPlayerDraw quand le joueur se voit (3e personne, camera, assis) : sans garde, boucle
-- « 10 layers deep » a chaque image puis crash (dumps du 26/10). xpcall : la garde retombe meme sur erreur.
local enCours = false
hook.Add("PostPlayerDraw", "lbdh_ajouts", function(ply, flags)
    if enCours then return end
    enCours = true
    xpcall(Dessiner, ErrorNoHaltWithStack, ply, flags)
    enCours = false
end)

hook.Add("EntityRemoved", "lbdh_ajouts", function(ent)
    if A.Modeles[ent] then Retirer(ent) end
end)

