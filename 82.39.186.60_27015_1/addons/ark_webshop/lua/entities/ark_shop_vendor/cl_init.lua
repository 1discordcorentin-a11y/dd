-- oink.industries
-- lua source: addons/ark_webshop/lua/entities/ark_shop_vendor/cl_init.lua
include('shared.lua')

function ENT:Draw() self:DrawModel() end

-- L'etiquette au-dessus du vendeur : la MEME que celle des coffres et des
-- objets au sol (ARK_LABEL3D). Ecrire un cam.Start3D2D ici aurait donne un
-- libelle a part, d'une autre taille, mal trie contre les effets translucides,
-- et surtout un deuxieme badge « E » a l'ecran quand un coffre est a cote.
-- La bibliotheque commune arbitre : un seul « E », sur ce que la touche va
-- reellement ouvrir.
function ENT:ArkLabel(tOut)
    if not isfunction(self.GetVendorLabel) then return false end
    local nom = self:GetVendorLabel()
    -- Etiquette vide = variable reseau pas encore arrivee. On ne dessine rien,
    -- la frame suivante corrigera.
    if nom == '' then return false end
    tOut.titre = nom
    tOut.touche = 'E'
    tOut.verbe = 'Parler'
    return true
end

-- UNE SEULE couche pour TOUS les vendeurs, pas une par classe.
--
-- Les 66 vendeurs sont autant de classes distinctes qui heritent toutes de
-- celle-ci. Passer par RegisterEntityClass pour chacune aurait cree 66
-- minuteurs et 66 balayages ents.FindInSphere toutes les 0,2 s, soit plus de
-- trois cents par seconde pour afficher un nom. On balaye donc une fois, en
-- reconnaissant les vendeurs a leur marqueur partage.
local PORTEE = 400
local actifs, opts = {}, {}
local sommet = Vector(0, 0, 0)

local function Rafraichir()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local n = 0
    for _, e in ipairs(ents.FindInSphere(lp:GetPos(), PORTEE + 250)) do
        if e.IsArkaiaVendor then
            n = n + 1
            actifs[n] = e
        end
    end
    for i = #actifs, n + 1, -1 do actifs[i] = nil end
end

local function Inscrire()
    if not ARK_LABEL3D or not ARK_LABEL3D.Register then return end
    timer.Remove('ArkVendeur_Label3D_Set')
    timer.Create('ArkVendeur_Label3D_Set', 0.2, 0, Rafraichir)
    Rafraichir()

    ARK_LABEL3D.Register('ark_vendeurs', 100, function(add)
        for i = 1, #actifs do
            local e = actifs[i]
            if IsValid(e) then
                local cull, dist = ARK_LABEL3D.Culled(e:GetPos(), PORTEE)
                if not cull then
                    -- Table reutilisee : le chemin par frame n'alloue rien.
                    local o = opts[i]
                    if not o then
                        o = {}
                        opts[i] = o
                    end
                    o.id = 'vendeur:' .. e:EntIndex()
                    o.portee = PORTEE
                    o.titre, o.sous, o.colSous, o.touche, o.verbe, o.accent = nil, nil, nil, nil, nil, nil
                    if isfunction(e.ArkLabel) and e:ArkLabel(o) then
                        -- Sommet du CENTRE de la boite, suivant la rotation de
                        -- l'entite : OBBMaxs() seul est un coin, et poserait le
                        -- nom sur l'epaule du vendeur.
                        local mins, maxs = e:OBBMins(), e:OBBMaxs()
                        sommet.x = (mins.x + maxs.x) * 0.5
                        sommet.y = (mins.y + maxs.y) * 0.5
                        sommet.z = maxs.z
                        add(e:LocalToWorld(sommet), dist, o)
                    end
                end
            end
        end
    end)
end

hook.Add('InitPostEntity', 'ArkVendeur_Label3D', Inscrire)
Inscrire()  -- rechargement a chaud : le hook ne repassera pas

