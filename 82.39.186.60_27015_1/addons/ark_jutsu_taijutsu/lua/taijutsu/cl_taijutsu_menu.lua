-- oink.industries
-- lua source: addons/ark_jutsu_taijutsu/lua/taijutsu/cl_taijutsu_menu.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(0, 0, 0, 180), Color(0, 0, 0, 100) }

if not CLIENT then return end
if not ArkInventory then ArkInventory = {} end

-- ATTENTION : ces polices ArkJutsu_* sont declarees a l'IDENTIQUE dans quatre
-- addons (ark_classes, ark_jutsu_clans, ark_jutsu_taijutsu, ark_naturechakra).
-- Le dernier charge gagne : si une definition diverge, elle s'impose partout
-- sans prevenir. Toute retouche se fait donc dans les QUATRE fichiers.
local function ArkJutsuTai_Fonts()
    local s = ScrH() / 1080
    local function T(v) return math.max(10, math.floor(v * s)) end
    surface.CreateFont("ArkJutsu_Title", { font = "Chinese Rocks Rg", size = T(28), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Stat",  { font = "Poppins", size = T(19), weight = 600, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Desc",  { font = "Poppins", size = T(17), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Small", { font = "Poppins", size = T(15), weight = 500, antialias = true, extended = true })
    surface.CreateFont("ArkJutsu_Level", { font = "Chakra Petch", size = T(30), weight = 700, antialias = true, extended = true })
end

ArkJutsuTai_Fonts()
hook.Add("OnScreenSizeChanged", "ArkJutsuTai_Fonts", ArkJutsuTai_Fonts)

ArkInventory._taijutsuState = ArkInventory._taijutsuState or {}
ArkInventory._taijutsuIcons = ArkInventory._taijutsuIcons or {}

-- Materiaux hoistes hors des Paint (zero Material() par frame)
local matMainBG = Material("ark_naturev2/ark_main.png", "smooth noclamp")
local matCache = {}
local function GetMatCached(path)
    local m = matCache[path]
    if m == nil then
        m = Material(path)
        matCache[path] = m
    end
    return m
end

net.Receive("Ark_TaiJutsuUpdateSingle", function()
    local key = net.ReadString()
    local lvl = net.ReadUInt(8)
    local sp  = net.ReadUInt(16)

    LocalPlayer().Ark_TaiJutsus = LocalPlayer().Ark_TaiJutsus or {}
    LocalPlayer().Ark_TaiJutsus[key] = lvl
    LocalPlayer():SetNWInt("CharacterSkillPoints", sp)

    ARK_COMBAT = ARK_COMBAT or {}
    ARK_COMBAT.LearnedJutsus = ARK_COMBAT.LearnedJutsus or {}
    ARK_COMBAT.LearnedJutsus[key] = lvl

    local ref = ArkInventory._taijutsuIcons and ArkInventory._taijutsuIcons[key]
    if ref and IsValid(ref.btn) then
        ref.btn:SetColor(color_white)
        ref.btn:SizeTo(ref.btn:GetWide() + 10, ref.btn:GetTall() + 10, 0.1, 0, -1, function()
            if IsValid(ref.btn) then ref.btn:SizeTo(ref.btn:GetWide() - 10, ref.btn:GetTall() - 10, 0.1) end
        end)
    end

    ArkInventory._taijutsuState.upgrading = false
    hook.Run("OnTaiJutsuUpdated")
    hook.Run("Ark_JutsusUpdated")
end)

-- LES DEUX PANNEAUX DE DROITE VIVENT DANS LE MEME PARENT.
--
-- BuildTaiJutsuInfoPanel n'effaçait que _taijutsuState, BuildKenJutsuInfoPanel
-- que _kenjutsuState. Chacun ignorait l'autre. Comme ils creent leurs elements
-- au MEME endroit, cliquer une icone kenjutsu posait son panneau PAR-DESSUS
-- celui du taijutsu sans le retirer : deux boutons « Ameliorer » empiles, et le
-- clic pouvait partir sur celui du dessous.
--
-- Resultat vu en jeu : on clique une technique de Kenjutsu, on achete du
-- Taijutsu — et comme le premier point depense fixe l'art, on se retrouve
-- enferme dans la voie qu'on n'a pas choisie.
--
-- On retire donc TOUJOURS les deux avant d'en construire un.
local PANNEAU_CLES = { "jutsuLogo", "jutsuStats", "videoSlot", "upgradeBtn", "levelColumn" }

local function NettoyerLesDeuxPanneaux()
    ArkInventory._taijutsuState = ArkInventory._taijutsuState or {}
    ArkInventory._kenjutsuState = ArkInventory._kenjutsuState or {}
    for _, etat in ipairs({ ArkInventory._taijutsuState, ArkInventory._kenjutsuState }) do
        for _, k in ipairs(PANNEAU_CLES) do
            if IsValid(etat[k]) then etat[k]:Remove() end
            etat[k] = nil
        end

        -- VERROU D'ACHAT RELACHE A CHAQUE OUVERTURE DE PANNEAU.
        --
        -- `upgrading` passe a true au clic et n'etait remis a false que par la
        -- REPONSE du serveur. Or le serveur refuse en silence (art ferme, grade,
        -- prerequis, antispam) : aucune reponse ne revient, le verrou reste
        -- ferme, et TOUS les clics suivants sortent immediatement.
        --
        -- Un seul refus condamnait donc le bouton pour le reste de la session,
        -- et le joueur voyait « Debloquer (1 PC) » sans que rien ne se passe.
        -- Le relacher ici garantit qu'ouvrir une technique repart d'un etat sain.
        etat.upgrading = false
    end
end

function ArkInventory.DrawTaiJutsu(parent)
    parent:Clear()
    ArkInventory._taijutsuState = ArkInventory._taijutsuState or {}
    ArkInventory._taijutsuIcons = {}

    local parentW, parentH = parent:GetSize()

    local grade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local learned = LocalPlayer().Ark_TaiJutsus or {}

    local tree = TAIJUTSU_TREE or {}
    if table.IsEmpty(tree) then
        local lbl = vgui.Create("DLabel", parent)
        lbl:SetFont("ArkJutsu_Title")
        lbl:SetText("Aucune technique de Taijutsu disponible.")
        lbl:SizeToContents()
        lbl:SetColor(Color(255, 200, 80))
        lbl:SetPos((parentW - lbl:GetWide()) / 2, parentH / 2 - 20)
        return
    end

    local skillPoints = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")

    local bgMat = Material("ark_taijutsu/ark_backgroundtaij.png", "smooth noclamp")
    parent.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(bgMat)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local mainBG = vgui.Create("DPanel", parent)
    local mainW, mainH = ArkInventoryUI.CalcSize({ w = 576, h = 876 })
    local mainX, mainY = ArkInventoryUI.CalcPos({ x = 1345, y = 210 })
    mainBG:SetSize(mainW, mainH)
    mainBG:SetPos(mainX, mainY)
    mainBG.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(matMainBG)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local treePanel = vgui.Create("DPanel", parent)
    treePanel:SetSize(parentW, parentH)
    treePanel:SetPos(0, 0)
    treePanel.Paint = function() end
    treePanel:SetMouseInputEnabled(true)

    -- SURVEILLANCE DE L'ART, TANT QUE LA VUE EST OUVERTE.
    --
    -- Se raccrocher aux evenements de synchro ne suffisait pas : le message
    -- reseau du reset arrive tout de suite, mais la variable reseau de l'art au
    -- prochain instantane. Une reconstruction declenchee trop tot relisait
    -- l'ANCIEN art, le retenait comme reference, et plus rien ne se
    -- redeclenchait — d'ou le « il faut recliquer pour que ca se mette a jour ».
    --
    -- Ici on compare a chaque frame ce que porte le joueur avec ce qui a servi a
    -- construire l'ecran. Le timing n'a plus d'importance : des que l'art change,
    -- la vue suit. Le verrou _taiRebuilding evite qu'une reconstruction en cours
    -- en declenche une seconde.
    treePanel.Think = function()
        if ArkInventory._taiRebuilding then return end
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp.Ark_GetArt then return end
        if lp:Ark_GetArt() == ArkInventory._taiBuiltArt then return end

        ArkInventory._taiRebuilding = true
        ArkInventory._taijutsuState = ArkInventory._taijutsuState or {}
        ArkInventory._taijutsuState.lastOpenKey = nil
        ArkInventory._taijutsuState.lastOpenArt = nil

        timer.Simple(0, function()
            ArkInventory._taiRebuilding = nil
            if ArkInventory and IsValid(ArkInventory.frame)
               and ArkInventory.CurrentView == "taijutsu" then
                ArkInventory.RefreshUI()
            end
        end)
    end

    local overlay = vgui.Create("DPanel", parent)
    overlay:SetSize(parentW, parentH)
    overlay:SetZPos(100)
    overlay.Paint = function() end
    overlay:SetMouseInputEnabled(false)
    ArkInventory._taiOverlay = overlay

    local spLabel = vgui.Create("DLabel", overlay)
    local px, py = ArkInventoryUI.CalcPos({ x = 1034, y = 230 })
    spLabel:SetPos(px, py)
    spLabel:SetFont("ArkJutsu_Title")
    spLabel:SetText("Points de compétence : " .. skillPoints)
    spLabel:SetColor(Color(255, 200, 0))
    spLabel:SizeToContents()
    ArkInventory._taijutsuState.spLabel = spLabel

    -- LES DEUX BOUTONS DE BASCULE SONT SUPPRIMES.
    --
    -- Ils existaient parce que les deux arbres se dessinaient aux MEMES
    -- coordonnees de rang et se seraient recouverts. Or le fond de cet ecran
    -- dessine DEUX sections : la haute pour le taijutsu, la basse pour le
    -- kenjutsu. Les cercles vides du bas n'etaient donc jamais remplis, et on
    -- naviguait entre deux vues pour un ecran qui pouvait tout montrer.
    local selW, selH = ArkInventoryUI.CalcSize({ w = 211, h = 46 })
    local startY = (ArkInventoryUI.Scale or 1) * 260

    -- ── Changer d'art de combat ────────────────────────────────────────────
    -- Taijutsu et Kenjutsu s'excluent : le premier point depense ferme l'autre
    -- arbre. Ce bouton est la SEULE sortie, et c'est celle annoncee au joueur
    -- quand l'arbre ferme lui est refuse — sans lui, le choix serait definitif
    -- alors qu'on lui promet le contraire.
    --
    -- Meme tarif et meme mecanique que les autres resets du jeu (200 gemmes,
    -- message Ark_ResetSkillsTree) : aucune raison que celui-ci soit a part.
    -- Le mode "art" reinitialise les DEUX arbres et libere le choix.
    local ART_GEM_COST = ARK_GEMS.PRIX_RESET or 200
    local resetMat = Material("ark_naturev2/ark_bouton_reset.png", "smooth noclamp")

    local artBtn = vgui.Create("DButton", parent)
    artBtn:SetZPos(1000002)
    artBtn:SetSize(selW, selH)
    artBtn:SetPos(0, startY + (selH + 5) * 2 + 18)
    artBtn:SetText("")
    artBtn.OnCursorEntered = function() surface.PlaySound("ark_sound/ark_hover.wav") end
    artBtn.Paint = function(s, w, h)
        surface.SetDrawColor(255, 255, 255, s:IsHovered() and 255 or 200)
        surface.SetMaterial(resetMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText("CHANGER D'ART", "ArkJutsu_Stat", w / 2, h / 2, color_white,
            TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local artCost = vgui.Create("DLabel", parent)
    artCost:SetZPos(1000002)
    artCost:SetFont("ArkJutsu_Desc")
    artCost:SetText("Coût : " .. ARK_GEMS.Libelle(ART_GEM_COST))
    artCost:SetTextColor(Color(255, 255, 255, 150))
    artCost:SizeToContents()
    artCost:SetPos(0, startY + (selH + 5) * 2 + 18 + selH + 2)

    artBtn.DoClick = function()
        -- Le refus pour gemmes insuffisantes est purement visuel ici : le
        -- serveur revoit le solde de toute facon, ce test n'evite qu'un
        -- aller-retour inutile.
        if not ARK_GEMS.PeutPayer(LocalPlayer(), ART_GEM_COST) then
            surface.PlaySound("common/wpn_denyselect.wav")
            return
        end

        local actuel = LocalPlayer().Ark_GetArt and LocalPlayer():Ark_GetArt() or ""
        local nomActuel = (actuel == "taijutsu" and "Taijutsu")
                       or (actuel == "kenjutsu" and "Kenjutsu") or nil

        -- Le prix n'est plus dans le texte : l'ecran de paiement le donne dans
        -- les deux devises, sur ses boutons.
        local texte = nomActuel
            and ("Abandonner la voie du " .. nomActuel .. " ? Toutes vos techniques des DEUX arts seront retirees et vos points rendus. Vous pourrez alors rechoisir.")
            or  "Reinitialiser vos deux arbres d'art de combat ?"

        ARK_GEMS.Demander{
            titre = "Changer d'art de combat",
            texte = texte,
            prix = ART_GEM_COST,
            onChoix = function(devise)
                net.Start("Ark_ResetSkillsTree")
                    net.WriteString("reset")
                    net.WriteString("art")
                    ARK_GEMS.EcrireDevise(devise)
                net.SendToServer()
            end,
        }
    end

    local rankOffsets = {
        E = { x = 268, y = 418 },
        D = { x = 463, y = 313 },
        C = { x = 637, y = 409 },
        B = { x = 836, y = 451 },
        S = { x = 986, y = 295 },
    }

    local iconSizeW = ArkInventoryUI.CalcSize({ w = 140, h = 140 })
    local iconSize  = iconSizeW

    -- MASQUEES DANS L'ARBRE, PRESENTES DANS LE MENU DE COMBAT.
    --
    -- Ces sept techniques existent bel et bien : elles sont dans TAIJUTSU_TREE,
    -- leurs porteurs les gardent, et l'onglet « Art de combat » du menu de
    -- combat les liste et permet de les equiper. Elles ne s'affichent
    -- simplement pas dans CET arbre.
    --
    -- La raison est graphique et non fonctionnelle : le fond ne dessine que
    -- CINQ emplacements par section. Douze icones y flotteraient sur du vide, et
    -- deux d'entre elles sont en rang A, un rang que rankOffsets ne place pas —
    -- elles atterriraient toutes les deux en (0,0). Trois techniques en rang C
    -- se decaleraient par ailleurs jusqu'a 977, contre 986 pour le rang S.
    --
    -- Le jour ou le fond aura douze emplacements, il suffira de vider cette
    -- liste et d'ajouter une ancre pour le rang A.
    local hiddenTechniques = {
        ["tai_bourrasque"]   = true,
        ["tai_tornade"]      = true,
        ["tai_devastateur"]  = true,
        ["tai_berserker"]    = true,
        ["tai_charge"]       = true,
        ["tai_focalisation"] = true,
        ["tai_appel_combat"] = true,
    }

    local sorted = {}
    for key, data in pairs(tree) do
        if data.category ~= "Portes" and data.category ~= "Guerrier" and not hiddenTechniques[key] then
            table.insert(sorted, { key = key, data = data })
        end
    end

    local rankOrder = { E = 1, D = 2, C = 3, B = 4, A = 5, S = 6 }
    table.sort(sorted, function(a, b)
        local ra = rankOrder[a.data.rank] or 99
        local rb = rankOrder[b.data.rank] or 99
        if ra ~= rb then return ra < rb end
        return (a.data.name or "") < (b.data.name or "")
    end)

    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end

    -- ART DE COMBAT : l'arbre non choisi est grise et inerte.
    -- C'est le seul retour donne au joueur — il n'y a volontairement aucune
    -- notification. L'interface montre, elle n'annonce pas.
    local artChoisi = LocalPlayer().Ark_GetArt and LocalPlayer():Ark_GetArt() or ""
    local taiFerme  = (artChoisi == "kenjutsu")
    local kenFerme  = (artChoisi == "taijutsu")

    -- Retenu pour detecter un changement d'art pendant que la vue est ouverte
    -- (voir le bas du fichier).
    ArkInventory._taiBuiltArt = artChoisi

    -- Plus sombre que le gris « pas encore debloquable » (50,50,50) : fermer un
    -- art et ne pas encore pouvoir payer une technique sont deux etats
    -- differents, ils ne doivent pas se ressembler.
    local COULEUR_FERME = Color(28, 28, 32, 220)

    local rankCounts = {}
    for _, j in ipairs(sorted) do
        local key  = j.key
        local data = j.data
        local rank = data.rank or "E"
        local off  = rankOffsets[rank] or { x = 0, y = 0 }

        rankCounts[rank] = (rankCounts[rank] or 0) + 1
        local offsetIdx  = rankCounts[rank] - 1

        local x, y = ArkInventoryUI.CalcPos({ x = off.x + (offsetIdx * 170), y = off.y })

        local lvl = learned[key] or 0
        local unlocked  = lvl > 0
        local needKey   = data.prereq_jutsu
        local prereqOK  = not needKey or (learned[needKey] or 0) > 0
        local gradeIdx  = GetIdx(playerGrade)
        local reqIdx    = GetIdx(data.prereq_grade)
        local gradeOK   = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
        local canUnlock = prereqOK and gradeOK and not unlocked and skillPoints >= (data.skill_point_cost or 1)

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))

        ArkInventory._taijutsuIcons[key] = { btn = icon, data = data, pos = { x = x, y = y } }

        icon:SetColor(taiFerme and COULEUR_FERME
            or ((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255)))

        icon.Paint = function(self, w, h)
            local img = self:GetImage()
            if not img then return end
            surface.SetDrawColor(self:GetColor())
            surface.SetMaterial(GetMatCached(img))
            surface.DrawTexturedRect(0, 0, w, h)
        end

        icon.DoClick = function()
            if taiFerme then surface.PlaySound("common/wpn_denyselect.wav") return end
            if ArkInventory._taijutsuState.lastJutsuClick and CurTime() - ArkInventory._taijutsuState.lastJutsuClick < 0.25 then return end
            ArkInventory._taijutsuState.lastJutsuClick = CurTime()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkInventory._taijutsuState.lastOpenKey = key
            ArkInventory._taijutsuState.lastOpenArt = "taijutsu"
            NettoyerLesDeuxPanneaux()
            ArkInventory.BuildTaiJutsuInfoPanel(
                parent, key, data,
                lvl, skillPoints,
                unlocked, canUnlock, gradeOK, prereqOK
            )
        end

        if ArkInventory._taijutsuState.lastOpenKey == key then
            icon.DoClick()
        end
    end

    if not ArkInventory._taijutsuState.lastOpenKey and #sorted > 0 and not taiFerme then
        if ArkInventory._taijutsuIcons[sorted[1].key] then
            ArkInventory._taijutsuIcons[sorted[1].key].btn.DoClick()
        end
    end

    -- ── ARBRE KENJUTSU, dans la section BASSE du meme ecran ────────────────
    --
    -- POURQUOI CES COORDONNEES.
    -- Le code d'origine donnait au kenjutsu les MEMES offsets de rang qu'au
    -- taijutsu : les deux arbres se seraient superposes, d'ou les deux boutons
    -- de bascule. Mais le fond dessine deux sections, et celle du bas n'etait
    -- jamais remplie.
    --
    -- Releve fait sur l'ecran : en calant les icones taijutsu connues, le
    -- repere de la capture est decale de +224 en X et +206 en Y. En appliquant
    -- la meme transformation aux cercles vides du bas, le motif apparait — le
    -- taijutsu descend/monte/descend/descend/monte, le kenjutsu fait l'inverse
    -- EXACT. C'est un miroir vertical, d'axe y = 1145, verifie sur les cinq
    -- emplacements a 3 pixels pres.
    --
    -- On derive donc les positions du kenjutsu plutot que de les recopier : si
    -- un rang taijutsu bouge un jour, son pendant suit tout seul.
    local KEN_AXE_Y = 1145
    local KEN_DX    = -34

    -- RETOUCHES PAR RANG. Le miroir place les cinq emplacements d'un coup, ce
    -- qui est le bon defaut : un rang taijutsu qui bouge entraine son pendant.
    -- Mais le fond dessine n'est pas un miroir PARFAIT, et un emplacement peut
    -- tomber a cote de son cercle. On corrige alors CE rang-la, sans toucher a
    -- la formule — sinon les quatre autres se decalent pour reparer le cinquieme.
    --
    -- Valeurs en repere 1920x1080, appliquees apres le miroir.
    -- Reglables EN JEU sans redemarrer ni rien redeployer :
    --   ark_ken_nudge E 0 20     -> descend le rang E de 20
    --   ark_ken_nudge E -15 0    -> le decale de 15 vers la gauche
    --   ark_ken_nudge            -> affiche les valeurs courantes
    --   ark_ken_nudge reset      -> tout remet a zero
    -- Regler a l'oeil puis me donner les chiffres retenus vaut mieux que de
    -- deviner des pixels sur une capture redimensionnee : trois allers-retours
    -- pour un decalage qui se voit en une seconde a l'ecran.
    -- Valeurs relevees a la souris par Slayn le 13/08/2026, mode ark_ken_place.
    --
    -- Le releve a tranche : sur les trois rangs reposes, D et C sont retombes a
    -- 1 et 3 pixels de leur position calculee — donc justes, l'ecart est du
    -- bruit de pose. Seul E etait reellement decale, de 26 unites vers la
    -- gauche. Le miroir est donc bon partout sauf a cet emplacement, ce qui
    -- confirme qu'il fallait retoucher CE rang et pas la formule : corriger
    -- KEN_DX aurait deplace les quatre autres pour reparer le cinquieme.
    ARK_KEN_RETOUCHE = ARK_KEN_RETOUCHE or {
        E = { x = 26, y = 0 },
        D = { x = 0,  y = 0 },
        C = { x = 0,  y = 0 },
        B = { x = 0,  y = 0 },
        S = { x = 0,  y = 0 },
    }
    local KEN_RETOUCHE = ARK_KEN_RETOUCHE

    local kenOffsets = {}
    for rang, off in pairs(rankOffsets) do
        local r = KEN_RETOUCHE[rang] or { x = 0, y = 0 }
        kenOffsets[rang] = {
            x = off.x + KEN_DX + r.x,
            y = KEN_AXE_Y - off.y + r.y,
        }
    end

    local kenTree    = KENJUTSU_TREE or {}
    local kenLearned = LocalPlayer().Ark_KenJutsus or {}

    local kenSorted = {}
    for key, data in pairs(kenTree) do
        if not data.hide_from_inventory then
            kenSorted[#kenSorted + 1] = { key = key, data = data }
        end
    end
    table.sort(kenSorted, function(a, b)
        local ra = ARK_KenjutsuRankSortIndex and ARK_KenjutsuRankSortIndex(a.data.rank) or 99
        local rb = ARK_KenjutsuRankSortIndex and ARK_KenjutsuRankSortIndex(b.data.rank) or 99
        if ra ~= rb then return ra < rb end
        return (a.data.name or "") < (b.data.name or "")
    end)

    ArkInventory._kenjutsuIcons = {}

    local kenCounts = {}
    for _, j in ipairs(kenSorted) do
        local key  = j.key
        local data = j.data
        local rank = data.rank or "E"
        local off  = kenOffsets[rank] or { x = 0, y = 0 }

        kenCounts[rank] = (kenCounts[rank] or 0) + 1
        local idx = kenCounts[rank] - 1

        local x, y = ArkInventoryUI.CalcPos({ x = off.x + (idx * 170), y = off.y })

        local lvl       = kenLearned[key] or 0
        local unlocked  = lvl > 0
        local needKey   = data.prereq_jutsu
        local prereqOK  = not needKey or (kenLearned[needKey] or 0) > 0
        local gradeIdx  = GetIdx(playerGrade)
        local reqIdx    = GetIdx(data.prereq_grade)
        local gradeOK   = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
        local canUnlock = prereqOK and gradeOK and not unlocked and skillPoints >= (data.skill_point_cost or 1)

        local icon = vgui.Create("DImageButton", treePanel)
        icon:SetPos(x, y)
        icon:SetSize(iconSize, iconSize)
        icon:SetImage(ARK_JutsuIconPath(data.icon))

        ArkInventory._kenjutsuIcons[key] = { btn = icon, data = data, pos = { x = x, y = y } }

        -- ── MODE PLACEMENT (ark_ken_place) ────────────────────────────────
        --
        -- Regler un emplacement au clavier, par petits pas cumulatifs, est
        -- penible et imprecis : on vise a l'aveugle et on derive. Ici on
        -- attrape l'icone, on la pose ou elle doit etre, et elle rend ses
        -- coordonnees definitives — celles a ecrire en dur dans rankOffsets.
        --
        -- Le mode est INACTIF par defaut : sans ce garde, un clic un peu long
        -- sur une technique la deplacerait au lieu de l'acheter.
        if ARK_KEN_PLACEMENT then
            icon._rangKen = rank
            icon._idxKen  = idx

            icon.OnMousePressed = function(self, code)
                if code ~= MOUSE_LEFT then return end
                local mx, my = gui.MousePos()
                local px, py = self:GetPos()
                self._prise = { mx = mx, my = my, px = px, py = py }
                self:MouseCapture(true)
            end

            icon.Think = function(self)
                if not self._prise then return end
                local mx, my = gui.MousePos()
                self:SetPos(self._prise.px + (mx - self._prise.mx),
                            self._prise.py + (my - self._prise.my))
            end

            icon.OnMouseReleased = function(self, code)
                if not self._prise then return end
                self._prise = nil
                self:MouseCapture(false)

                -- Retour au repere 1920x1080 : l'ecran est mis a l'echelle, les
                -- valeurs du fichier ne le sont pas. Sans cette division, les
                -- chiffres releves ne vaudraient que pour CET ecran.
                local S = ArkInventoryUI.Scale or 1
                local nx, ny = self:GetPos()
                local ax = math.Round(nx / S) - (self._idxKen * 170)
                local ay = math.Round(ny / S)

                -- Ce que vaudrait le rang taijutsu correspondant, si on veut
                -- garder le miroir plutot que de figer une retouche.
                local tx = ax - KEN_DX
                local ty = KEN_AXE_Y - ay

                MsgC(Color(255, 200, 110), string.format(
                    "\n[KENJUTSU] rang %s pose en x=%d  y=%d\n", self._rangKen, ax, ay))
                MsgC(Color(200, 200, 200), string.format(
                    "   miroir equivalent (taijutsu) : x=%d  y=%d\n", tx, ty))
                MsgC(Color(170, 170, 180),
                    "   donne-moi ces chiffres, je les ecris en dur.\n")
            end
        end

        icon:SetColor(kenFerme and COULEUR_FERME
            or ((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255)))

        icon.Paint = function(self, w, h)
            local img = self:GetImage()
            if not img then return end
            surface.SetDrawColor(self:GetColor())
            surface.SetMaterial(GetMatCached(img))
            surface.DrawTexturedRect(0, 0, w, h)
        end

        icon.DoClick = function()
            if kenFerme then surface.PlaySound("common/wpn_denyselect.wav") return end
            if ArkInventory._taijutsuState.lastJutsuClick and CurTime() - ArkInventory._taijutsuState.lastJutsuClick < 0.25 then return end
            ArkInventory._taijutsuState.lastJutsuClick = CurTime()
            surface.PlaySound("ark_sound/ark_click.wav")
            ArkInventory._taijutsuState.lastOpenKey = key
            ArkInventory._taijutsuState.lastOpenArt = "kenjutsu"
            NettoyerLesDeuxPanneaux()

            -- Le panneau de droite du kenjutsu, pas celui du taijutsu : les deux
            -- arbres n'ont ni les memes niveaux, ni les memes statistiques, ni le
            -- meme message d'amelioration.
            if ArkInventory.BuildKenJutsuInfoPanel then
                ArkInventory.BuildKenJutsuInfoPanel(
                    parent, key, data,
                    lvl, skillPoints,
                    unlocked, canUnlock, gradeOK, prereqOK
                )
            end
        end
    end
end

local TAI_INFO_KEYS = { "jutsuLogo", "jutsuStats", "videoSlot", "upgradeBtn", "levelColumn" }

local function TaiJutsu_CleanupInfoPanels()
    if not ArkInventory or not ArkInventory._taijutsuState then return end
    for _, k in ipairs(TAI_INFO_KEYS) do
        if IsValid(ArkInventory._taijutsuState[k]) then
            ArkInventory._taijutsuState[k]:Remove()
            ArkInventory._taijutsuState[k] = nil
        end
    end
end

-- Cleanup uniquement a la transition ouvert -> ferme (plus de polling par frame menu ferme)
local taiMenuWasOpen = false
hook.Add("Think", "Ark_TaiJutsu_CloseInfoOnInventoryClose", function()
    local open = (ArkInventory and IsValid(ArkInventory.frame)) or false
    if taiMenuWasOpen and not open then
        TaiJutsu_CleanupInfoPanels()
    end
    taiMenuWasOpen = open
end)

-- Passe unique au chargement : purge d'eventuels orphelins pre-refresh (lua_refresh DEV)
TaiJutsu_CleanupInfoPanels()

function ArkInventory.BuildTaiJutsuInfoPanel(parent, key, data, learnedLevel, skillPoints, isUnlocked, canUnlock, hasRequiredGrade, prereqLearned)
    if not IsValid(ArkInventory.frame) then return end -- jamais de panels orphelins frame fermee

    local S = ArkInventoryUI.Scale or 1
    local function RX(x) return x * S end
    local function RY(y) return y * S end

    for _, k in ipairs(TAI_INFO_KEYS) do
        if IsValid(ArkInventory._taijutsuState[k]) then ArkInventory._taijutsuState[k]:Remove() end
    end

    local logo = vgui.Create("DImage", parent)
    ArkInventory._taijutsuState.jutsuLogo = logo
    local lgSize = RX(160)
    local lgX, lgY = ArkInventoryUI.CalcPos({ x = 1550, y = 290 })
    logo:SetSize(lgSize, lgSize)
    logo:SetPos(lgX, lgY)
    logo:SetImage(ARK_JutsuIconPath(data.icon))
    logo:SetZPos(1001)

    local videoSlot = vgui.Create("DImage", parent)
    ArkInventory._taijutsuState.videoSlot = videoSlot
    local vsW, vsH = ArkInventoryUI.CalcSize({ w = 535, h = 268 })
    local vsX, vsY = ArkInventoryUI.CalcPos({ x = 1362, y = 492 })
    videoSlot:SetSize(vsW, vsH)
    videoSlot:SetPos(vsX, vsY)
    videoSlot:SetImage("ark_naturev2/ark_videoslot.png")
    videoSlot:SetZPos(1001)

    local upgradeBtn = vgui.Create("DButton", parent)
    ArkInventory._taijutsuState.upgradeBtn = upgradeBtn
    local ubW, ubH = ArkInventoryUI.CalcSize({ w = 293, h = 68 })
    local ubX, ubY = ArkInventoryUI.CalcPos({ x = 1492, y = 951 })
    upgradeBtn:SetSize(ubW, ubH)
    upgradeBtn:SetPos(ubX, ubY)
    upgradeBtn:SetZPos(1005)

    local maxLvl = data.max_level or 1
    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end
    local gradeIdx = GetIdx(playerGrade)
    local reqIdx   = GetIdx(data.prereq_grade)
    local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
    local needKey  = data.prereq_jutsu
    local learnedTbl = LocalPlayer().Ark_TaiJutsus or {}
    local prereqOK = not needKey or (learnedTbl[needKey] or 0) > 0

    local btnText, btnEnabled
    if learnedLevel >= maxLvl then
        btnText    = "Niveau Maximum"
        btnEnabled = false
    elseif not isUnlocked then
        if not gradeOK then
            btnText    = "Grade requis (" .. (data.prereq_grade or "?") .. ")"
            btnEnabled = false
        elseif not prereqOK then
            btnText    = "Prérequis requis"
            btnEnabled = false
        elseif skillPoints < (data.skill_point_cost or 1) then
            btnText    = "Points insuffisants (" .. (data.skill_point_cost or 1) .. " PC)"
            btnEnabled = false
        else
            btnText    = "Débloquer (" .. (data.skill_point_cost or 1) .. " PC)"
            btnEnabled = true
        end
    else
        btnText    = "Améliorer (" .. (data.skill_point_cost or 1) .. " PC)"
        btnEnabled = skillPoints >= (data.skill_point_cost or 1) and learnedLevel < maxLvl
    end

    upgradeBtn:SetText("")
    upgradeBtn:SetEnabled(btnEnabled)
    upgradeBtn._txt = btnText

    local btnMat = Material("ark_naturev2/ark_bouton_ameliorer.png", "smooth noclamp")
    upgradeBtn.Paint = function(s, w, h)
        s:SetText("")
        local alpha = (ArkInventory._taijutsuState.upgrading or not s:IsEnabled()) and 100 or (s:IsHovered() and 255 or 200)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(btnMat)
        surface.DrawTexturedRect(0, 0, w, h)
        draw.SimpleText(s._txt, "ArkJutsu_Stat", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    upgradeBtn.DoClick = function()
        if ArkInventory._taijutsuState.upgrading then return end

        local currentSP = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
        local cost = data.skill_point_cost or 0
        if currentSP < cost then return end

        local currentLevel = (LocalPlayer().Ark_TaiJutsus or {})[key] or 0
        if currentLevel >= (data.max_level or 1) then return end

        surface.PlaySound(currentLevel == 0 and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")

        LocalPlayer().Ark_TaiJutsus = LocalPlayer().Ark_TaiJutsus or {}
        LocalPlayer().Ark_TaiJutsus[key] = currentLevel + 1
        LocalPlayer():SetNWInt("CharacterSkillPoints", currentSP - cost)

        net.Start("Ark_TaiJutsuUpgrade")
        net.WriteString(key)
        net.SendToServer()

        local newLvl = currentLevel + 1
        local newSP = currentSP - cost
        ArkInventory.BuildTaiJutsuInfoPanel(
            parent, key, data,
            newLvl, newSP,
            true, false, hasRequiredGrade, prereqLearned
        )

        if IsValid(ArkInventory._taijutsuState.spLabel) then
            ArkInventory._taijutsuState.spLabel:SetText("Points de compétence : " .. newSP)
            ArkInventory._taijutsuState.spLabel:SizeToContents()
        end

        local ref = ArkInventory._taijutsuIcons and ArkInventory._taijutsuIcons[key]
        if ref and IsValid(ref.btn) then
            ref.btn:SetColor(color_white)
        end
    end

    local levelColumn = vgui.Create("DPanel", parent)
    ArkInventory._taijutsuState.levelColumn = levelColumn
    local colW, colH = RX(40), RY(188)
    local colX, colY = ArkInventoryUI.CalcPos({ x = 1465, y = 277 })
    levelColumn:SetSize(colW, colH)
    levelColumn:SetPos(colX, colY)
    levelColumn:SetZPos(1001)
    levelColumn.Paint = function(s, w, h)
        draw.RoundedBox(12, 0, 0, w, h, _CP[1])
    end

    local itemH = colH / maxLvl
    for i = 1, maxLvl do
        local lbl = vgui.Create("DLabel", levelColumn)
        lbl:SetFont("ArkJutsu_Title")
        lbl:SetText(i)
        lbl:SetSize(colW, itemH)
        lbl:SetPos(0, (i - 1) * itemH)
        lbl:SetContentAlignment(5)
        if i <= learnedLevel then
            lbl:SetTextColor(Color(255, 255, 255))
            if i == learnedLevel then
                lbl.Paint = function(s, w, h)
                    surface.SetDrawColor(0, 150, 255, 255)
                    surface.DrawRect(w * 0.2, h - RY(6), w * 0.6, RY(3))
                end
            end
        else
            lbl:SetTextColor(Color(80, 80, 80))
        end
    end

    local statsPanel = vgui.Create("DPanel", parent)
    ArkInventory._taijutsuState.jutsuStats = statsPanel
    local stW, _ = ArkInventoryUI.CalcSize({ w = 530, h = 0 })
    local stX, stY = ArkInventoryUI.CalcPos({ x = 1365, y = 765 })
    local _, limitY = ArkInventoryUI.CalcPos({ x = 0, y = 945 })
    statsPanel:SetPos(stX, stY)
    statsPanel:SetWide(stW)
    statsPanel:SetTall(limitY - stY)
    statsPanel:SetZPos(1001)
    statsPanel.Paint = function() end

    local titleLbl = vgui.Create("DLabel", statsPanel)
    titleLbl:SetFont("ArkJutsu_Title")
    titleLbl:SetTextColor(Color(255, 255, 255))
    titleLbl:SetText(data.name or key)
    titleLbl:Dock(TOP)
    titleLbl:DockMargin(RX(10), RY(5), 0, RY(5))
    titleLbl:SizeToContents()

    local lvlIdx  = (data.levels and data.levels[learnedLevel + 1]) and (learnedLevel + 1) or learnedLevel
    local lvlData = (data.levels and (data.levels[learnedLevel + 1] or data.levels[learnedLevel])) or {}

    local function EQv(stat, fallback)
        return (ARK_EQ and ARK_EQ.DisplayStat) and ARK_EQ.DisplayStat(key, stat, lvlIdx, fallback) or fallback
    end

    -- ── BLOC DES PREREQUIS (13/08/2026) ───────────────────────────────────
    --
    -- Ils etaient CALCULES — le bouton savait afficher « Prerequis requis » —
    -- mais jamais MONTRES : le joueur lisait un refus sans savoir ce qui lui
    -- manquait. Ni quel grade, ni quelle technique parente. Il devait deviner.
    --
    -- Publie en global parce que le kenjutsu a son PROPRE panneau, dans un
    -- autre addon, et doit afficher exactement la meme chose. Une seule
    -- ecriture, deux appelants : sinon les deux divergent au premier ajustement.
    function ARK_JUTSU_BuildPrereqMarkup(donnees, arbre, apprises, niveauActuel)
        donnees  = donnees or {}
        arbre    = arbre or {}
        apprises = apprises or {}

        local VERT, ROUGE, GRIS = "<colour=120,230,140>", "<colour=235,110,110>", "<colour=170,170,180>"
        local function ligne(ok, texte)
            return (ok and (VERT .. "✔ ") or (ROUGE .. "✖ ")) .. texte .. "</colour>"
        end

        local lignes = {}

        if donnees.prereq_grade then
            local function idx(g)
                if not ARK_GRADES_ORDERED then return nil end
                for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
            end
            local mien  = idx(LocalPlayer():GetNWString("CharacterGrade", "genin"))
            local exige = idx(donnees.prereq_grade)
            local ok    = (not exige) or (mien and mien >= exige) or false
            lignes[#lignes + 1] = ligne(ok, "Grade " .. tostring(donnees.prereq_grade))
        end

        -- Technique parente : on affiche son NOM, pas sa cle. « tai_bourrasque »
        -- ne veut rien dire pour un joueur.
        local cle = donnees.prereq_jutsu
        if cle then
            local parent = arbre[cle]
            lignes[#lignes + 1] = ligne((apprises[cle] or 0) > 0,
                "Technique : " .. ((parent and parent.name) or cle))
        end

        local cout = donnees.skill_point_cost or 1
        local pts  = LocalPlayer():GetNWInt("CharacterSkillPoints", 0)
        lignes[#lignes + 1] = ligne(pts >= cout, cout .. " point(s) de compétence")

        local maxi = donnees.max_level or 1
        lignes[#lignes + 1] = GRIS .. "Niveau " .. tostring(niveauActuel or 0) .. " / " .. maxi .. "</colour>"

        return "\n\n<font=ArkJutsu_Stat><colour=255,200,110>PRÉREQUIS</colour>\n" ..
               table.concat(lignes, "\n") .. "</font>"
    end

    local function BuildMarkup()
        local cG  = "<colour=200,200,200>"
        local str = "<font=ArkJutsu_Desc>" .. cG .. "Ce taijutsu"
        -- Les techniques lisent chakra_cost, sinon stamina_cost (meme reserve de chakra)
        local vChakra = EQv("chakra_cost", lvlData.chakra_cost) or EQv("stamina_cost", lvlData.stamina_cost)
        local vDamage = EQv("damage", lvlData.damage)
        local vRadius = EQv("radius", lvlData.radius) or EQv("aoe_radius", lvlData.aoe_radius)
        local vStun   = EQv("stun_duration", lvlData.stun_duration)
        local vCd     = EQv("cooldown", lvlData.cooldown)
        if vChakra and vChakra ~= 0 then
            str = str .. " coûte <font=ArkJutsu_Stat><colour=120,180,255>" .. vChakra .. " chakra</colour></font>"
        end
        if vDamage and vDamage ~= 0 then
            str = str .. " inflige <font=ArkJutsu_Stat><colour=255,90,90>" .. vDamage .. " dégâts</colour></font>"
        end
        if vRadius and vRadius ~= 0 then
            str = str .. " sur une zone de <font=ArkJutsu_Stat><colour=100,255,150>" .. vRadius .. "</colour></font>"
        end
        if vStun and vStun ~= 0 then
            str = str .. " étourdit <font=ArkJutsu_Stat><colour=200,150,255>" .. vStun .. "s</colour></font>"
        end
        str = str .. "."
        if vCd and vCd ~= 0 then
            str = str .. " Cooldown : <font=ArkJutsu_Stat><colour=255,220,80>" .. vCd .. "s</colour></font>."
        end
        if lvlData.description and lvlData.description ~= "" then
            str = str .. "\n\n" .. cG .. lvlData.description .. "</colour>"
        end
        str = str .. "</colour></font>"
        str = str .. ARK_JUTSU_BuildPrereqMarkup(data, TAIJUTSU_TREE or {},
            LocalPlayer().Ark_TaiJutsus or {}, learnedLevel)
        return str
    end

    local descMarkup = markup.Parse(BuildMarkup(), statsPanel:GetWide() - RX(20))
    local descContainer = vgui.Create("DPanel", statsPanel)
    descContainer:Dock(FILL)
    descContainer.Paint = function(s, w, h)
        descMarkup:Draw(0, 0, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

function ArkInventory.BuildTaiJutsuInfo(info, key, data, lvlNow, skillPoints)
    if not IsValid(info) then return end

    local S = ArkInventoryUI.Scale or 1
    local targetAlpha = 255
    info:SetAlpha(0)
    info:AlphaTo(targetAlpha, 0.4, 0)
    info:SetWide(460 * S)

    if not IsValid(info.Content) then
        info.Content = vgui.Create("DPanel", info)
        info.Content:SetSize(info:GetWide(), info:GetTall())
        info.Content.Paint = function() end
    end
    local pnl = info.Content
    pnl:Clear()
    pnl:SetWide(info:GetWide())

    info.Paint = function(p, w, h)
        local alpha = p:GetAlpha()
        draw.RoundedBox(12, 0, 0, w, h, Color(15, 24, 34, alpha * 0.98))

        surface.SetDrawColor(30, 45, 60, alpha * 0.8)
        draw.RoundedBoxEx(12, 0, 0, w, 35 * S, Color(25, 35, 45, alpha), true, true, false, false)

        draw.SimpleText(
            data.name or key,
            "ArkJutsu_Title",
            w / 2, 17 * S,
            color_white,
            TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER
        )

        surface.SetDrawColor(255, 200, 80, alpha * 0.1)
        surface.DrawOutlinedRect(0, 0, w, h, 2)
    end

    local lvlMax = data.max_level or 1
    local nextLvl = (data.levels and data.levels[math.min(lvlNow + 1, lvlMax)]) or {}
    local yPos = 45 * S

    local function AddLine(txt, color, font)
        local l = vgui.Create("DLabel", pnl)
        l:SetPos(20 * S, yPos)
        l:SetFont(font or "ArkJutsu_Stat")
        l:SetColor(color or color_white)
        l:SetText(txt)
        l:SizeToContents()
        yPos = yPos + l:GetTall() + 2 * S
        return l
    end

    AddLine("Niveau : " .. lvlNow .. "/" .. lvlMax, Color(255, 200, 80))

    local statsMapping = {
        { key = "chakra_cost", label = "Coût Chakra" },
        { key = "cooldown", label = "Recharge" },
        { key = "duration", label = "Durée" },
        { key = "damage", label = "Dégâts" },
        { key = "range", label = "Portée" },
        { key = "radius", label = "Rayon" },
    }

    local statsToDraw = {}
    local lvlData = nextLvl
    for _, s in ipairs(statsMapping) do
        if lvlData[s.key] and lvlData[s.key] ~= 0 then
            table.insert(statsToDraw, s)
        end
    end

    if #statsToDraw > 0 then
        local grid = vgui.Create("DGrid", pnl)
        grid:SetPos(20 * S, yPos)
        grid:SetCols(2)
        grid:SetColWide(210 * S)
        grid:SetRowHeight(25 * S)

        for _, stat in ipairs(statsToDraw) do
            local label = vgui.Create("DLabel")
            label:SetFont("ArkJutsu_Stat")
            label:SetText("â€¢ " .. stat.label .. " : " .. lvlData[stat.key])
            label:SetTextColor(Color(200, 200, 200))
            label:SizeToContents()
            grid:AddItem(label)
        end
        yPos = yPos + (math.ceil(#statsToDraw / 2) * 25 * S) + 15 * S
    end

    if lvlData.description then
        local descContainer = vgui.Create("DPanel", pnl)
        descContainer:SetPos(15 * S, yPos)
        descContainer:SetWide(info:GetWide() - 30 * S)

        local desc = vgui.Create("RichText", descContainer)
        desc:Dock(FILL)
        desc:SetVerticalScrollbarEnabled(false)

        local content = lvlData.description
        local function AppendStyledText(text)
            local parts = string.Split(text, "[PvP]")
            for i, part in ipairs(parts) do
                desc:InsertColorChange(255, 255, 255, 255)
                desc:AppendText(part)
                if i < #parts then
                    desc:InsertColorChange(255, 80, 80, 255)
                    desc:AppendText("[PvP]")
                end
            end
        end

        desc.Paint = function(s, w, h)
            desc:SetFontInternal("ArkJutsu_Desc")
        end

        AppendStyledText(content)

        surface.SetFont("ArkJutsu_Desc")
        local w_text, _ = surface.GetTextSize(content)
        local lines = math.ceil(w_text / (descContainer:GetWide() - 20))
        local calculatedHeight = (lines * 22) + 15

        descContainer:SetTall(calculatedHeight * S)
        descContainer.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, _CP[2])
        end

        yPos = yPos + descContainer:GetTall() + 20 * S
    end

    info:SetTall(yPos + 60 * S)
    pnl:SetTall(info:GetTall())

    local btn = vgui.Create("DButton", pnl)
    btn:SetPos(20 * S, info:GetTall() - 50 * S)
    btn:SetSize(info:GetWide() - 40 * S, 40 * S)

    local playerGrade = LocalPlayer():GetNWString("CharacterGrade", "genin")
    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do
            if gg == g then return i end
        end
        return nil
    end

    local gradeIdx = GetIdx(playerGrade)
    local reqIdx   = GetIdx(data.prereq_grade)
    local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
    local needKey = data.prereq_jutsu
    local prereqOK = not needKey or (LocalPlayer().Ark_TaiJutsus and (LocalPlayer().Ark_TaiJutsus[needKey] or 0) > 0)
    local unlocked = lvlNow > 0

    if lvlNow >= lvlMax then
        btn:SetText("Niveau Maximum")
        btn:SetEnabled(false)
    elseif not unlocked then
        if not gradeOK then
            btn:SetText("Grade requis")
            btn:SetEnabled(false)
        elseif not prereqOK then
            btn:SetText("Prérequis requis")
            btn:SetEnabled(false)
        elseif skillPoints < (data.skill_point_cost or 1) then
            btn:SetText("Points insuffisants")
            btn:SetEnabled(false)
        else
            btn:SetText("Débloquer (" .. data.skill_point_cost .. " PC)")
        end
    else
        btn:SetText("Améliorer (" .. data.skill_point_cost .. " PC)")
        btn:SetEnabled(skillPoints >= (data.skill_point_cost or 1))
    end

    btn._txt = btn:GetText()
    btn.Paint = function(s, w, h)
        s:SetText("")
        local col = (ArkInventory._taijutsuState.upgrading or not s:IsEnabled()) and Color(60, 60, 60) or Color(30, 45, 60)
        if s:IsHovered() and s:IsEnabled() and not ArkInventory._taijutsuState.upgrading then col = Color(40, 60, 80) end
        draw.RoundedBox(8, 0, 0, w, h, col)
        draw.SimpleText(ArkInventory._taijutsuState.upgrading and "Amélioration..." or s._txt, "ArkJutsu_Stat", w/2, h/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn.DoClick = function(s)
        if ArkInventory._taijutsuState.upgrading then return end
        local cost = data.skill_point_cost or 0
        if skillPoints < cost then return end

        surface.PlaySound(not unlocked and "ark_ui/ark_nature/ark_jutsu_unlock.wav" or "ark_ui/ark_nature/ark_jutsu_upgrade.wav")
        ArkInventory._taijutsuState.upgrading = true
        LocalPlayer().Ark_TaiJutsus[key] = lvlNow + 1
        LocalPlayer():SetNWInt("CharacterSkillPoints", skillPoints - cost)

        ArkInventory.BuildTaiJutsuInfo(info, key, data, lvlNow + 1, skillPoints - cost)

        if IsValid(ArkInventory._taijutsuState.spLabel) then
            ArkInventory._taijutsuState.spLabel:SetText("Points : " .. (skillPoints - cost))
            ArkInventory._taijutsuState.spLabel:SizeToContents()
        end

        net.Start("Ark_TaiJutsuUpgrade")
        net.WriteString(key)
        net.SendToServer()
    end
end

hook.Add("OnTaiJutsuUpdated", "Ark_RedrawTaiJutsuRef", function()
    if not ArkInventory then return end
    if not (IsValid(ArkInventory.frame)
        and ArkInventory.CurrentView == "taijutsu"
        and IsValid(ArkInventory.frame.Content)) then
        return
    end
    if ArkInventory._taijutsuState.upgrading then return end

    local ply = LocalPlayer()
    local sp  = ply:GetNWInt("CharacterSkillPoints", 0)
    local learned = ply.Ark_TaiJutsus or {}
    local tree = TAIJUTSU_TREE or {}
    local playerGrade = ply:GetNWString("CharacterGrade", "genin")

    if IsValid(ArkInventory._taijutsuState.spLabel) then
        ArkInventory._taijutsuState.spLabel:SetText("Points de compétence : " .. sp)
        ArkInventory._taijutsuState.spLabel:SizeToContents()
    end

    local function GetIdx(g)
        if not ARK_GRADES_ORDERED then return nil end
        for i, gg in ipairs(ARK_GRADES_ORDERED) do if gg == g then return i end end
        return nil
    end

    if ArkInventory._taijutsuIcons then
        for key, ref in pairs(ArkInventory._taijutsuIcons) do
            if IsValid(ref.btn) then
                local data = ref.data
                local lvl = learned[key] or 0
                local unlocked = lvl > 0
                local needKey = data.prereq_jutsu
                local prereqOK = not needKey or (learned[needKey] or 0) > 0
                local gradeIdx, reqIdx = GetIdx(playerGrade), GetIdx(data.prereq_grade)
                local gradeOK  = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
                local canUnlock = prereqOK and gradeOK and not unlocked and sp >= (data.skill_point_cost or 1)
                ref.btn:SetColor((unlocked or canUnlock) and color_white or Color(50, 50, 50, 255))
            end
        end
    end

    if ArkInventory._taijutsuState.lastOpenKey then
        local key  = ArkInventory._taijutsuState.lastOpenKey
        local data = tree[key]
        if data then
            local lvlNow = learned[key] or 0
            local needKey = data.prereq_jutsu
            local prereqOK = not needKey or (learned[needKey] or 0) > 0
            local gradeIdx, reqIdx = GetIdx(playerGrade), GetIdx(data.prereq_grade)
            local gradeOK = not reqIdx or (gradeIdx and gradeIdx >= reqIdx)
            local canUnlock = prereqOK and gradeOK and (lvlNow == 0) and sp >= (data.skill_point_cost or 1)
            ArkInventory.BuildTaiJutsuInfoPanel(
                ArkInventory.frame.Content,
                key, data, lvlNow, sp,
                lvlNow > 0, canUnlock, gradeOK, prereqOK
            )
        end
    end
end)


-- ── L'ART A CHANGE : reconstruire la vue ouverte ───────────────────────────
--
-- DrawTaiJutsu capture l'art, les points et les techniques apprises au moment
-- ou il construit l'ecran. Apres un « Changer d'art », le client recoit
-- pourtant les bonnes donnees — Ark_TaiJutsus est REMPLACE et non fusionne, et
-- la base est correcte. Mais le panneau deja affiche gardait l'etat d'avant :
-- anciennes techniques encore visibles, grisage inchange, impossible de
-- rechoisir. D'ou l'impression que le bouton ne faisait rien.
--
-- On ne reconstruit QUE sur changement d'art, pas a chaque amelioration :
-- celle-ci a deja son animation et son panneau, un rebuild la ferait clignoter.
local function ArtCourant()
    local lp = LocalPlayer()
    return (IsValid(lp) and lp.Ark_GetArt) and lp:Ark_GetArt() or ""
end

local function RafraichirSiArtChange()
    if not ArkInventory or not IsValid(ArkInventory.frame) then return end
    if ArkInventory.CurrentView ~= "taijutsu" then return end
    if ArtCourant() == ArkInventory._taiBuiltArt then return end

    -- La technique ouverte a droite peut avoir disparu avec le reset.
    ArkInventory._taijutsuState = ArkInventory._taijutsuState or {}
    ArkInventory._taijutsuState.lastOpenKey = nil
    ArkInventory.RefreshUI()
end

-- Le message reseau du reset et la variable reseau de l'art ne voyagent pas par
-- le meme canal : le premier arrive tout de suite, la seconde au prochain
-- instantane. Un seul controle immediat raterait donc le changement une fois sur
-- deux. On repasse quelques fois, le temps que les deux soient la.
local function RafraichirAvecRelances()
    RafraichirSiArtChange()
    for _, delai in ipairs({ 0.2, 0.6, 1.2 }) do
        timer.Simple(delai, RafraichirSiArtChange)
    end
end

hook.Add("OnTaiJutsuUpdated", "ARK_Art_RebuildOnChange", RafraichirAvecRelances)
hook.Add("Ark_JutsusUpdated", "ARK_Art_RebuildOnChange2", RafraichirAvecRelances)

-- ── REGLAGE EN DIRECT DES EMPLACEMENTS KENJUTSU ────────────────────────────
--
-- Les positions viennent d'un miroir du taijutsu (axe y = 1145). Le fond
-- dessine n'etant pas un miroir parfait, un emplacement peut tomber a cote de
-- son cercle. Le corriger par capture d'ecran interposee coute trois
-- allers-retours pour un decalage qui se voit instantanement a l'ecran.
--
-- Cette commande deplace un rang et redessine tout de suite. Les valeurs sont
-- en repere 1920x1080, comme le reste du fichier. Elles vivent en memoire :
-- une fois le bon reglage trouve, il faut me le donner pour que je l'ecrive
-- dans ARK_KEN_RETOUCHE, sinon il disparait a la reconnexion.
-- ── MODE PLACEMENT ─────────────────────────────────────────────────────────
--
-- `ark_ken_place` rend les icones kenjutsu deplacables a la souris. On pose
-- l'icone au bon endroit, elle imprime ses coordonnees definitives, et je les
-- ecris en dur. C'est immediat et exact, la ou un reglage au clavier par pas
-- cumulatifs derive et se voit mal.
--
-- Le mode se coupe seul quand on le rappelle. Il ne persiste pas : un joueur
-- ne doit jamais pouvoir deplacer son arbre par accident.
concommand.Add("ark_ken_place", function()
    ARK_KEN_PLACEMENT = not ARK_KEN_PLACEMENT

    if ARK_KEN_PLACEMENT then
        MsgC(Color(120, 230, 140), "\n[KENJUTSU] mode placement ACTIF.\n")
        MsgC(Color(200, 200, 200), "   Attrape une icone et pose-la ou elle doit etre.\n")
        MsgC(Color(200, 200, 200), "   Elle affichera ses coordonnees au relachement.\n")
        MsgC(Color(170, 170, 180), "   ark_ken_place a nouveau pour sortir du mode.\n\n")
    else
        MsgC(Color(255, 200, 110), "\n[KENJUTSU] mode placement coupe — les icones redeviennent cliquables.\n\n")
    end

    if ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
end)

concommand.Add("ark_ken_nudge", function(_, _, args)
    ARK_KEN_RETOUCHE = ARK_KEN_RETOUCHE or {
        E = { x = 0, y = 0 }, D = { x = 0, y = 0 }, C = { x = 0, y = 0 },
        B = { x = 0, y = 0 }, S = { x = 0, y = 0 },
    }

    local function afficher()
        MsgC(Color(255, 200, 110), "[KENJUTSU] retouches courantes :\n")
        for _, r in ipairs({ "E", "D", "C", "B", "S" }) do
            local v = ARK_KEN_RETOUCHE[r] or { x = 0, y = 0 }
            MsgC(Color(200, 200, 200), string.format("   %s : x=%+d  y=%+d\n", r, v.x, v.y))
        end
        MsgC(Color(170, 170, 180), "   usage : ark_ken_nudge <rang> <dx> <dy>   |   ark_ken_nudge reset\n")
    end

    if not args[1] then return afficher() end

    if string.lower(args[1]) == "reset" then
        for _, r in ipairs({ "E", "D", "C", "B", "S" }) do ARK_KEN_RETOUCHE[r] = { x = 0, y = 0 } end
        MsgC(Color(120, 230, 140), "[KENJUTSU] retouches remises a zero.\n")
    else
        local rang = string.upper(args[1])
        if not ARK_KEN_RETOUCHE[rang] then
            MsgC(Color(235, 110, 110), "[KENJUTSU] rang inconnu : " .. tostring(args[1]) .. " (E, D, C, B ou S)\n")
            return
        end
        -- CUMULATIF : on tatonne par petits pas, on ne repart pas de zero a
        -- chaque essai. « encore 10 plus bas » doit s'ecrire tel quel.
        local v = ARK_KEN_RETOUCHE[rang]
        v.x = v.x + (tonumber(args[2]) or 0)
        v.y = v.y + (tonumber(args[3]) or 0)
        MsgC(Color(120, 230, 140), string.format("[KENJUTSU] %s -> x=%+d  y=%+d\n", rang, v.x, v.y))
    end

    if ArkInventory and ArkInventory.RefreshUI and IsValid(ArkInventory.frame) then
        ArkInventory.RefreshUI()
    end
    afficher()
end)

