-- oink.industries
-- lua source: addons/ark_voix_du_monde/lua/autorun/client/cl_vdm_annonce.lua
-- ============================================================================
--  LA VOIX DU MONDE — CE QUE LE JOUEUR RECOIT
--
--  Le serveur envoie le son lui-meme, avec un nom, une famille et une duree.
--  Ce fichier l'ecrit sur le disque du joueur, puis passe la main au visuel :
--  `ArkVDM.Play` monte l'hologramme dore, le sous-titre mot a mot et
--  l'animation de sortie.
--
--  IL NE DESSINE PLUS RIEN LUI-MEME. Le bandeau sobre qu'il tracait a servi le
--  temps que le visuel n'existe pas. Le garder afficherait deux annonces l'une
--  par-dessus l'autre.
--
--  ─────────────────────────────────────────────────────────────────────────
--  LE SON NE VIENT PAS D'INTERNET
--
--  La premiere version telechargeait un fichier sur un port a nous, ce qui
--  obligeait a l'ouvrir et publiait l'IP de la machine. Le son arrive
--  desormais par le canal du jeu, comme n'importe quel autre message. Il n'y a
--  plus d'adresse a valider, plus de connexion sortante, plus rien a attaquer.
--
--  C'EST LE VISUEL QUI JOUE LE SON, pas ce fichier. Il cale toute son animation
--  sur la duree reelle du canal audio et lit son amplitude image par image pour
--  faire respirer le noyau et avancer le sous-titre. Lui passer le chemin
--  plutot que de jouer nous-memes est ce qui garde l'image et la voix ensemble.
-- ============================================================================

if not CLIENT then return end

-- Le diagnostic, eteint par defaut : il n'a d'interet que quand on cherche
-- pourquoi un son ne part pas.
CreateClientConVar("ark_vdm_diag", "0", true, false,
    "1 pour journaliser ce que fait la lecture des annonces.")

--- TOUJOURS LE MEME NOM DE FICHIER. Une annonce par gain de KG, plusieurs par
--- semaine : nommer chaque fichier remplirait lentement le disque du joueur
--- avec des sons qu'il n'ecoutera jamais deux fois. Celui-ci est ecrase.
---
--- L'EXTENSION `.dat` EST VOULUE : c'est l'une des rares que `file.Write`
--- accepte. BASS lit le contenu, pas le nom — un OGG s'appelant `.dat` se joue
--- exactement pareil.
local FICHIER = "ark_vdm_annonce.dat"

--- Le poids maximum accepte, en caracteres base64. Une annonce en fait ~63 000, on
--- accepte le double et pas six fois plus.
--- Le serveur borne deja, celui-ci borne aussi : ce qui atterrit sur le disque
--- d'un joueur ne doit dependre d'aucun calcul fait ailleurs.
local PLAFOND_B64 = 120000

local function Diag(txt, ...)
    if not GetConVar("ark_vdm_diag"):GetBool() then return end
    MsgC(Color(150, 220, 150), "[Voix du Monde] " .. txt:format(...) .. "\n")
end

-- ── LA RECEPTION ────────────────────────────────────────────────────────────

ARK_BIGNET.Receive("ARK_VDM_Son", function(payload)
    if not istable(payload) then return end

    local b64 = payload.son
    local nom = payload.nom
    local kg  = payload.kg

    if not isstring(b64) or not isstring(nom) or not isstring(kg) then return end

    -- LE PLAFOND, AVANT DE DECODER. Decoder d'abord pour mesurer ensuite
    -- reviendrait a allouer ce qu'on voulait refuser.
    if #b64 == 0 or #b64 > PLAFOND_B64 then
        Diag("annonce ecartee : %d caracteres", #b64)
        return
    end

    local octets = util.Base64Decode(b64)
    if not octets or #octets < 512 then
        Diag("annonce ecartee : contenu illisible")
        return
    end

    -- ON VERIFIE QUE C'EST BIEN UN OGG. Quatre octets d'en-tete, et on sait
    -- qu'on ne donne pas n'importe quoi a BASS ni au disque du joueur.
    if string.sub(octets, 1, 4) ~= "OggS" then
        Diag("annonce ecartee : ce n'est pas un OGG")
        return
    end

    -- `file.Write` NE REND RIEN. Tester sa valeur de retour reviendrait a
    -- toujours croire l'ecriture ratee — le son ne serait jamais joue, et rien
    -- ne l'expliquerait. On ecrit, puis on demande au disque.
    file.Write(FICHIER, octets)
    if not file.Exists(FICHIER, "DATA") then
        Diag("ecriture impossible dans data/%s", FICHIER)
        return
    end

    -- LE GARDE EXISTE PARCE QUE LE VISUEL EST UN AUTRE FICHIER. S'il venait a
    -- manquer, l'annonce doit rester audible plutot que de disparaitre en
    -- silence : on joue alors le son seul.
    if ArkVDM and ArkVDM.Play then
        -- La rarete ne change rien au rendu (`TIER_UNIFORM`, demande de Slayn) :
        -- on ne la transporte donc pas sur le reseau pour rien.
        ArkVDM.Play(nom, kg, nil, "data/" .. FICHIER)
        Diag("annonce remise au visuel, %d octets", #octets)
        return
    end

    Diag("visuel absent — on joue le son seul")
    sound.PlayFile("data/" .. FICHIER, "noblock", function(ch, err, nom2)
        if not IsValid(ch) then
            -- ON DIT POURQUOI. La premiere version rendait la main en silence :
            -- rien ne venait, et il n'y avait rien a lire pour comprendre.
            MsgC(Color(255, 120, 100),
                ("[Voix du Monde] son impossible a lire (%s%s)\n")
                    :format(tostring(err or "?"),
                            nom2 and (" : " .. tostring(nom2)) or ""))
            return
        end
        -- Le meme reglage que le visuel : la convar vit dans l'hologramme, on
        -- la lit au moment de jouer, pas au chargement de ce fichier.
        local cv = GetConVar("ark_vdm_voix")
        ch:SetVolume(cv and cv:GetFloat() or 0.5)
        ch:Play()
    end)
end, "vdm")

