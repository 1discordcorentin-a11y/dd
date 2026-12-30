-- oink.industries
-- lua source: addons/ark_boutique/lua/autorun/sh_ark_gemmes.lua
-- ─────────────────────────────────────────────────────────────────────────────
-- DEUX SOLDES DE GEMMES (depuis le 16/09/2026)
--
--   bleues  (ark_players.gemmes)         : achetees en argent reel sur la
--                                          boutique. Prix de base partout.
--   jaunes  (ark_players.gemmes_jaunes)  : gagnees gratuitement — presence,
--                                          reactions Discord, invitations,
--                                          tickets, bonus de bienvenue, PAIE
--                                          STAFF. Tout coute le DOUBLE.
--
-- Un prix, dans tout le code, est TOUJOURS exprime en bleues. La conversion
-- vers les jaunes se fait ici et nulle part ailleurs.
--
-- Quand une depense n'impose pas sa devise, on prend d'abord les jaunes si
-- elles couvrent le double du prix (ce sont les gemmes gratuites, autant les
-- consommer en premier), sinon les bleues au prix de base. Ce choix automatique
-- ne sert plus qu'aux appels serveur : une depense d'un JOUEUR impose toujours
-- la devise qu'il a choisie a l'ecran (voir « LE JOUEUR CHOISIT », plus bas).
-- ─────────────────────────────────────────────────────────────────────────────
ARK_GEMS = ARK_GEMS or {}
ARK_GEMS.RATIO_JAUNE = 2

function ARK_GEMS.Devise(d)
    if d == "jaune" then return "jaune" end
    return "bleu"
end

function ARK_GEMS.Colonne(d)
    return ARK_GEMS.Devise(d) == "jaune" and "gemmes_jaunes" or "gemmes"
end

function ARK_GEMS.NW(d)
    return ARK_GEMS.Devise(d) == "jaune" and "ark_gems_jaunes" or "ark_gems"
end

-- « 1 500 gemmes jaunes » / « 1 500 gemmes bleues »
function ARK_GEMS.Nom(d, n)
    local s = n and (string.Comma(n) .. " ") or ""
    return s .. "gemmes " .. (ARK_GEMS.Devise(d) == "jaune" and "jaunes" or "bleues")
end

-- Prix a payer dans la devise donnee, a partir du prix de base (bleues).
function ARK_GEMS.Prix(prixBleu, d)
    prixBleu = tonumber(prixBleu) or 0
    if ARK_GEMS.Devise(d) == "jaune" then return prixBleu * ARK_GEMS.RATIO_JAUNE end
    return prixBleu
end

function ARK_GEMS.Solde(ply, d)
    if not IsValid(ply) then return 0 end
    d = ARK_GEMS.Devise(d)
    if CLIENT and ArkBoutique and ply == LocalPlayer() then
        -- Le cache client suit l'envoi net du serveur : il est plus frais que
        -- la variable reseau juste apres une transaction.
        if d == "jaune" and ArkBoutique.CachedGemsJaunes then return ArkBoutique.CachedGemsJaunes end
        if d == "bleu" and ArkBoutique.CachedGems then return ArkBoutique.CachedGems end
    end
    return ply:GetNWInt(ARK_GEMS.NW(d), 0)
end

-- Quelle devise paierait ce prix de base ? nil si aucune ne suffit.
function ARK_GEMS.DeviseChoisie(ply, prixBleu, imposee)
    if imposee then
        local d = ARK_GEMS.Devise(imposee)
        return ARK_GEMS.Solde(ply, d) >= ARK_GEMS.Prix(prixBleu, d) and d or nil
    end
    if ARK_GEMS.Solde(ply, "jaune") >= ARK_GEMS.Prix(prixBleu, "jaune") then return "jaune" end
    if ARK_GEMS.Solde(ply, "bleu") >= ARK_GEMS.Prix(prixBleu, "bleu") then return "bleu" end
    return nil
end

function ARK_GEMS.PeutPayer(ply, prixBleu, imposee)
    return ARK_GEMS.DeviseChoisie(ply, prixBleu, imposee) ~= nil
end

-- « 1 000 gemmes bleues ou 2 000 jaunes »
function ARK_GEMS.Libelle(prixBleu)
    return string.Comma(ARK_GEMS.Prix(prixBleu, "bleu")) .. " gemmes bleues ou "
        .. string.Comma(ARK_GEMS.Prix(prixBleu, "jaune")) .. " jaunes"
end

-- « 200 bleues ou 400 jaunes » : la meme chose, pour les libelles etroits.
function ARK_GEMS.Court(prixBleu)
    return string.Comma(ARK_GEMS.Prix(prixBleu, "bleu")) .. " bleues ou "
        .. string.Comma(ARK_GEMS.Prix(prixBleu, "jaune")) .. " jaunes"
end

-- ─────────────────────────────────────────────────────────────────────────────
-- LE JOUEUR CHOISIT SA DEVISE (23/09/2026)
--
-- A chaque depense en jeu (resets, changements d'arbre, rerolls de KG et de
-- pupille, transfert de KG, compagnon, jetons), le joueur choisit : le prix en
-- bleues, ou le double en jaunes. On ne puise plus jamais dans une devise a sa
-- place.
--
-- Le client n'envoie QUE ce choix, jamais un prix ni un montant. Le serveur
-- recalcule le prix depuis sa propre config (Prix, ci-dessus), ne debite QUE la
-- devise choisie, sans jamais se rabattre sur l'autre, et rembourse dans cette
-- meme devise si l'action echoue apres le debit.
--
-- Sur le fil, 2 bits : 1 = bleues, 2 = jaunes. 0 et 3 ne sont pas des devises,
-- et un paquet trop court se lit 0 : « absent » ne devient jamais « bleu ».
-- Deux bits tiennent sous les plafonds de taille des messages existants.
-- ─────────────────────────────────────────────────────────────────────────────
ARK_GEMS.CODES = { bleu = 1, jaune = 2 }
local DEVISE_PAR_CODE = { [1] = "bleu", [2] = "jaune" }

-- Prix de base (en bleues) d'un reset ou d'un changement d'arbre : classe,
-- nature, art de combat, clan, kenjutsu, KG. Les ecrans l'affichent ; le
-- serveur le relit lui-meme au moment de debiter.
ARK_GEMS.PRIX_RESET = 200

-- LISTE BLANCHE : "bleu" ou "jaune", sinon nil. Devise(), elle, ramene tout le
-- reste a "bleu" : c'est voulu pour un credit, jamais pour un choix du joueur.
function ARK_GEMS.DeviseValide(d)
    if d == "bleu" or d == "jaune" then return d end
    return nil
end

-- « Pas assez de gemmes jaunes (400 requises). » ; sans devise, les deux prix.
function ARK_GEMS.Manque(prixBleu, d)
    d = ARK_GEMS.DeviseValide(d)
    if not d then return "Pas assez de gemmes (" .. ARK_GEMS.Libelle(prixBleu) .. ")." end
    return "Pas assez de " .. ARK_GEMS.Nom(d) .. " ("
        .. string.Comma(ARK_GEMS.Prix(prixBleu, d)) .. " requises)."
end

if SERVER then
    --- La devise choisie, lue dans le message en cours : "bleu", "jaune", ou
    --- nil (code 0 ou 3, paquet trop court ou bricole). A lire des la
    --- reception, avant tout traitement differe.
    function ARK_GEMS.LireDevise()
        return DEVISE_PAR_CODE[net.ReadUInt(2)]
    end
end

if CLIENT then
    --- Ecrit le choix dans le message en cours. Une valeur hors liste part en
    --- 0, que le serveur refuse.
    function ARK_GEMS.EcrireDevise(d)
        net.WriteUInt(ARK_GEMS.CODES[d] or 0, 2)
    end

    --- L'ECRAN DE PAIEMENT, le meme pour toutes les depenses en jeu.
    ---
    --- Un bouton par devise, avec son prix ; celui qu'on ne peut pas payer est
    --- grise et refuse le clic. Les deux soldes sont rappeles. Le serveur revoit
    --- tout : ce test n'evite qu'un aller-retour inutile.
    ---
    --- o.titre, o.texte : ce qu'on achete ; o.prix : prix de BASE (en bleues) ;
    --- o.onChoix(devise) : "bleu" ou "jaune" ; o.onAnnuler : facultatif.
    --- ARK_UI se charge apres la plupart des addons : on le lit a l'appel.
    function ARK_GEMS.Demander(o)
        o = o or {}
        local ply = LocalPlayer()
        local prix = tonumber(o.prix) or 0
        local pb, pj = ARK_GEMS.Prix(prix, "bleu"), ARK_GEMS.Prix(prix, "jaune")
        local okB = ARK_GEMS.PeutPayer(ply, prix, "bleu")
        local okJ = ARK_GEMS.PeutPayer(ply, prix, "jaune")
        local texte = "Vos soldes : " .. string.Comma(ARK_GEMS.Solde(ply, "bleu")) .. " bleues, "
            .. string.Comma(ARK_GEMS.Solde(ply, "jaune")) .. " jaunes."
        if o.texte and o.texte ~= "" then texte = o.texte .. "\n\n" .. texte end

        -- Un seul choix par ecran, meme sur un double clic.
        local fait = false
        local function Choisir(d)
            return function()
                if fait then return end
                fait = true
                if o.onChoix then o.onChoix(d) end
            end
        end
        local function Annuler()
            if fait then return end
            fait = true
            if o.onAnnuler then o.onAnnuler() end
        end

        local UI = ARK_UI
        if UI and UI.Dialog then
            return UI.Dialog{
                title = o.titre or "Paiement",
                text = texte,
                w = 600,
                onCancel = Annuler,
                buttons = {
                    { label = "ANNULER", style = "ghost", onClick = Annuler },
                    { label = string.Comma(pb) .. " BLEUES", style = "primary", color = UI.CYAN,
                      enabled = okB, onClick = Choisir("bleu") },
                    { label = string.Comma(pj) .. " JAUNES", style = "primary", color = UI.GOLD,
                      enabled = okJ, onClick = Choisir("jaune") },
                },
            }
        end

        -- Repli sans ARK_UI : la boite native, avec les seules devises payables.
        local args = {}
        if okB then args[#args + 1] = string.Comma(pb) .. " bleues" args[#args + 1] = Choisir("bleu") end
        if okJ then args[#args + 1] = string.Comma(pj) .. " jaunes" args[#args + 1] = Choisir("jaune") end
        args[#args + 1] = "Annuler"
        args[#args + 1] = Annuler
        return Derma_Query(texte, o.titre or "Paiement", unpack(args))
    end
end

