-- oink.industries
-- lua source: addons/ark_screenshot_evidence/lua/autorun/client/cl_screenshot_evidence.lua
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

if SERVER then return end

-- 8KB par chunk (au lieu de 60KB = ~42 fragments UDP upstream par message) et
-- envoi ESPACE 1 chunk/0.05s au lieu d'une rafale meme frame : l'upload d'une
-- preuve saturait la connexion du joueur capture (loss/choke pendant ~1s).
-- MAX_CHUNKS releve en proportion (100 x 8KB = 800KB, couvre les captures 4K).
local CHUNK_SIZE = 8000
local MAX_CHUNKS = 100

-- Duree pendant laquelle une capture prise au clic attend que le serveur la
-- demande. La demande suit la reponse du joueur de quelques centaines de ms.
local PREPRISE_DUREE = 15

ARK_Screenshot = ARK_Screenshot or {}

-- Captures prises par RequestSelf, par contexte : { data, expire }.
local preprises = {}
local numero = 0

-- Capture l'ecran a la prochaine image rendue, puis rappel(ok, data).
local function capturer(rappel)
    numero = numero + 1
    local nom = "ARK_Screenshot_Capture_" .. numero
    hook.Add("PostRender", nom, function()
        hook.Remove("PostRender", nom)
        local ok, data = pcall(render.Capture, {
            format = "jpeg",
            quality = 70,
            x = 0, y = 0,
            w = ScrW(), h = ScrH(),
            alpha = false,
        })
        local success = ok and data and #data > 0
        rappel(success and true or false, success and data or nil)
    end)
end

local function envoyer(uid, data)
    local total = math.ceil(#data / CHUNK_SIZE)
    if total < 1 or total > MAX_CHUNKS then return end

    -- Envoi cadence par timer : 1 chunk par tick de 0.05s. Le Done part du
    -- callback du DERNIER chunk (l'ancien timer fixe 0.5s partait AVANT la
    -- fin d'un upload long -> le serveur abandonnait la capture incomplete).
    local i = 0
    timer.Create("ARK_Screenshot_Upload_" .. uid, 0.05, total + 1, function()
        i = i + 1
        if i > total then
            net.Start("ARK_Screenshot_Done")
                net.WriteString(uid)
            net.SendToServer()
            return
        end
        local startp = (i - 1) * CHUNK_SIZE + 1
        local stopp = math.min(i * CHUNK_SIZE, #data)
        local chunk = data:sub(startp, stopp)
        net.Start("ARK_Screenshot_Chunk")
            net.WriteString(uid)
            net.WriteUInt(i, 16)
            net.WriteUInt(total, 16)
            net.WriteUInt(#chunk, 20)
            net.WriteData(chunk, #chunk)
        net.SendToServer()
    end)
end

-- Le serveur ouvre le transfert et fournit l'identifiant. Si une capture a
-- deja ete prise au clic pour ce meme contexte, c'est elle qui part : elle
-- montre l'ecran au moment de la decision, pas un instant apres.
net.Receive("ARK_Screenshot_Take", function()
    local uid = net.ReadString()
    local context = net.ReadString()

    local p = preprises[context]
    preprises[context] = nil
    if p and p.expire > RealTime() then
        envoyer(uid, p.data)
        return
    end

    capturer(function(ok, data)
        if ok then envoyer(uid, data) end
    end)
end)

-- CAPTURE AU CLIC, ENVOI A LA DEMANDE DU SERVEUR.
--
-- Cette fonction ouvrait elle-meme un transfert (ARK_Screenshot_ClientInit),
-- ce qui laissait tout client en ouvrir a volonte. Elle se contente maintenant
-- de prendre l'image et de la garder : le serveur la reclame par
-- ARK_Screenshot_Take quand il en a besoin. Elle ne rend donc plus
-- d'identifiant, et l'appelant laisse le serveur demander la capture.
function ARK_Screenshot.RequestSelf(context, opts)
    opts = opts or {}
    context = tostring(context or "")

    capturer(function(ok, data)
        if ok then
            local maintenant = RealTime()
            for k, v in pairs(preprises) do
                if v.expire <= maintenant then preprises[k] = nil end
            end
            preprises[context] = { data = data, expire = maintenant + PREPRISE_DUREE }
        end
        if opts.on_captured then pcall(opts.on_captured, ok) end
    end)
    return nil
end

