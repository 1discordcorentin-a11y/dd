-- oink.industries
-- lua source: addons/ark_academy/lua/autorun/sh_academy_board.lua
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

-- ============================================================================
--  ARK_ACADEMY — le tableau : ce qu'on a le droit d'y projeter
--
--  DEUX CANAUX, ET CE N'EST PAS UN CAPRICE.
--
--  `ark_image` a déjà payé le prix de la leçon : un `DHTML`/`GetHTMLMaterial`
--  porte le flag `$ignorez` et se dessine À TRAVERS les murs, devant les
--  joueurs. Le bug est irrécupérable côté matériau. Cet addon a donc abandonné
--  le HTML pour du `Material()` réel, téléchargé.
--
--  On en tire la règle du tableau :
--
--    · DIAPOSITIVE (image) → peinte sur le tableau DU MONDE. Vrai matériau,
--      profondeur respectée, visible par toute la salle. C'est le canal normal
--      d'un cours, et un diaporama Canva exporté en images passe par là.
--
--    · VIDÉO / CANVA VIVANT → projetés dans un PANNEAU, chez les élèves
--      installés. Un DHTML dans du VGUI n'a aucun problème de profondeur, le
--      texte reste lisible et le son fonctionne. C'est d'ailleurs ce qui se
--      passe en vrai : on regarde la projection, pas le mur.
--
--  SÉCURITÉ. Chaque client charge le contenu lui-même : l'hôte voit son IP.
--  D'où une liste blanche d'hôtes en correspondance EXACTE (pas de joker de
--  sous-domaine, qui laisserait passer `canva.com.evil.com`), et un jeu de
--  caractères strict qui interdit de casser l'attribut `src` du HTML.
-- ============================================================================

-- Ce fichier est PARTAGÉ : le client s'en sert pour reconnaître une vidéo du hub et lui
-- servir notre propre lecteur. Sans cette ligne, rien ne garantit qu'il arrive chez lui,
-- et la projection retomberait silencieusement sur la visionneuse nue du navigateur.
if SERVER then AddCSLuaFile() end

ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.Board = ARK_ACADEMY.Board or {}

local B = ARK_ACADEMY.Board

B.MAX_URL_LEN  = 512
B.MAX_SLIDES   = 40     -- diapositives par diaporama
B.MAX_TAILLE   = 260    -- côté maximal du tableau, en unités monde
B.MIN_TAILLE   = 16
-- TAILLE CINÉMA (Slayn, 21/11/2026 : « les agrandir assez grands pour faire cinéma »). Au-delà de MAX_TAILLE, c'est
-- réservé aux superadmins : les entités bornent à MAX_TAILLE_CINEMA, chaque réglage à B.MaxPour(celui qui règle).
B.MAX_TAILLE_CINEMA = 2000
function B.MaxPour(ply)
    if not IsValid(ply) or ply:IsSuperAdmin() then return B.MAX_TAILLE_CINEMA end
    return B.MAX_TAILLE
end

-- LE TABLEAU EST UN ÉCRAN, PAS UN RECTANGLE LIBRE.
--
-- Tout ce qu'on y projette — vidéo, diaporama Canva, capture — arrive en 16:9.
-- Un tableau réglé à la main dans un autre rapport déforme l'image ou laisse
-- des bandes noires : agrandir devenait un piège, il fallait retomber sur le
-- bon rapport de tête à chaque fois.
--
-- On ne règle donc plus qu'une LARGEUR, et la hauteur en découle. Le format
-- reste modifiable pour un cas particulier (un tableau vertical d'affichage),
-- mais il faut le demander explicitement.
B.RATIO = 16 / 9

--- La hauteur qui va avec une largeur, dans le format demandé.
function B.HauteurPour(largeur, ratio, maxi)
    ratio = tonumber(ratio) or B.RATIO
    if ratio <= 0 then ratio = B.RATIO end

    return math.Clamp(math.Round(largeur / ratio), B.MIN_TAILLE, maxi or B.MAX_TAILLE)
end

--- Largeur et hauteur cohérentes pour un tableau, bornées des deux côtés.
---
--- La largeur est réduite si la hauteur qu'elle impose dépasse le plafond :
--- sans ça, un tableau très large se serait vu écrêter en hauteur seulement, et
--- aurait silencieusement quitté le 16:9.
function B.Dimensions(largeur, ratio, maxi)
    ratio = tonumber(ratio) or B.RATIO
    if ratio <= 0 then ratio = B.RATIO end
    maxi = maxi or B.MAX_TAILLE

    local l = math.Clamp(math.Round(tonumber(largeur) or 120), B.MIN_TAILLE, maxi)
    local h = math.Round(l / ratio)

    if h > maxi then
        h = maxi
        l = math.Clamp(math.Round(h * ratio), B.MIN_TAILLE, maxi)
    elseif h < B.MIN_TAILLE then
        h = B.MIN_TAILLE
        l = math.Clamp(math.Round(h * ratio), B.MIN_TAILLE, maxi)
    end

    return l, h
end
B.PORTEE_RENDU = 1200   -- au-delà : ni rendu ni téléchargement

-- QUI VOIT CE QUI EST PROJETE.
--
-- C'EST LE MEME RAYON QUE LE RENDU, ET CE N'EST PAS UN HASARD : si un eleve voit le
-- tableau, il doit voir ce qu'il y a dessus. Toute autre valeur cree une bande ou l'on
-- distingue le panneau et rien dedans — c'est exactement le defaut qu'on corrige ici.
--
-- Il y avait trois nombres pour une seule question : 900 cote serveur (a qui on envoie),
-- 700 cote client (a partir d'ou on monte le lecteur), 1200 pour le rendu. Entre 700 et
-- 1200, l'eleve recevait bien l'image et son propre client la jetait, sans un mot. Le
-- defaut passait pour aleatoire parce qu'il dependait d'ou chacun se tenait dans la piece.
--
-- Un seul endroit, donc. Le serveur ET le client le lisent ici ; ils ne peuvent plus
-- diverger au fil des retouches.
B.PORTEE_PROJECTION = B.PORTEE_RENDU

-- LE SON A SA ZONE (Slayn, 21/11/2026 : « quand je lance, tout le monde entend dans toute la map »). Un rayon
-- autour du tableau, réglé tableau par tableau dans le panneau de réglage (NW2 `ArkSonPortee`, 0 = défaut) :
-- plein volume jusqu'à 70 % du rayon, fondu jusqu'au silence au bord, plus rien au-delà.
B.SON_DEFAUT = 900      -- le rayon d'une salle de classe
B.SON_MIN    = 100
B.SON_MAX    = 8000

--- Le rayon du son d'un tableau, en unités.
function B.PorteeSon(ent)
    local r = IsValid(ent) and ent:GetNW2Int("ArkSonPortee", 0) or 0
    if r <= 0 then r = B.SON_DEFAUT end
    return r
end

--- Part du volume entendue à `dist` unités du tableau, de 0 à 1.
function B.FacteurSon(ent, dist)
    local r = B.PorteeSon(ent)
    if dist >= r then return 0 end
    local plein = r * 0.7
    if dist <= plein then return 1 end
    return 1 - (dist - plein) / (r - plein)
end

--- Jusqu'où un tableau se voit et reçoit sa projection : un écran de cinéma se voit de plus loin qu'un tableau
--- de classe, et sa zone de son ne doit jamais dépasser ce qu'on voit.
function B.PorteeVue(ent)
    local w = (IsValid(ent) and ent.GetLargeur) and ent:GetLargeur() or 0
    return math.max(B.PORTEE_RENDU, w * 2.5, B.PorteeSon(ent))
end

--- Hôtes autorisés pour une PROJECTION (panneau, DHTML). Uniquement des lecteurs
--- embarqués de plateformes établies : elles ne revendent pas les IP de façon
--- hostile, et leur mode « embed » ne suit pas l'utilisateur hors de la page.
B.HOTES_EMBED = {
    ["www.youtube.com"]     = true,   -- /embed/<id>
    ["youtube.com"]         = true,
    ["www.youtube-nocookie.com"] = true,
    ["player.vimeo.com"]    = true,
    ["www.canva.com"]       = true,   -- /design/<id>/view?embed
    ["canva.com"]           = true,
    ["docs.google.com"]     = true,   -- présentations publiées
    -- NOS PROPRES COURS. Une vidéo déposée sur le hub est servie par nous en
    -- `video/mp4` avec reprise : c'est le seul cas où l'on maîtrise le fichier de
    -- bout en bout, et le seul qui s'affiche à coup sûr dans le navigateur du jeu.
    ["hub.arkaia-community.com"] = true,
}

--- Une URL de cours du hub ? (`/cours/media/<id>`) Ces liens ne sont pas des pages
--- à ouvrir mais un FICHIER vidéo : on les enveloppe dans un lecteur maison, sinon
--- le navigateur affiche sa visionneuse nue, sans lecture automatique ni mise à l'échelle.
function B.EstCoursHub(url)
    if not isstring(url) or #url > B.MAX_URL_LEN then return false end

    -- LE DOLLAR N'EST PAS DECORATIF. Sans lui, `string.match` se contente d'un
    -- PREFIXE : « .../cours/media/1" onerror="..." » passait la liste blanche,
    -- et cette chaine est ensuite recopiee telle quelle dans l'attribut `src`
    -- de la page servie a TOUTE la salle. Le guillemet fermait l'attribut : du
    -- script arbitraire s'executait dans le navigateur de chaque eleve.
    --
    -- Le suffixe `#image` / `#video` est le seul ajout tolere : c'est la marque
    -- de type que pose le hub, et `PageMedia` la relit.
    return string.match(url,
        "^https://hub%.arkaia%-community%.com/cours/media/%d+$") ~= nil
        or string.match(url,
        "^https://hub%.arkaia%-community%.com/cours/media/%d+#i?m?a?g?e?v?i?d?e?o?$") ~= nil
end

--- Ce qu'on peut coller dans un attribut HTML sans qu'il se referme.
---
--- DEUXIEME LIGNE DE DEFENSE, ET ELLE EST VOULUE. La liste blanche ci-dessus
--- devrait suffire ; mais toute URL finit concatenee dans du HTML servi a la
--- salle entiere, et une seule regle mal ancree suffit alors a transformer un
--- tableau de cours en execution de script chez tout le monde. On paie donc
--- deux fois.
function B.HTMLSafe(url)
    return (tostring(url or ""):gsub("[\"'<>&\\]", ""))
end

-- ── Le volume, réglé PAR CHAQUE JOUEUR ──────────────────────────────────────
--
--  Le son d'une vidéo partait plein pot pour tout le monde : dans une salle
--  silencieuse, c'est une gifle. Le niveau est donc un réglage CLIENT, archivé,
--  et il s'applique en direct — pas besoin de relancer le cours pour l'entendre
--  moins fort.
if CLIENT then
    CreateClientConVar("ark_academie_volume", "35", true, false,
        "Volume des videos de cours, de 0 a 100.", 0, 100)
end

--- Le volume voulu, de 0 à 1. Toujours lu au moment de bâtir la page.
function B.Volume()
    local cv = GetConVar("ark_academie_volume")
    return math.Clamp((cv and cv:GetFloat() or 35) / 100, 0, 1)
end

-- ── Le dessin libre : la quantification, partagée ───────────────────────────
--
--  Les traits voyagent en BINAIRE, pas en JSON compressé : une coordonnée tient
--  sur 12 bits. Les deux côtés doivent lire la même échelle, sinon le dessin se
--  décale — d'où ces constantes ici, et pas dupliquées de part et d'autre.
B.COORD_MIN     = -0.2      -- un trait peut mordre un peu hors cadre
B.COORD_ETENDUE = 1.4
B.COORD_BITS    = 12
B.COORD_MAX     = 4095

--- 0..1 (et un peu au-delà) → entier de 12 bits.
function B.CoordEntier(v)
    return math.Clamp(
        math.floor((v - B.COORD_MIN) / B.COORD_ETENDUE * B.COORD_MAX + 0.5),
        0, B.COORD_MAX)
end

--- L'inverse.
function B.CoordReelle(i)
    return B.COORD_MIN + (i / B.COORD_MAX) * B.COORD_ETENDUE
end

--- Page HTML minimale autour d'un fichier vidéo : plein cadre, fond noir, lecture
--- automatique. `playsinline` et `muted=false` : c'est un cours, le son fait partie
--- du contenu ; l'autoplay passe car la page vient de nous, pas d'un tiers.
function B.PageVideo(url, boucle, debut)
    -- CHROMIUM REFUSE DE DEMARRER UNE VIDEO AVEC DU SON sans geste de l'utilisateur.
    -- Un <video autoplay> non muet ne demarre donc JAMAIS dans le navigateur du jeu :
    -- tableau noir et silence, sans le moindre message d'erreur. On demarre MUET — la
    -- seule facon d'obtenir la lecture — puis on remet le son des qu'elle est engagee.
    -- C'est le meme contournement que le lecteur YouTube de `ark_ost`.
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;padding:0;background:#000;overflow:hidden;height:100%}
video{width:100%;height:100%;object-fit:contain;background:#000}</style></head>
<body><video id="v" src="]==] .. B.HTMLSafe(url) .. [==[" autoplay muted playsinline ]==] .. (boucle and "loop " or "") .. [==[></video>
<script>
(function(){
  var v = document.getElementById('v');
  function demarrer(){
    var p = v.play();
    if (p && p.catch) p.catch(function(){ setTimeout(demarrer, 400); });
  }
  // Le son ne revient qu'une fois la lecture REELLEMENT commencee : demuter avant
  // ferait rejeter le play() par la politique d'autoplay.
    // ON REPREND OU EN EST LA CLASSE. Sans ca, un arrivant relance la video au debut
  // pour lui seul : il ne voit pas la meme chose que les autres, et l'instructeur
  // commente une image que le retardataire n'a pas encore.
  var debut = ]==] .. string.format('%.1f', math.max(0, tonumber(debut) or 0)) .. [==[;
  if (debut > 1) {
    v.addEventListener('loadedmetadata', function(){
      try { if (isFinite(v.duration) && debut < v.duration) v.currentTime = debut; } catch(e) {}
    }, { once: true });
  }
v.addEventListener('playing', function(){ v.muted = false; v.volume = ]==] .. string.format('%.2f', B.Volume()) .. [==[; }, { once: true });
  // Coupure reseau ou fichier pas encore pret : on retente au lieu de rester noir.
  v.addEventListener('error', function(){ setTimeout(function(){ try { v.load(); } catch(e){} demarrer(); }, 1500); });
  demarrer();
})();
</script></body></html>]==]
end

--- Page HTML autour d'une IMAGE de cours : plein cadre, fond noir, mise a l'echelle
--- sans deformation. Un schema de moudras ou une carte annotee se lit mieux qu'un
--- film, et les professeurs en deposent autant que des videos.
function B.PageImage(url)
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;padding:0;background:#000;overflow:hidden;height:100%}
img{width:100%;height:100%;object-fit:contain;background:#000}</style></head>
<body><img id="i" src="]==] .. B.HTMLSafe(url) .. [==[" alt="">
<script>
(function(){
  var i = document.getElementById('i');
  // Fichier pas encore ecrit, ou coupure reseau : on retente plutot que de laisser
  // un tableau noir que personne ne sait interpreter.
  var essais = 0;
  i.addEventListener('error', function(){
    if (essais++ > 6) return;
    setTimeout(function(){ i.src = i.src.split('#')[0] + '#r' + essais; }, 1500);
  });
})();
</script></body></html>]==]
end

--- Monte le bon lecteur pour un fichier du hub, VIDEO ou IMAGE.
---
--- LE TYPE VIENT DE L'URL, en fragment (`#image` / `#video`), pose par le hub au moment de
--- publier. On ne le DEVINE plus : la version precedente interrogeait le hub depuis la page,
--- mais une page montee par `SetHTML` a une origine OPAQUE — la requete est cross-origin,
--- donc bloquee. Elle retombait alors sur le lecteur video pour tout, et une image dans un
--- lecteur video donne un tableau NOIR, sans le moindre message.
---
--- Sans fragment (URL publiee par une version anterieure), on laisse les deux balises
--- courir et on garde celle qui charge : l'autre echoue tout de suite, sans telecharger.
function B.PageMedia(url, boucle, debut)
    local marque = string.match(tostring(url or ""), "#([%a]+)$")
    if marque == "image" then return B.PageImage(url) end
    if marque == "video" then return B.PageVideo(url, boucle, debut) end

    -- Ancienne URL, sans type : on monte les deux, on garde celui qui repond.
    local d = string.format('%.1f', math.max(0, tonumber(debut) or 0))
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;padding:0;background:#000;overflow:hidden;height:100%}
img,video{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;background:#000;display:none}</style></head>
<body>
<img id="i" src="]==] .. B.HTMLSafe(url) .. [==[" alt="">
<video id="v" src="]==] .. B.HTMLSafe(url) .. [==[" muted playsinline ]==] .. (boucle and "loop " or "") .. [==[></video>
<script>
(function(){
  var i = document.getElementById('i'), v = document.getElementById('v'), fini = false;
  function garder(gagnant, perdant){
    if (fini) return; fini = true;
    gagnant.style.display = 'block';
    try { perdant.removeAttribute('src'); perdant.remove(); } catch(e) {}
  }
  i.addEventListener('load', function(){ garder(i, v); });
  v.addEventListener('loadedmetadata', function(){
    garder(v, i);
    var debut = ]==] .. d .. [==[;
    try { if (debut > 1 && isFinite(v.duration) && debut < v.duration) v.currentTime = debut; } catch(e) {}
    var p = v.play();
    if (p && p.catch) p.catch(function(){ setTimeout(function(){ v.play(); }, 400); });
  });
  v.addEventListener('playing', function(){ v.muted = false; v.volume = ]==] .. string.format('%.2f', B.Volume()) .. [==[; }, { once: true });
})();
</script></body></html>]==]
end

-- Jeu de caractères strict : tout le reste est rejeté. Interdit notamment
-- guillemets, chevrons, accent grave, espaces et caractères de contrôle — donc
-- impossible de sortir de l'attribut `src` et d'injecter du HTML ou du script.
local URL_SAFE = "^[%w%-%._~:/%?#%[%]@!%$&'%(%)%*%+,;=%%]+$"

local function Hote(url)
    local h = string.match(url, "^https://([^/%?#]+)")
    return h and string.lower(h) or nil
end

--- Une URL de DIAPOSITIVE (image) est-elle acceptable ?
--- On délègue à `ark_image` : sa liste blanche d'hébergeurs d'images et ses
--- règles sont déjà éprouvées, et deux listes à maintenir finiraient par
--- diverger.
function B.ValiderImage(url)
    if not isstring(url) or url == "" or #url > B.MAX_URL_LEN then return false end
    if ARK_IMAGE and ARK_IMAGE.ValidateURL then return ARK_IMAGE.ValidateURL(url) end
    return false
end

--- Ramène une URL à sa forme projetable, au lieu de la refuser.
---
--- PERSONNE NE COPIE UN LIEN `/embed/`. On copie la barre d'adresse, ou le
--- bouton « Partager » — donc `watch?v=`, `youtu.be/`, `shorts/`, `live/`. Le
--- refus sec était techniquement juste et pratiquement inutilisable : un
--- instructeur devant sa classe collait le lien de la barre d'adresse et se
--- prenait trois notifications rouges.
---
--- On convertit donc ce qu'on sait convertir, et on ne refuse que ce qui n'est
--- vraiment pas projetable. La forme embarquée reste la seule ENVOYÉE : une page
--- de visionnage normale traîne commentaires, suggestions et publicité dans un
--- panneau de jeu.
---
--- Rend l'URL corrigée, ou `nil` si rien n'est récupérable.
function B.NormaliserEmbed(url)
    if not isstring(url) then return nil end

    url = string.Trim(url)
    if url == "" or #url > B.MAX_URL_LEN then return nil end

    -- Tolère un lien collé sans protocole : c'est ce que rend un copier-coller
    -- depuis certains navigateurs.
    if not string.match(url, "^https://") then
        if string.match(url, "^http://") then
            url = "https://" .. string.sub(url, 8)
        elseif string.match(url, "^%w[%w%-%.]*%.%a%a+/") then
            url = "https://" .. url
        end
    end

    if not string.match(url, URL_SAFE) then return nil end

    local h = Hote(url)
    if not h then return nil end

    -- Nos cours : rien à réécrire, l'URL EST le fichier.
    if B.EstCoursHub(url) then return url end

    -- youtu.be/<id> : l'hôte court n'est pas dans la liste blanche, et c'est
    -- normal — on le réécrit vers le lecteur embarqué avant de valider.
    local court = string.match(url, "^https://youtu%.be/([%w%-_]+)")
    if court then
        return "https://www.youtube.com/embed/" .. court
    end

    if not B.HOTES_EMBED[h] then return nil end

    if string.find(h, "youtube", 1, true) then
        -- déjà embarquée : on n'y touche pas
        local id = string.match(url, "^https://[^/]+/embed/([%w%-_]+)")
        -- barre d'adresse, bouton Partager, Short, direct
            or string.match(url, "[%?&]v=([%w%-_]+)")
            or string.match(url, "^https://[^/]+/shorts/([%w%-_]+)")
            or string.match(url, "^https://[^/]+/live/([%w%-_]+)")

        if not id then return nil end

        -- JEU DE PARAMÈTRES RECOPIÉ SUR `ark_ost`, QUI LIT DÉJÀ YOUTUBE EN JEU.
        --
        -- L'erreur 153 (« video player configuration error ») vient du lecteur
        -- embarqué, pas du réseau. Plutôt que de deviner, on reprend mot pour
        -- mot la forme qui tourne en production sur ce serveur
        -- (`ark_ost/cl_ost.lua`) : contrôles coupés, clavier coupé, pas de
        -- plein écran, lecture en ligne. Le son suit la lecture — on ne coupe
        -- rien, c'est un cours.
        return "https://" .. h .. "/embed/" .. id
            .. "?autoplay=1&controls=0&disablekb=1&fs=0&modestbranding=1&playsinline=1"
    end

    return url
end

--- Est-ce un lecteur YouTube embarqué ?
function B.EstYouTube(url)
    return isstring(url) and string.find(url, "/embed/", 1, true) ~= nil
        and string.find(string.lower(url), "youtube", 1, true) ~= nil
end

--- L'ERREUR 153 DU LECTEUR YOUTUBE, ET SA PARADE.
---
--- Le lecteur embarqué exige un en-tête `Referer`. Une navigation principale dans le
--- navigateur du jeu n'en envoie aucun : le lecteur refuse alors de démarrer et affiche
--- « video player configuration error ». Le seul montage qui produit un Referer valable
--- est : page servie par une origine youtube, puis lecteur dans une IFRAME.
---
--- On ouvre donc l'embed normalement, puis on réécrit le document pour y remettre le
--- même lecteur dans une iframe. Recopié du Media Board, où il tourne déjà.
function B.JSIframe(url)
    return string.format([==[
(function(){
    var u = "%s";
    document.open();
    document.write('<html><head>'
        + '<meta name="referrer" content="strict-origin-when-cross-origin">'
        + '<style>html,body{margin:0;padding:0;height:100%%;background:#000;overflow:hidden}'
        + 'iframe{position:absolute;top:0;left:0;width:100%%;height:100%%;border:0}</style></head><body>'
        + '<iframe src="' + u + '" referrerpolicy="strict-origin-when-cross-origin"'
        + ' allow="autoplay; encrypted-media" allowfullscreen></iframe></body></html>');
    document.close();
})();
]==], string.JavascriptSafe(url))
end
--- Une URL de PROJECTION (vidéo, diaporama vivant) est-elle acceptable ?
--- Conservée pour les appelants qui ne veulent qu'un oui/non.
function B.ValiderEmbed(url)
    return B.NormaliserEmbed(url) ~= nil
end

--- Le libellé d'un canal, pour l'interface.
function B.NomCanal(canal)
    if canal == "embed" then return "Projection" end
    return "Diaporama"
end

