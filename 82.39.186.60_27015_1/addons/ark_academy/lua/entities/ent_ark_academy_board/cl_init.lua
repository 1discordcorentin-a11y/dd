-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_board/cl_init.lua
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

include("shared.lua")

-- Le tableau peint sa diapositive sur un quad orienté par l'angle de l'entité.
--
-- On réutilise le cache de matériaux d'`ark_image` : c'est lui qui télécharge,
-- garde sur disque et fabrique un `Material()` RÉEL — donc une image qui
-- respecte le tampon de profondeur, s'occulte derrière un mur et passe derrière
-- les joueurs. Un DHTML ferait l'inverse (voir sh_academy_board.lua).

local COL_BLANC = Color(255, 255, 255, 255)
local COL_CADRE = Color(62, 205, 210, 200)
local COL_SON   = Color(90, 160, 255, 90)
local COL_VIDE  = Color(18, 22, 28, 210)

local voir = false

net.Receive("ARK_Academy_BoardDebug", function()
    voir = net.ReadBool()
end)

surface.CreateFont("ARK_Academy_Board", {
    font = "Chinese Rocks Rg", size = 42, weight = 500, antialias = true,
})

-- ============================================================================
--  L'ESPACE NORMALISE
--
--  On dessine dans un repere 3D2D RETRECI. Le tableau fait 160 unites de large
--  dans le monde : a l'echelle 1, une police de 30 px couvrirait un cinquieme
--  de la surface. On travaille donc dans un espace de 1024 de large (echelle =
--  largeur / 1024), ou les polices se rasterisent normalement et restent
--  nettes de pres.
--
--  Les polices sont a TAILLE FIXE et non mises a l'echelle de l'ecran : elles
--  vivent dans l'espace du tableau, pas dans celui du joueur.
-- ============================================================================

local NORM_LARGE = 1024

--- L'ETIQUETTE DU TABLEAU VIDE, taillee pour l'espace normalise.
---
--- Elle etait dessinee a l'echelle 1, ou UNE UNITE MONDE VAUT UN PIXEL DE
--- POLICE : « TABLEAU » etait donc rastérisé en 42 px puis etale sur la moitie
--- d'un tableau de 160 unites, soit plusieurs centaines de pixels a l'ecran. Un
--- agrandissement de raster, c'est-a-dire du flou et des escaliers.
---
--- Dessinee dans l'espace de 1024, elle se rasterise en 170 px et se reduit —
--- l'inverse, et le seul sens qui soit net. Elle garde en prime la meme
--- proportion quelle que soit la taille du tableau.
surface.CreateFont("ARK_Academy_BoardGros", {
    font = "Chinese Rocks Rg", size = 170, weight = 500,
    antialias = true, extended = true,
})

function ENT:Initialize()
end

-- ============================================================================
--  LA PROJECTION, PEINTE SUR LE TABLEAU DU MONDE
--
--  C'est la méthode de `gm-mediaplayer` : un `DHTML` gardé hors écran, dont on
--  récupère le matériau avec `GetHTMLMaterial()`, et qu'on peint sur le quad du
--  tableau. Le panneau n'est jamais affiché — il ne sert qu'à faire tourner le
--  lecteur et à porter le son.
--
--  LE PIÈGE `$ignorez`. Un matériau HTML se dessine à travers les murs : c'est
--  la raison pour laquelle `ark_image` l'avait abandonné. On ne le subit pas
--  ici — `render.OverrideDepthEnable(true, true)` force le test ET l'écriture
--  de profondeur pendant le dessin, quels que soient les drapeaux du matériau.
--
--  UN SEUL lecteur à la fois, et seulement de près : un `DHTML` coûte un
--  processus de rendu web complet.
-- ============================================================================

--- A partir d'ou le lecteur est monte. LE MEME QUE CELUI DU RENDU DU TABLEAU : voir le
--- panneau et ne rien voir dessus n'a pas de sens, et c'etait le defaut — 700 ici contre
--- 900 cote serveur et 1200 pour le rendu, donc une bande de 500 unites ou l'image
--- arrivait bien et ou le client la jetait sans rien dire.
local function PorteeWeb()
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    return (B and B.PORTEE_PROJECTION) or 1200
end

-- LA DEFINITION DE LA PAGE, ET C'EST UN ARBITRAGE.
--
-- 1024x576 suffisait tant que la page ne se voyait QUE sur le tableau du monde :
-- on la regarde en reduction, elle est donc nette. Mais la planche d'annotation
-- l'etale presque plein ecran — 1,6x d'agrandissement sur un ecran 1080p, et
-- l'instructeur dessine sur une bouillie pendant que la classe voit net.
--
-- 1280x720 coute 1,56 fois plus de pixels a pousser par image (UpdateHTMLTexture
-- monte avec la surface), ce qui reste tenable : il n'y a qu'un lecteur a la
-- fois, et seulement a portee de vue du tableau. Au-dela, on paierait pour tout le
-- monde une nettete que seul celui qui annote regarde de pres — c'est la planche
-- qui plafonne son agrandissement, pas le serveur qui monte sa definition.
local LARGEUR_WEB, HAUTEUR_WEB = 1280, 720

--- L'URL que ce tableau doit projeter, telle que le serveur l'a annoncée.
ARK_ACADEMY = ARK_ACADEMY or {}
ARK_ACADEMY.BoardCL = ARK_ACADEMY.BoardCL or {}
ARK_ACADEMY.BoardCL.Proj = ARK_ACADEMY.BoardCL.Proj or {}

function ENT:CouperWeb()
    if IsValid(self.Web) then self.Web:Remove() end
    self.Web = nil
    self.WebURL = nil
    self._projMat = nil
end

-- ── Ce qui est RÉELLEMENT projeté ───────────────────────────────────────────
--
--  UN TABLEAU PROJETTE PAR DEUX CHEMINS : un lecteur `DHTML` pour le contenu
--  vivant (images web, vidéos), et un matériau `ARK_IMAGE` pour une simple
--  diapositive. Le premier passe avant le second.
--
--  QUI VEUT REDESSINER CE QUE LE TABLEAU MONTRE DOIT DONC LE DEMANDER, jamais
--  le redériver. La planche de dessin refaisait `ARK_IMAGE.GetMaterial(url)` de
--  son côté : devant un tableau qui projetait par `DHTML`, elle ne trouvait rien
--  et affichait un rectangle noir — l'instructeur dessinait à l'aveugle sur un
--  fond vide, puis découvrait son trait posé de travers sur l'image.
--
--  On mémorise donc ce que la dernière peinture a réellement utilisé.

--- Le matériau peint sur la surface à la dernière image, et la portion utile de
--- sa texture. Rend nil si le tableau est nu, ou s'il n'a pas été dessiné
--- récemment (le matériau d'un `DHTML` démonté ne vaut plus rien).
function ENT:MateriauProjete()
    if not self._projMat then return nil end
    if RealTime() - (self._projAt or 0) > 1 then return nil end
    return self._projMat, self._projU or 1, self._projV or 1
end

function ENT:NoterProjection(mat, u, v)
    self._projMat, self._projU, self._projV = mat, u, v
    self._projAt = RealTime()
end

function ENT:MajWeb(url)
    if url == self.WebURL and IsValid(self.Web) then return end

    self:CouperWeb()
    if not url or url == "" then return end

    local html = vgui.Create("DHTML")
    if not IsValid(html) then return end

    html:SetSize(LARGEUR_WEB, HAUTEUR_WEB)
    html:SetPos(0, 0)
    -- `SetPaintedManually` : le panneau existe et vit (donc le lecteur tourne et
    -- le son sort), mais il ne s'affiche PAS à l'écran. On le déplacer hors
    -- champ ne suffirait pas — un panneau hors écran cesse d'être rafraîchi, et
    -- son matériau se figerait sur la première image.
    html:SetPaintedManually(true)
    html:SetMouseInputEnabled(false)
    html:SetKeyboardInputEnabled(false)
    html:SetAllowLua(false)

    -- La page peut PARLER : sans ça, quand le tableau reste noir, on ignore si le
    -- panneau existe, si le fichier arrive, ou si le lecteur refuse de démarrer.
    html:AddFunction("ark", "dire", function(msg)
        MsgN("[TABLEAU] ", tostring(msg))
    end)

    -- Un cours du hub est un FICHIER vidéo, pas une page : `OpenURL` afficherait la
    -- visionneuse nue du navigateur (pas de lecture automatique, pas de mise à l'échelle).
    -- On sert donc notre propre page autour du fichier.
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    if self.TestHTML then
        html:SetHTML(self.TestHTML)
    elseif B and B.EstCoursHub and B.EstCoursHub(url) then
        local depart = ARK_ACADEMY.BoardCL.Depart and ARK_ACADEMY.BoardCL.Depart[self:EntIndex()]
        html:SetHTML((B.PageMedia or B.PageVideo)(url, false, depart and (CurTime() - depart) or 0))
    else
        html:OpenURL(url)
        -- Lecteur YouTube : sans Referer il rend « erreur 153 » et ne demarre jamais.
        -- On rejoue donc le meme lecteur dans une iframe, depuis la page deja servie par
        -- youtube — c'est ce montage, et lui seul, qui produit un Referer valable.
        if B and B.EstYouTube and B.EstYouTube(url) then
            local js = B.JSIframe(url)
            local rejouer = function()
                if IsValid(html) and self.WebURL == url then html:RunJavascript(js) end
            end
            html.OnDocumentReady = rejouer
            -- OnDocumentReady n'est pas garanti : on arme aussi depuis des minuteurs.
            timer.Simple(1.5, rejouer)
            timer.Simple(4.0, rejouer)
        end
    end

    self.Web = html
    self.WebURL = url
    self.WebAmorce = nil
end

function ENT:OnRemove()
    self:CouperWeb()
end

--- Peint la projection sur le tableau. Rend `true` si elle a occupé la surface.
function ENT:DessinerWeb(origine, ang, w, h)
    local lp = LocalPlayer()
    local url = ARK_ACADEMY.BoardCL.Proj[self:EntIndex()]

    -- Trop loin, ou plus rien à projeter : on démonte le lecteur. Un DHTML
    -- oublié continue de décoder de la vidéo pour personne.
    -- ON NE DEMONTE PAS LE LECTEUR SOUS LA PLANCHE DE CELUI QUI ANNOTE. Le
    -- clavier reste au jeu pendant qu'on dessine : l'instructeur peut donc
    -- reculer sans s'en rendre compte, sortir de portee, et voir son fond
    -- devenir noir en pleine annotation pendant que la classe voit toujours
    -- l'image. Tant que sa planche vise ce tableau, le lecteur tient.
    local annote = ARK_ACADEMY.TraitsCL and ARK_ACADEMY.TraitsCL.Cible == self

    -- Un écran de cinéma se voit de plus loin (B.PorteeVue). Une vidéo YouTube, dont on ne règle pas le volume
    -- depuis la page, ne joue que dans la zone de son du tableau.
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    local portee = (B and B.PorteeVue) and B.PorteeVue(self) or PorteeWeb()
    if B and B.EstYouTube and url and B.EstYouTube(url) and B.PorteeSon then
        portee = math.min(portee, B.PorteeSon(self))
    end
    if not url or url == "" or not IsValid(lp)
        or (not annote
            and lp:GetPos():DistToSqr(self:GetPos()) > portee * portee) then
        self:CouperWeb()
        return false
    end

    self:MajWeb(url)
    if not IsValid(self.Web) then return false end

    -- Le panneau n'étant pas peint par le VGUI, c'est à nous de demander la
    -- mise à jour de sa texture : sans ça l'image reste sur la première frame.
    self.Web:UpdateHTMLTexture()

    local mat = self.Web:GetHTMLMaterial()
    if not mat then
        -- LE MATERIAU N'EXISTE QU'APRES UNE PREMIERE PEINTURE. Un panneau en
        -- `SetPaintedManually` n'est jamais peint par le VGUI : selon la machine et
        -- l'ordre de chargement, `UpdateHTMLTexture` seul ne suffit pas a l'amorcer.
        -- On force donc une peinture, une seule fois par panneau — c'est ce qui
        -- manquait aux clients qui entendaient le son sans voir l'image.
        if not self.WebAmorce then
            self.WebAmorce = true
            pcall(function() self.Web:PaintManual() end)
            self.Web:UpdateHTMLTexture()
            mat = self.Web:GetHTMLMaterial()
        end
    end
    if not mat then
        -- Le materiau n'existe pas encore (ou jamais) : on le dit UNE fois, sinon
        -- l'echec est parfaitement muet et le tableau reste transparent sans raison.
        if not self.MatPlainte then
            self.MatPlainte = true
            MsgN("[TABLEAU] le panneau HTML n'a pas encore de materiau — rien a peindre.")
        end
        return false
    end
    self.MatPlainte = nil

    -- Le matériau d'un DHTML est monté dans une texture puissance de deux : sa partie
    -- utile ne couvre pas forcément tout le carré, d'où le rapport appliqué aux
    -- coordonnées de texture.
    --
    -- LES U SONT À L'ENDROIT. Ils ont été inversés un temps pour compenser un
    -- repère lui-même retourné ; ce repère est corrigé (voir `Batir`), et garder
    -- la compensation remettrait la vidéo en miroir — cette fois toute seule.
    local u, v = LARGEUR_WEB / mat:Width(), HAUTEUR_WEB / mat:Height()

    -- Ce que la planche de dessin reprendra telle quelle, portion utile
    -- comprise : elle peint la MEME chose, pas une approximation.
    self:NoterProjection(mat, u, v)

    render.OverrideDepthEnable(true, true)
        cam.Start3D2D(origine, ang, 1)
            surface.SetMaterial(mat)
            surface.SetDrawColor(COL_BLANC)
            surface.DrawTexturedRectUV(0, 0, w, h, 0, 0, u, v)
        cam.End3D2D()

    render.OverrideDepthEnable(false, false)

    return true
end


-- ============================================================================
--  DIAGNOSTIC — « le tableau reste noir », mais QUEL étage lâche ?
--
--  Quatre étages peuvent échouer sans rien dire : le panneau HTML n'existe pas,
--  son matériau reste vide, le dessin 3D2D ne prend pas, ou c'est le média qui
--  ne démarre pas. Ces pages de test montent UNE MARCHE À LA FOIS :
--
--    ark_tableau_test couleur   page rouge, aucun média   -> valide le panneau,
--                                                            le matériau et le dessin
--    ark_tableau_test image     une image du hub          -> valide le réseau depuis CEF
--    ark_tableau_test video     le cours en cours         -> valide le décodage vidéo
--    ark_tableau_test off       rend la main au serveur
--
--  Chaque page renvoie ce qu'elle voit dans la console (préfixe [TABLEAU]).
-- ============================================================================

local PAGE_COULEUR = [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;height:100%;background:#c0392b;color:#fff;
font:700 96px/1.1 sans-serif;display:flex;align-items:center;justify-content:center}</style>
</head><body>TABLEAU OK
<script>if(window.ark) ark.dire("page couleur affichee");</script>
</body></html>]==]

local PAGE_IMAGE = [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;height:100%;background:#111;display:flex;align-items:center;justify-content:center}
img{max-width:80%;max-height:80%}</style></head><body>
<img id="i" src="https://hub.arkaia-community.com/img/mail.svg">
<script>
var i=document.getElementById('i');
i.onload=function(){ if(window.ark) ark.dire("image chargee depuis le hub -> le reseau passe"); };
i.onerror=function(){ if(window.ark) ark.dire("ECHEC image : le navigateur du jeu n atteint pas le hub"); };
</script></body></html>]==]

local function PageVideoTest(url)
    return [==[<!DOCTYPE html><html><head><meta charset="utf-8">
<style>html,body{margin:0;height:100%;background:#000;overflow:hidden}
video{width:100%;height:100%;object-fit:contain}</style></head><body>
<video id="v" src="]==] .. url .. [==[" autoplay muted playsinline></video>
<script>
var v = document.getElementById('v');
function dire(m){ if(window.ark) ark.dire(m); }
dire("page video montee, source = ]==] .. url .. [==[");
v.addEventListener('loadedmetadata', function(){ dire("metadonnees lues : " + v.videoWidth + "x" + v.videoHeight + ", " + Math.round(v.duration) + "s"); });
v.addEventListener('playing', function(){ dire("LECTURE EN COURS -> on remet le son"); v.muted = false; v.volume = 1; });
v.addEventListener('error', function(){
    var c = v.error ? v.error.code : 0;
    dire("ECHEC video, code " + c + " (1 abandon, 2 reseau, 3 decodage, 4 format refuse)");
});
var p = v.play();
if (p && p.catch) p.catch(function(e){ dire("play() refuse : " + e); });
setTimeout(function(){ dire("apres 3s : readyState=" + v.readyState + " paused=" + v.paused + " temps=" + v.currentTime.toFixed(1)); }, 3000);
</script></body></html>]==]
end

--- Le tableau le plus proche du joueur, ou nil.
local function TableauProche()
    local lp = LocalPlayer()
    if not IsValid(lp) then return nil end
    local meilleur, distance = nil, 1200 * 1200
    for _, e in ipairs(ents.FindByClass("ent_ark_academy_board")) do
        local d = lp:GetPos():DistToSqr(e:GetPos())
        if d < distance then meilleur, distance = e, d end
    end
    return meilleur
end

concommand.Add("ark_tableau_test", function(_, _, args)
    local mode = string.lower(args[1] or "")
    local ent = TableauProche()
    if not IsValid(ent) then
        MsgN("[TABLEAU] aucun tableau a moins de 1200 unites — approche-toi.")
        return
    end

    local idx = ent:EntIndex()
    ent:CouperWeb()
    ent.TestHTML = nil

    if mode == "off" or mode == "" then
        ARK_ACADEMY.BoardCL.Proj[idx] = nil
        MsgN("[TABLEAU] test arrete, le serveur reprend la main.")
        return
    end

    if mode == "panneau" then
        -- TEST DECISIF : un vrai panneau VISIBLE a l'ecran, sans passer par le materiau
        -- ni par le dessin 3D2D. S'il s'affiche, le navigateur du jeu fonctionne et c'est
        -- la chaine « panneau hors champ -> materiau -> tableau » qui est en cause.
        -- S'il ne s'affiche pas non plus, c'est le navigateur integre qui est hors service.
        if IsValid(ARK_ACADEMY.BoardCL.TestPanneau) then ARK_ACADEMY.BoardCL.TestPanneau:Remove() end
        local f = vgui.Create("DFrame")
        f:SetSize(640, 400)
        f:Center()
        f:SetTitle("TEST NAVIGATEUR — ferme cette fenetre quand tu as vu")
        f:MakePopup()
        local h = vgui.Create("DHTML", f)
        h:Dock(FILL)
        h:AddFunction("ark", "dire", function(msg) MsgN("[TABLEAU/panneau] ", tostring(msg)) end)
        h:SetHTML(PAGE_COULEUR)
        ARK_ACADEMY.BoardCL.TestPanneau = f
        MsgN("[TABLEAU] panneau visible monte — vois-tu un carre ROUGE avec « TABLEAU OK » ?")
        return
    end

    if mode == "couleur" then
        ent.TestHTML = PAGE_COULEUR
    elseif mode == "image" then
        ent.TestHTML = PAGE_IMAGE
    elseif mode == "video" then
        local url = args[2]
        if not url or url == "" then
            -- Par defaut : ce que le serveur projette deja sur ce tableau.
            url = ARK_ACADEMY.BoardCL.Proj[idx]
        end
        if not url or url == "" or url == "arkaia:test" then
            MsgN("[TABLEAU] aucune URL : lance d abord une projection, ou passe-la en argument.")
            return
        end
        ent.TestHTML = PageVideoTest(url)
    else
        MsgN("[TABLEAU] modes : panneau | couleur | image | video [url] | off")
        return
    end

    -- Sentinelle : `DessinerWeb` refuse de peindre sans URL, on lui en donne une.
    ARK_ACADEMY.BoardCL.Proj[idx] = "arkaia:test"
    MsgN("[TABLEAU] test « ", mode, " » monte sur le tableau #", idx,
        " — distance ", math.floor(LocalPlayer():GetPos():Distance(ent:GetPos())),
        " (portee de rendu ", PorteeWeb(), ")")

    -- Etat des etages, une seconde plus tard : le panneau et son materiau.
    timer.Simple(1, function()
        if not IsValid(ent) then return end
        local ok = IsValid(ent.Web)
        local mat = ok and ent.Web:GetHTMLMaterial() or nil
        MsgN("[TABLEAU] panneau=", tostring(ok),
            " materiau=", tostring(mat and mat:GetName() or "aucun"),
            mat and (" taille=" .. mat:Width() .. "x" .. mat:Height()) or "")
    end)
end)

--- Les quatre coins du tableau, dans son repère. Écrits UNE fois : le rendu et
--- le repérage les lisent tous les deux.
local coins = { Vector(), Vector(), Vector(), Vector() }

function ENT:Coins()
    local w, h = self:Dimensions()
    local a = self:GetAngles()
    local droite, haut = a:Right(), a:Up()
    local p = self:GetPos()

    coins[1]:Set(p) coins[1]:Add(droite * (-w * 0.5)) coins[1]:Add(haut * (h * 0.5))
    coins[2]:Set(p) coins[2]:Add(droite * (w * 0.5))  coins[2]:Add(haut * (h * 0.5))
    coins[3]:Set(p) coins[3]:Add(droite * (w * 0.5))  coins[3]:Add(haut * (-h * 0.5))
    coins[4]:Set(p) coins[4]:Add(droite * (-w * 0.5)) coins[4]:Add(haut * (-h * 0.5))
    return coins
end

--- Le repère 3D2D d'une face du tableau.
---
--- POURQUOI IL FAUT TOURNER L'ANGLE DE 180°, ET POURQUOI ON NE POUVAIT PAS
--- S'EN SORTIR AUTREMENT.
---
--- Dans un repère 3D2D : l'axe X du dessin est `ang:Forward()`, l'axe Y (vers
--- le bas) est `-ang:Right()`, et la normale du plan est `ang:Up()`. En partant
--- des angles de l'entité et en appliquant l'idiome habituel, on obtient
--- X = `a:Right()` — or dans la convention Source, `Right()` pointe vers la
--- GAUCHE de qui fait face à l'objet. Le dessin partait donc du coin haut-DROIT
--- et courait vers la gauche : tout s'affichait EN MIROIR, et un cours devenait
--- illisible.
---
--- Retourner seulement l'axe X est une RÉFLEXION, et une réflexion ne s'écrit
--- pas comme une rotation : aucun réglage d'angle ne peut la produire. La seule
--- construction correcte part donc de l'entité tournée d'un demi-tour autour de
--- son axe vertical. La normale du plan regarde alors le mur — sans importance,
--- un dessin 2D dans un 3D2D n'est jamais éliminé par le culling, et c'est
--- justement ce qui rendait le miroir visible.
---
--- `arriere` = le repère de l'autre côté, pour qui regarde le tableau de dos.
--- Vérifié hors jeu sur cinq orientations (mur, sol, angles composés).
local function Batir(ent, arriere, cache)
    local w, h = ent:Dimensions()
    local p, a = ent:GetPos(), ent:GetAngles()

    if cache.org and cache.w == w and cache.h == h
        and cache.px == p.x and cache.py == p.y and cache.pz == p.z
        and cache.ap == a.p and cache.ay == a.y and cache.ar == a.r then
        return cache.org, cache.ang
    end

    cache.org = cache.org or Vector()
    cache.ang = cache.ang or Angle()

    -- le demi-tour : c'est lui qui remet le texte à l'endroit
    local base = cache.base or Angle()
    cache.base = base
    base:Set(a)
    if not arriere then base:RotateAroundAxis(a:Up(), 180) end

    -- le coin HAUT-GAUCHE, vu du côté qu'on peint
    cache.org:Set(p)
    cache.org:Add(base:Right() * (-w * 0.5))
    cache.org:Add(base:Up() * (h * 0.5))

    cache.ang:Set(base)
    cache.ang:RotateAroundAxis(cache.ang:Up(), -90)
    cache.ang:RotateAroundAxis(cache.ang:Forward(), 90)

    cache.w, cache.h = w, h
    cache.px, cache.py, cache.pz = p.x, p.y, p.z
    cache.ap, cache.ay, cache.ar = a.p, a.y, a.r
    return cache.org, cache.ang
end

--- Le repère de la face AVANT : celle vers laquelle l'entité regarde.
function ENT:Repere()
    self._repA = self._repA or {}

    -- la normale de l'entité, gardée en composantes : `Angle:Forward()` alloue
    -- un vecteur, et savoir de quel côté on se trouve se demande à chaque image.
    local a = self:GetAngles()
    if self._nay ~= a.y or self._nap ~= a.p or self._nar ~= a.r then
        self._nay, self._nap, self._nar = a.y, a.p, a.r
        local f = a:Forward()
        self._fx, self._fy, self._fz = f.x, f.y, f.z
    end

    return Batir(self, false, self._repA)
end

--- Le repère de la face ARRIÈRE, pour qui regarde le tableau de dos.
function ENT:RepereArriere()
    self._repB = self._repB or {}
    return Batir(self, true, self._repB)
end

function ENT:RepereVu()
    local org, ang = self:Repere()      -- rafraichit aussi la normale en cache

    local p, e = self:GetPos(), EyePos()
    local dot = (e.x - p.x) * (self._fx or 0)
              + (e.y - p.y) * (self._fy or 0)
              + (e.z - p.z) * (self._fz or 0)

    if dot >= 0 then return org, ang end
    return self:RepereArriere()
end

function ENT:Draw()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    local portee = (B and B.PorteeVue) and B.PorteeVue(self) or (B and B.PORTEE_RENDU) or 1200
    if lp:GetPos():DistToSqr(self:GetPos()) > portee * portee then return end

    local w, h = self:Dimensions()
    local url = self:GetDiapo()

    -- REPÉRAGE : le cadre du tableau, pour le poser et le dimensionner. Il
    -- alloue, mais il n'existe que le temps qu'un administrateur place le
    -- mobilier — c'est le seul chemin de ce fichier qui n'est pas gratuit.
    if voir or (ARK_ACADEMY and ARK_ACADEMY.Visible and ARK_ACADEMY.Visible()) then
        local a = self:GetAngles()
        local c = self:Coins()
        render.SetColorMaterial()
        render.DrawLine(c[1], c[2], COL_CADRE, true)
        render.DrawLine(c[2], c[3], COL_CADRE, true)
        render.DrawLine(c[3], c[4], COL_CADRE, true)
        render.DrawLine(c[4], c[1], COL_CADRE, true)
        render.DrawLine(self:GetPos(), self:GetPos() + a:Forward() * 24, COL_CADRE, true)
    end
    -- LA ZONE DE SON, visible pendant qu'on règle ce tableau (ou en mode montage) : la sphère bleue est la limite
    -- au-delà de laquelle on n'entend plus rien.
    if B and B.PorteeSon and (ARK_ACADEMY.ReglageOuvert == self
        or voir or (ARK_ACADEMY.Visible and ARK_ACADEMY.Visible())) then
        render.SetColorMaterial()
        render.DrawWireframeSphere(self:GetPos(), B.PorteeSon(self), 24, 16, COL_SON, true)
    end

    -- Le repère 3D2D est calé sur le COIN HAUT-GAUCHE : dessiner depuis le
    -- centre obligerait à décaler chaque élément de moitié, et la moindre
    -- retouche de taille décalerait tout.
    local origine, ang = self:RepereVu()

    -- LA PROJECTION PASSE AVANT LA DIAPOSITIVE : c'est le contenu vivant.
    --
    -- ON NE SORT PLUS ICI. Ce `return` sautait tout ce qui suit — donc aussi
    -- le dessin, qui doit justement se poser PAR-DESSUS la projection.
    local occupe = self:DessinerWeb(origine, ang, w, h)

    if not occupe and url == "" then
        -- TABLEAU VIDE : UN FOND ET UN CADRE, TOUJOURS. C'est ce qui dit « il y
        -- a un tableau ici » sur un mur nu, et ce qui donne une surface au
        -- dessin a main levee quand rien n'est projete. Le mot « TABLEAU », lui,
        -- ne se montre qu'en reperage : dans une classe, c'est du bruit.
        local reperage = ARK_ACADEMY and ARK_ACADEMY.Visible and ARK_ACADEMY.Visible()

        -- ESPACE NORMALISE : la police s'y rasterise en grand puis se reduit.
        local ech = w / NORM_LARGE
        local HAUT = NORM_LARGE * (h / w)

        cam.Start3D2D(origine, ang, ech)
            surface.SetDrawColor(COL_VIDE)
            surface.DrawRect(0, 0, NORM_LARGE, HAUT)
            surface.SetDrawColor(COL_CADRE)
            surface.DrawOutlinedRect(0, 0, NORM_LARGE, HAUT, 12)
            if reperage then
                draw.SimpleText("TABLEAU", "ARK_Academy_BoardGros",
                    NORM_LARGE * 0.5, HAUT * 0.5,
                    COL_CADRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        cam.End3D2D()

    elseif not occupe then
        local mat = ARK_IMAGE and ARK_IMAGE.GetMaterial and ARK_IMAGE.GetMaterial(url) or nil

        -- une unité monde = un pixel du repère : la diapositive occupe exactement
        -- la surface déclarée, quelle que soit sa définition d'origine
        if mat then
            self:NoterProjection(mat, 1, 1)
            cam.Start3D2D(origine, ang, 1)
                surface.SetMaterial(mat)
                surface.SetDrawColor(COL_BLANC)
                surface.DrawTexturedRect(0, 0, w, h)
            cam.End3D2D()
        else
            -- pas encore téléchargée : on montre un tableau, pas un trou —
            -- dans l'espace normalise, pour la meme raison que l'ardoise vide
            local ech = w / NORM_LARGE
            local HAUT = NORM_LARGE * (h / w)

            cam.Start3D2D(origine, ang, ech)
                surface.SetDrawColor(COL_VIDE)
                surface.DrawRect(0, 0, NORM_LARGE, HAUT)
                draw.SimpleText("CHARGEMENT...", "ARK_Academy_BoardGros",
                    NORM_LARGE * 0.5, HAUT * 0.5,
                    COL_CADRE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
        occupe = mat ~= nil
    end

    -- LE DESSIN LIBRE, par-dessus la projection. Dans le meme repere que le
    -- reste (RepereVu), a l'echelle de la surface : les traits normalises
    -- tombent pile ou l'instructeur les a poses.
    -- LE DESSIN LIBRE. La version repliquee dit au client s'il a rate quelque
    -- chose (arrive en cours de route, trop loin au moment d'un trait, plus
    -- ancien evince) : il redemande alors tout, une seule fois, de lui-meme.
    local T = ARK_ACADEMY and ARK_ACADEMY.TraitsCL
    if T and T.Verifier then T.Verifier(self) end

    -- `T.Traits` rend nil sur une liste VIDE : sans ca, chaque tableau pose sur
    -- la carte payait deux OverrideDepthEnable et un 3D2D par image pour ne
    -- rien dessiner.
    if T and T.Traits and T.Traits(self) then
        -- LE DESSIN SE POSE DEVANT LA PROJECTION, un cheveu en avant : sans ce
        -- decalage le long de la normale, les deux occupent le meme plan et
        -- clignotent l'un sur l'autre selon l'angle (z-fighting). Le vecteur
        -- est reecrit, jamais recree.
        local devant = self._trDevant
        if not devant then devant = Vector() self._trDevant = devant end
        if self._trOx ~= origine.x or self._trOy ~= origine.y or self._trOz ~= origine.z
            or self._trAy ~= ang.y or self._trAp ~= ang.p or self._trAr ~= ang.r then
            self._trOx, self._trOy, self._trOz = origine.x, origine.y, origine.z
            self._trAy, self._trAp, self._trAr = ang.y, ang.p, ang.r
            local n = ang:Up()
            devant:Set(origine)
            devant.x = devant.x + n.x * 0.15
            devant.y = devant.y + n.y * 0.15
            devant.z = devant.z + n.z * 0.15
        end

        local dist = lp:GetPos():Distance(self:GetPos())

        render.OverrideDepthEnable(true, true)
            cam.Start3D2D(devant, ang, 1)
                T.Dessiner(self, w, h, dist)
            cam.End3D2D()
        render.OverrideDepthEnable(false, false)
    end

end

--- Le tableau ne s'occlut pas tout seul : sans boîte de rendu, le moteur le
--- croit ponctuel et cesse de le dessiner dès que son origine sort de l'écran.
function ENT:GetRenderBounds()
    local w, h = self:Dimensions()
    local r = math.max(w, h)
    return Vector(-r, -r, -r), Vector(r, r, r)
end

-- L'ETIQUETTE FLOTTANTE A ETE RETIREE.
--
-- « E · UTILISER / TABLEAU / LIBRE » flottait au-dessus de chaque tableau, y compris
-- au-dessus d'un cours projete : elle disait ce qu'on voit deja, et elle le disait
-- par-dessus le contenu. Le tableau reste utilisable a la touche E — c'est le geste
-- habituel sur tout le serveur, il n'a pas besoin d'etre annonce en permanence.

-- ── L'etiquette ─────────────────────────────────────────────────────────────
--
--  Un eleve n'a aucun moyen de savoir que E l'amenera a la planche : le tableau
--  ne change pas d'aspect quand l'instructeur l'ouvre a la classe. L'etiquette
--  le dit, et ne le dit QUE quand c'est vrai.
local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_academy_board", 120, 420, function(ent, tOut)
        local titre = ent:GetTitre()
        tOut.titre = titre ~= "" and titre or "Tableau"

        if ent:GetDessinLibre() and IsValid(ent:GetInstructeur()) then
            tOut.sous  = "La planche est ouverte a la classe"
            tOut.touche = "E"
            tOut.verbe  = "Dessiner"
        else
            tOut.sous  = IsValid(ent:GetInstructeur()) and "Cours en cours" or "Libre"
            tOut.touche = "E"
            tOut.verbe  = "Pupitre"
        end
        return true
    end)
end

hook.Add("InitPostEntity", "ArkAcademyBoard_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

-- ── LA ZONE DE SON ─────────────────────────────────────────────────────────
--
--  LE LECTEUR N'ÉTAIT COUPÉ QUE PAR LE DESSIN DU TABLEAU (Slayn, 21/11/2026 : « tout le monde entend dans toute
--  la map »). Un tableau qu'on ne dessine plus — TP, mur, hors de portée de rendu, entité sortie du PVS — ne passait
--  plus par `DessinerWeb`, et sa vidéo continuait de jouer pour qui l'avait croisée. Ce minuteur ne dépend pas du
--  rendu : il coupe ce qui est trop loin et règle le volume selon la distance (B.FacteurSon).
--  Le volume est renvoyé à chaque changement, et au moins une fois par seconde : la page remet le volume du
--  joueur quand la lecture démarre, et `ark_academie_volume` le pousse aussi.
timer.Create("ArkAcademy_ZoneSon", 0.25, 0, function()
    local lp = LocalPlayer()
    local B = ARK_ACADEMY and ARK_ACADEMY.Board
    if not IsValid(lp) or not (B and B.PorteeSon and B.FacteurSon and B.PorteeVue) then return end
    -- Même mesure que `Draw`/`DessinerWeb` (depuis les pieds) : sinon, au bord, l'un recréerait le lecteur que
    -- l'autre vient de couper.
    local pieds = lp:GetPos()
    local maintenant = RealTime()
    for _, e in ipairs(ents.FindByClass("ent_ark_academy_board")) do
        if IsValid(e) and IsValid(e.Web) then
            local annote = ARK_ACADEMY.TraitsCL and ARK_ACADEMY.TraitsCL.Cible == e
            local d = pieds:Distance(e:GetPos())
            local youtube = B.EstYouTube and B.EstYouTube(e.WebURL or "")
            local limite = youtube and math.min(B.PorteeVue(e), B.PorteeSon(e)) or B.PorteeVue(e)
            if not annote and (e:IsDormant() or d > limite) then
                e:CouperWeb()
            elseif not youtube then
                local vol = math.Round(B.Volume() * B.FacteurSon(e, annote and 0 or d), 2)
                if vol ~= e._volZone or maintenant > (e._volZoneT or 0) then
                    e._volZone, e._volZoneT = vol, maintenant + 1
                    e.Web:RunJavascript("var _v=document.getElementById('v'); if(_v){_v.volume="
                        .. string.format("%.2f", vol) .. ";}")
                end
            end
        end
    end
end)

