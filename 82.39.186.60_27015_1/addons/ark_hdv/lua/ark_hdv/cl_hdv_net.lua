-- oink.industries
-- lua source: addons/ark_hdv/lua/ark_hdv/cl_hdv_net.lua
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

ArkHDV = ArkHDV or {}
ArkHDV.ClientData = ArkHDV.ClientData or {}
ArkHDV.ClientData.Listings = {}
ArkHDV.ClientData.MyListings = {}
ArkHDV.ClientData.TotalCount = 0
ArkHDV.ClientData.CurrentPage = 1

ArkHDV.ClientData.History = {}
ArkHDV.ClientData.HistoryTotal = 0
ArkHDV.ClientData.HistoryPage = 1
ArkHDV.ClientData.HistoryFilter = "all"
ArkHDV.ClientData.Favorites = {}
ArkHDV.ClientData.Stats = {}

-- Panneau de filtres (sidebar). raretes = { commun=true, ... } ; vide = tout.
ArkHDV.Filtres = ArkHDV.Filtres or { raretes = {}, slot = "", prixMin = 0, prixMax = 0 }

net.Receive("ArkHDV_ReceiveListings", function()
    local totalCount = net.ReadUInt(32)
    local page       = net.ReadUInt(16)
    local count      = net.ReadUInt(16)

    local listings = {}
    for i = 1, count do
        table.insert(listings, {
            id         = net.ReadUInt(32),
            item_id    = net.ReadString(),
            price      = net.ReadUInt(32),
            amount     = net.ReadUInt(16),
            char_name  = net.ReadString(),
            created_at = net.ReadUInt(32),
            char_id    = net.ReadUInt(32),
            expires_at = net.ReadUInt(32),
        })
    end

    local requestID = net.BytesLeft() >= 4 and net.ReadUInt(32) or 0
    if requestID ~= (ArkHDV._requestID or 0) then return end
    if ArkHDV.Recu then ArkHDV.Recu("marche") end
    -- Verrou libéré DÈS la réception : le poser sans jamais le lever au retour
    -- figerait le défilement pour de bon.
    ArkHDV._chargement = false

    -- Réponse d'une page > 1 demandée AVANT un changement de filtre : elle
    -- appartient à l'ancienne liste. L'accepter mélangerait les deux filtres,
    -- écraserait CurrentPage (pages sautées) et pourrait geler le défilement
    -- via un faux drapeau de fin de liste.
    if page > 1 and (ArkHDV._genPage or 0) ~= (ArkHDV._gen or 0) then return end

    ArkHDV.ClientData.TotalCount = totalCount
    ArkHDV.ClientData.CurrentPage = page

    if page <= 1 then
        ArkHDV.ClientData.Listings = listings
        ArkHDV.ClientData.VuesID = {}
        ArkHDV.ClientData.Epuise = (count == 0) or (#listings >= totalCount)
        for _, l in ipairs(listings) do ArkHDV.ClientData.VuesID[l.id] = true end

        -- Remplacement de la grille EN PLACE quand la vue marché est déjà
        -- construite : reconstruire tout le panneau détruirait la sidebar de
        -- filtres — et donc le champ de prix dans lequel le joueur est en train
        -- de taper, à chaque frappe.
        if ArkHDV.RemplacerCartes and ArkHDV.RemplacerCartes(listings) then
            -- fait
        elseif ArkHDV.RefreshCurrentView then
            ArkHDV.RefreshCurrentView()
        end
    else
        -- Défilement infini : on AJOUTE à la suite.
        --
        -- Dédoublonnage par identifiant obligatoire. La pagination est en
        -- LIMIT/OFFSET sur un marché vivant : si une annonce est achetée entre
        -- deux pages, tout se décale d'un rang et la page suivante renvoie une
        -- ligne déjà affichée. Sans ce filtre, on verrait des doublons.
        local vues = ArkHDV.ClientData.VuesID or {}
        ArkHDV.ClientData.VuesID = vues

        local nouvelles = {}
        for _, l in ipairs(listings) do
            if not vues[l.id] then
                vues[l.id] = true
                nouvelles[#nouvelles + 1] = l
                ArkHDV.ClientData.Listings[#ArkHDV.ClientData.Listings + 1] = l
            end
        end

        -- Fin de liste. Une page vide, ou une page incomplète, veut dire qu'il
        -- n'y a plus rien derrière : sans ce drapeau, le défilement continuerait
        -- de réclamer des pages qui ne rapportent que des doublons, et finirait
        -- par se faire couper par l'anti-spam.
        if count == 0 or count < ArkHDV.Config.ITEMS_PER_PAGE then
            ArkHDV.ClientData.Epuise = true
        end

        -- On n'ajoute QUE les nouvelles cartes à la grille existante : passer
        -- par RefreshCurrentView reconstruirait tout le panneau et ramènerait
        -- le défilement en haut à chaque page.
        if ArkHDV.AjouterCartes then
            ArkHDV.AjouterCartes(nouvelles)
        elseif ArkHDV.RefreshCurrentView then
            ArkHDV.RefreshCurrentView()
        end
    end
end)

net.Receive("ArkHDV_ReceiveMyListings", function()
    local count = net.ReadUInt(16)

    local listings = {}
    for i = 1, count do
        table.insert(listings, {
            id             = net.ReadUInt(32),
            item_id        = net.ReadString(),
            price          = net.ReadUInt(32),
            amount         = net.ReadUInt(16),
            is_sold        = net.ReadBool(),
            collected      = net.ReadBool(),
            cancelled      = net.ReadBool(),
            expired        = net.ReadBool(),
            created_at     = net.ReadUInt(32),
            sold_timestamp = net.ReadUInt(32),
            expires_at     = net.ReadUInt(32),
        })
    end

    ArkHDV.ClientData.MyListings = listings
    if ArkHDV.Recu then ArkHDV.Recu("mes_ventes") end

    if ArkHDV.RefreshCurrentView then
        ArkHDV.RefreshCurrentView()
    end
end)

net.Receive("ArkHDV_ReceiveHistory", function()
    local totalCount = net.ReadUInt(32)
    local page       = net.ReadUInt(16)
    local count      = net.ReadUInt(16)

    local entries = {}
    for i = 1, count do
        table.insert(entries, {
            id             = net.ReadUInt(32),
            item_id        = net.ReadString(),
            price          = net.ReadUInt(32),
            amount         = net.ReadUInt(16),
            seller_name    = net.ReadString(),
            buyer_name     = net.ReadString(),
            sold_timestamp = net.ReadUInt(32),
            type           = net.ReadString(),
        })
    end

    ArkHDV.ClientData.History = entries
    ArkHDV.ClientData.HistoryTotal = totalCount
    ArkHDV.ClientData.HistoryPage = page
    if ArkHDV.Recu then ArkHDV.Recu("historique") end

    if ArkHDV.RefreshCurrentView then
        ArkHDV.RefreshCurrentView()
    end
end)

net.Receive("ArkHDV_ReceiveFavorites", function()
    local count = net.ReadUInt(16)
    ArkHDV.ClientData.Favorites = {}
    for i = 1, count do
        local itemID = net.ReadString()
        local alertPrice = net.ReadUInt(32)
        ArkHDV.ClientData.Favorites[itemID] = alertPrice
    end

    -- Pas de reconstruction : l'étoile est lue en direct dans le Paint des
    -- cartes (cl_hdv_panel.lua), elle change donc d'elle-même à l'image
    -- suivante. Rebâtir la vue ferait juste perdre le défilement en cours.
end)

net.Receive("ArkHDV_ReceiveStats", function()
    local itemID = net.ReadString()
    ArkHDV.ClientData.Stats[itemID] = {
        avg_price      = net.ReadUInt(32),
        min_price      = net.ReadUInt(32),
        max_price      = net.ReadUInt(32),
        total_sales    = net.ReadUInt(32),
        current_lowest = net.ReadUInt(32),
    }

    -- Ces statistiques sont demandées AU SURVOL d'une carte. Reconstruire toute
    -- la vue ici détruisait les 25 cartes et leurs modèles 3D à chaque passage
    -- de souris — et, avec le défilement infini, effaçait tout ce qui avait été
    -- chargé en ramenant la liste en haut. Seule l'infobulle est reconstruite.
    if ArkHDV.RafraichirInfobulle then
        ArkHDV.RafraichirInfobulle(itemID)
    end
end)

net.Receive("ArkHDV_PriceAlert", function()
    local itemID = net.ReadString()
    local price  = net.ReadUInt(32)
    local amount = net.ReadUInt(16)
    local cfg = ArkItemConfig and ArkItemConfig[itemID]
    local itemName = cfg and cfg.name or itemID

    chat.AddText(Color(255, 200, 0), "[HDV] ", Color(255, 255, 255),
        "Alerte: " .. itemName .. " en vente pour " .. ArkHDV.FormatPrice(price) .. " ryos !")
    surface.PlaySound("ark_sound/ark_click.wav")
end)

net.Receive("ArkHDV_Response", function()
    local success = net.ReadBool()
    local msg     = net.ReadString()
    local action  = net.ReadString()

    if ArkHDV.Notifier then ArkHDV.Notifier(success, msg, action) end

    if success then
        if action == "list" or action == "cancel" or action == "collect" or action == "collect_all" then
            ArkHDV.RequestMyListings()
        end
        if action == "buy" or action == "list" or action == "cancel" then
            ArkHDV.RequestListings()
        end
        if action == "favorite" then
            ArkHDV.RequestFavorites()
        end
    end
end)

-- @param page facultatif ; sans argument, recharge la première page (et donc
--        remet la liste à zéro côté réception).
function ArkHDV.RequestListings(page)
    page = math.max(1, math.floor(tonumber(page) or 1))

    -- Le serveur applique un anti-spam de 0,5 s sur ce message et rejette les
    -- envois trop rapprochés SANS RÉPONSE (sv_hdv_net.lua). Sans ces deux
    -- gardes, un défilement un peu vif partirait dans le vide et la liste
    -- resterait bloquée sans le moindre message d'erreur.
    if ArkHDV._chargement and page > 1 then return false end
    -- Une remise à zéro de la liste est en attente : demander la page suivante
    -- de l'ancienne liste n'a plus de sens, et l'envoyer TUERAIT le timer de la
    -- page 1 différée (le clic de filtre du joueur, donc).
    if page > 1 and timer.Exists("ArkHDV_Page1Differee") then return false end

    local maintenant = SysTime()
    local ecart = ArkHDV._dernierEnvoi and (maintenant - ArkHDV._dernierEnvoi) or 1
    if ecart < 0.55 then
        if page > 1 then return false end
        -- Une page 1 (changement de filtre) ne se JETTE pas : envoyée trop tôt
        -- elle serait avalée par l'anti-spam sans réponse, et le clic du joueur
        -- semblerait ignoré. On la rejoue dès que le délai le permet — la
        -- dernière demande gagne.
        timer.Create("ArkHDV_Page1Differee", 0.6 - ecart, 1, function()
            ArkHDV.RequestListings(1)
        end)
        return true
    end
    if page <= 1 then timer.Remove("ArkHDV_Page1Differee") end
    local recent={}
    for _,t in ipairs(ArkHDV._pagesMinute or {}) do if maintenant-t<61 then recent[#recent+1]=t end end
    ArkHDV._pagesMinute=recent
    if #recent>=55 then
        ArkHDV.Notice="Défilement en pause quelques secondes. Les annonces restent consultables."
        if page<=1 then timer.Create("ArkHDV_Page1Differee",math.max(1,61-(maintenant-recent[1])),1,function() ArkHDV.RequestListings(1) end) end
        return false
    end
    recent[#recent+1]=maintenant
    ArkHDV._dernierEnvoi = maintenant

    if page > 1 then
        ArkHDV._chargement = true
        -- La génération des filtres est figée À L'ENVOI : à la réception, si
        -- elle a bougé entre-temps, la réponse appartient à l'ancien filtre et
        -- doit être jetée. Le verrou garantit une seule page > 1 en vol, donc
        -- l'appariement envoi/réception tient sans toucher au protocole.
        ArkHDV._genPage = ArkHDV._gen or 0
    end
    ArkHDV.ClientData.CurrentPage = page

    -- Masque de raretés : bit 1 = commun, 2 = rare, 4 = épique, 8 = légendaire.
    local F = ArkHDV.Filtres or {}
    local masque = 0
    if istable(F.raretes) then
        if F.raretes.commun     then masque = masque + 1 end
        if F.raretes.rare       then masque = masque + 2 end
        if F.raretes.epique     then masque = masque + 4 end
        if F.raretes.legendaire then masque = masque + 8 end
    end

    ArkHDV._requestID = ((ArkHDV._requestID or 0) + 1) % 4294967295
    net.Start("ArkHDV_RequestListings")
        net.WriteString(ArkHDV.SelectedCategory or "all")
        net.WriteUInt(page, 16)
        net.WriteString(ArkHDV.SearchText or "")
        net.WriteString(ArkHDV.SelectedSort or "date_desc")
        net.WriteUInt(masque, 4)
        net.WriteString(F.slot or "")
        net.WriteUInt(math.max(0, math.floor(tonumber(F.prixMin) or 0)), 32)
        net.WriteUInt(math.max(0, math.floor(tonumber(F.prixMax) or 0)), 32)
        net.WriteUInt(ArkHDV._requestID, 32)
    net.SendToServer()

    -- Filet de sécurité : si la réponse n'arrive jamais (paquet rejeté malgré
    -- tout, joueur qui change de filtre entre-temps), le verrou se relâche seul
    -- au lieu de condamner le défilement pour la session.
    if page > 1 then
        timer.Create("ArkHDV_DeverrouChargement", 4, 1, function()
            ArkHDV._chargement = false
        end)
    end

    return true
end

function ArkHDV.RequestMyListings()
    net.Start("ArkHDV_RequestMyListings")
    net.SendToServer()
end

function ArkHDV.SendListItem(slotID, price, amount, expectedItem)
    net.Start("ArkHDV_ListItem")
        net.WriteUInt(slotID, 16)
        net.WriteUInt(price, 32)
        net.WriteUInt(amount, 16)
        net.WriteString(expectedItem or "")
    net.SendToServer()
end

function ArkHDV.SendBuyItem(listingID)
    net.Start("ArkHDV_BuyItem")
        net.WriteUInt(listingID, 32)
    net.SendToServer()
end

function ArkHDV.SendCancelListing(listingID)
    net.Start("ArkHDV_CancelListing")
        net.WriteUInt(listingID, 32)
    net.SendToServer()
end

function ArkHDV.SendCollectMoney(listingID)
    net.Start("ArkHDV_CollectMoney")
        net.WriteUInt(listingID, 32)
    net.SendToServer()
end

function ArkHDV.SendCollectAll()
    net.Start("ArkHDV_CollectAll")
    net.SendToServer()
end

function ArkHDV.RequestHistory()
    net.Start("ArkHDV_RequestHistory")
        net.WriteUInt(ArkHDV.ClientData.HistoryPage or 1, 16)
        net.WriteString(ArkHDV.ClientData.HistoryFilter or "all")
    net.SendToServer()
end

function ArkHDV.RequestFavorites()
    net.Start("ArkHDV_RequestFavorites")
    net.SendToServer()
end

function ArkHDV.SendToggleFavorite(itemID)
    net.Start("ArkHDV_ToggleFavorite")
        net.WriteString(itemID)
    net.SendToServer()
end

function ArkHDV.SendSetAlert(itemID, alertPrice)
    net.Start("ArkHDV_SetAlert")
        net.WriteString(itemID)
        net.WriteUInt(alertPrice, 32)
    net.SendToServer()
end

function ArkHDV.RequestStats(itemID)
    net.Start("ArkHDV_RequestStats")
        net.WriteString(itemID)
    net.SendToServer()
end

function ArkHDV.SendPreviewItem(itemID)
    net.Start("ArkHDV_PreviewItem")
        net.WriteString(itemID)
    net.SendToServer()
end


