-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_tenseigan.lua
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

--
-- TENSEIGAN — habillage client : caméra, teinte, halo, HUD de technique.
--
-- Tout est piloté par des horloges LOCALES amorcées à la réception du message.
-- Rien n'est recalculé tant qu'aucun effet ne court : les trois hooks de rendu
-- sortent sur un test de nombre quand la pupille est fermée.

if not CLIENT then return end

-- Seule échéance encore utile : la mise en avant du libellé après un changement
-- de technique. Les autres pilotaient la caméra et la teinte, qui n'existent
-- plus.
local FX = { cycle = 0 }

local CYAN       = Color(90, 210, 255)
local CYAN_PALE  = Color(170, 235, 255)

-- Libellés lisibles. Ils vivent ICI et pas côté serveur : la fonction serveur
-- n'existe pas sur le client, et le HUD aurait affiché la clé brute
-- (« bouclier ») au lieu du nom de la technique.
local LABEL = {
    pupille  = "Tenseigan",
    prison   = "Prison gravitationnelle",
    bouclier = "Bouclier céleste",
    vision   = "Vision accrue",
}

-- Couleur scratch : le rendu ne doit allouer AUCUNE table par frame.
local sCol = Color(255, 255, 255, 255)

local function Teinte(dst, src, a)
    dst.r, dst.g, dst.b = src.r, src.g, src.b
    dst.a = 255 * a
    return dst
end

-- L'éveil et l'extinction sont ÉMIS PAR LE PORTEUR, depuis le serveur : tout
-- l'entourage les entend et ils se situent dans l'espace. Le client n'en rejoue
-- rien — il l'a fait un temps, et les deux copies décalées de quelques
-- millisecondes s'entendaient comme un défaut de son.
--
-- Ne reste ici que le retour du changement de technique : c'est une confirmation
-- d'interface, elle est en 2D et personne d'autre n'a à l'entendre.
net.Receive("ARK_Tenseigan_FX", function()
    local kind = net.ReadString()
    local porteur = net.ReadEntity()
    net.ReadEntity()   -- cible : lue pour ne pas désaligner la trame

    if kind ~= "cycle" then return end
    if porteur ~= LocalPlayer() then return end

    FX.cycle = CurTime() + 1.6
    surface.PlaySound("buttons/lightswitch2.wav")
end)

-- ── PAS DE CAMÉRA, PAS DE TEINTE D'ÉCRAN ────────────────────────────────────
--
-- Il y avait ici un à-coup de champ de vision à l'éveil et une teinte cyan sur
-- l'écran du porteur. Retirés à la demande de Slayn : la caméra du joueur ne se
-- touche pas, et les effets se jouent DANS LE MONDE — sur le corps, sur la
-- cible, au sol — pas sur l'objectif.
--
-- Ce qui reste côté client est du son et de l'interface : ni l'un ni l'autre ne
-- déforment ce que le joueur voit.

-- ── HUD : quelle technique est armée ────────────────────────────────────────
--
-- Le joueur DOIT savoir ce que son E vient de sélectionner avant d'appuyer.
-- Affiché en permanence tant que la pupille est ouverte, et mis en avant
-- pendant un instant après chaque changement.
surface.CreateFont("ArkTenseigan_Tech", {
    font = "Chinese Rocks Rg", size = 26, weight = 600, antialias = true, extended = true,
})

hook.Add("HUDPaint", "ARK_Tenseigan_HUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local now = CurTime()
    local actif = lp:GetNWBool("Ark_TenseiganActive", false)
    if not actif and now >= FX.cycle then return end

    local tech = lp:GetNWString("Ark_TenseiganTech", "pupille")
    local txt  = LABEL[tech] or LABEL.pupille

    -- Le changement récent tire l'oeil, puis l'affichage se calme.
    local a = 0.45
    if now < FX.cycle then
        a = 0.45 + math.min(1, (FX.cycle - now) / 1.6) * 0.55
    end

    local x, y = ScrW() * 0.5, ScrH() - 168

    draw.SimpleText(txt, "ArkTenseigan_Tech", x + 1, y + 1,
        Teinte(sCol, color_black, a * 0.8), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(txt, "ArkTenseigan_Tech", x, y,
        Teinte(sCol, tech == "pupille" and CYAN_PALE or CYAN, a),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if now < FX.cycle then
        draw.SimpleText("E — changer de technique", "ArkTenseigan_Tech", x, y + 24,
            Teinte(sCol, color_white, a * 0.35), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

