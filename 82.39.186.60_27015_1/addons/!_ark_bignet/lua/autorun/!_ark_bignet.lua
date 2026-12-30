-- oink.industries
-- lua source: addons/!_ark_bignet/lua/autorun/!_ark_bignet.lua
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

-- ARK_BIGNET — canal commun pour les GROS syncs (tables > ~4KB).
--
-- Probleme resolu : un message net de 7-37KB fragmente en 12-25 paquets UDP ;
-- un seul fragment perdu = message entier perdu = pics de packet loss 37-47%
-- mesures en war. Et serialiser+envoyer plusieurs gros messages dans un meme
-- tick bloque le serveur (freeze tick).
--
-- Ce helper : serialise (TableToJSON) + compresse (LZMA) UNE fois, decoupe en
-- chunks de ~8KB, et draine 1 chunk par tick par joueur (etale, jamais de
-- burst). Coalescing : re-Send du meme msgName vers la meme cible pendant
-- qu'une file attend REMPLACE l'ancien contenu (le dernier etat gagne).
--
-- API :
--   Serveur : ARK_BIGNET.Send(msgName, target, tbl)
--             target = Player (cible) ou nil (tous les joueurs)
--   Client  : ARK_BIGNET.Receive(msgName, function(tbl) ... end)
--
-- Le canal est fiable et ordonne (net GMod) : le client re-assemble les chunks
-- dans l'ordre ; un chunk index 1 reinitialise le buffer du msgName (rend le
-- remplacement en cours de drain sur).
-- ───────────────────────────────────────────────────────────────

ARK_BIGNET = ARK_BIGNET or {}

-- 2400 octets = ~2 datagrammes UDP par chunk (au lieu de ~7 a 8000). Les releves
-- post-migration montraient encore des pics de loss attribues aux chunks 8KB.
-- Debit max par joueur : 2400 x 20 ticks = 48KB/s -> un blob de 26KB compresse
-- (equilibrage) part en ~0.55s, un panel type coffre/boutique en 1-2 ticks.
local CHUNK_SIZE = 2400

if SERVER then

    util.AddNetworkString("ARK_BIGNET")

    -- File par joueur : indices first/last, sans decalage des jobs au retrait.
    -- job = { name = msgName, chunks = {...}, n = nChunks, i = prochain index }
    local queues = {}

    local function BuildChunksFromData(data)
        data = data or ""
        local n = math.max(1, math.ceil(#data / CHUNK_SIZE))
        local chunks = {}
        for i = 1, n do
            chunks[i] = string.sub(data, (i - 1) * CHUNK_SIZE + 1, i * CHUNK_SIZE)
        end
        return chunks, n
    end

    local function BuildChunks(tbl)
        local json = util.TableToJSON(tbl or {})
        return BuildChunksFromData(util.Compress(json) or "")
    end

    local function SameChunks(job, chunks, n)
        if job.n ~= n then return false end
        for i = 1, n do
            if job.chunks[i] ~= chunks[i] then return false end
        end
        return true
    end

    -- key (optionnel) : cle de coalescing. Par defaut le remplacement en file se
    -- fait par msgName seul (snapshot unique). Pour un message multiplexe par
    -- entite (ex: offsets perso PAR JOUEUR sur le meme msgName), passer une cle
    -- distincte (le sid) : deux jobs de cles differentes coexistent dans la file,
    -- deux jobs de MEME cle se remplacent (dernier etat gagne).
    -- prioritaire : un menu que le joueur VIENT d'ouvrir (coffre, coffre-banque).
    -- Il attendait derriere tout ce qui etait deja en file pour ce joueur, a
    -- un morceau par tick : le menu mettait parfois des secondes a apparaitre.
    -- Il passe maintenant en tete et part jusqu'a PRIORITE_PAR_TICK morceaux
    -- par tick (un contenu de coffre : un a trois morceaux).
    local function Enqueue(msgName, target, chunks, n, key, prioritaire)
        key = key or ""
        local targets
        if target ~= nil then
            if not IsValid(target) then return end
            targets = { target }
        else
            targets = player.GetAll()
        end

        for _, ply in ipairs(targets) do
            if IsValid(ply) and ply:IsPlayer() and not ply:IsBot() then
                local q = queues[ply]
                if not q then
                    q = { byName = {}, first = 1, last = 0 }
                    queues[ply] = q
                end

                -- Coalescing : un job de meme (msgName, key) en attente est remplace
                -- si son contenu change. S'il etait partiellement envoye, le
                -- client reinitialise son buffer au chunk index 1 suivant.
                -- Index des jobs EN ATTENTE : pas de balayage de la file pour
                -- chaque mise a jour. La liste garde exactement son ordre FIFO.
                local byKey = q.byName[msgName]
                if not byKey then byKey = {} q.byName[msgName] = byKey end
                local job = byKey[key]
                if job then
                    -- Un doublon exact encore en transit n'a pas besoin de
                    -- renvoyer les premiers chunks. Aucun cache apres livraison :
                    -- une nouvelle demande pourra toujours reparer l'etat client.
                    if not SameChunks(job, chunks, n) then
                        job.chunks, job.n, job.i = chunks, n, 1
                    end
                    if prioritaire then job.prio = true end
                else
                    job = { name = msgName, key = key, chunks = chunks, n = n, i = 1, prio = prioritaire or nil }
                    if prioritaire then
                        q.first = q.first - 1
                        q[q.first] = job
                    else
                        q.last = q.last + 1
                        q[q.last] = job
                    end
                    byKey[key] = job
                end
            end
        end
    end

    function ARK_BIGNET.Send(msgName, target, tbl, key, prioritaire)
        -- Serialisation/compression UNE fois, chunks partages entre toutes les cibles.
        local chunks, n = BuildChunks(tbl)
        Enqueue(msgName, target, chunks, n, key, prioritaire)
    end

    -- Variante pour blob PRE-COMPRESSE (util.Compress(util.TableToJSON(tbl))) que
    -- l'appelant met en cache : zero re-serialisation par envoi. C'est le chemin
    -- des gros states statiques (equilibrage, offsets globaux) ou la serialisation
    -- par-join etait elle-meme un cout (freeze tick).
    function ARK_BIGNET.SendRaw(msgName, target, compressedData, key, prioritaire)
        local chunks, n = BuildChunksFromData(compressedData)
        Enqueue(msgName, target, chunks, n, key, prioritaire)
    end

    local PRIORITE_PAR_TICK = 4

    -- Instrumentation : compteur d'octets REELLEMENT drainés par msgName (donc
    -- par recipient — un broadcast a 40 joueurs compte 40x). Comme tout passe
    -- par ce drain (Send ET SendRaw), ça donne le poids reseau exact de chaque
    -- feature sur le canal partage. Le label lagwatch "ARK_BIGNET" ne distingue
    -- pas les msgName (un seul net message) : ce compteur, lui, oui.
    --   ark_bignet_stats        -> dump trie par octets
    --   ark_bignet_stats_reset  -> remet a zero
    ARK_BIGNET._stats = ARK_BIGNET._stats or {}

    -- Ring 60 buckets de 1s {msgName -> octets} : donne "qui emettait A CET
    -- INSTANT" (correle avec un gel/pic de loss horodate), la ou _stats est
    -- un cumul sans temps. + octets par destinataire (SteamID64) pour savoir
    -- VERS QUI le canal pousse. Cout : ~3 additions + 1 os.time par chunk
    -- (max ~40 chunks/tick).
    ARK_BIGNET._ring = ARK_BIGNET._ring or {}
    ARK_BIGNET._playerBytes = ARK_BIGNET._playerBytes or {}

    hook.Add("Think", "ARK_BIGNET_Drain", function()
        if next(queues) == nil then return end
        local stats = ARK_BIGNET._stats
        local ring = ARK_BIGNET._ring
        local pbytes = ARK_BIGNET._playerBytes
        local now = os.time()
        local slot = now % 60
        local rb = ring[slot]
        if not rb or rb.t ~= now then
            rb = { t = now, msgs = {} }
            ring[slot] = rb
        end
        for ply, q in pairs(queues) do
            if not IsValid(ply) or q.first > q.last then
                queues[ply] = nil
            else
              -- un morceau par tick ; un envoi prioritaire en tete, jusqu'a quatre
              for _ = 1, (q[q.first].prio and PRIORITE_PAR_TICK or 1) do
                local job = q[q.first]
                if not job then break end
                local part = job.chunks[job.i]
                net.Start("ARK_BIGNET")
                    net.WriteString(job.name)
                    net.WriteUInt(job.n, 16)
                    net.WriteUInt(job.i, 16)
                    net.WriteUInt(#part, 16)
                    net.WriteData(part, #part)
                net.Send(ply)
                local s = stats[job.name]
                if not s then s = { bytes = 0, chunks = 0 } stats[job.name] = s end
                s.bytes = s.bytes + #part
                s.chunks = s.chunks + 1
                rb.msgs[job.name] = (rb.msgs[job.name] or 0) + #part
                local sid = ply._ark_bignet_sid
                if not sid then sid = ply:SteamID64() or "?" ply._ark_bignet_sid = sid end
                pbytes[sid] = (pbytes[sid] or 0) + #part
                job.i = job.i + 1
                if job.i > job.n then
                    local byKey = q.byName[job.name]
                    byKey[job.key] = nil
                    if next(byKey) == nil then q.byName[job.name] = nil end
                    q[q.first] = nil
                    q.first = q.first + 1
                    if q.first > q.last then queues[ply] = nil end
                    break
                end
              end
            end
        end
    end)

    -- Delta depuis le dernier appel — consomme par l'observability (payload
    -- 5s -> exporter -> Prometheus gmod_bignet_bytes{msg}). Deux tables
    -- SEPAREES (par msg, par joueur) : pas de produit croise = cardinalite
    -- bornee.
    local _lastMsgSnap, _lastPlySnap = {}, {}
    function ARK_BIGNET.ConsumeStatsDelta()
        local msgs, plys = {}, {}
        for name, s in pairs(ARK_BIGNET._stats) do
            local prev = _lastMsgSnap[name] or 0
            if s.bytes > prev then
                msgs[#msgs + 1] = { name = name, bytes = s.bytes - prev }
            end
            _lastMsgSnap[name] = s.bytes
        end
        for sid, b in pairs(ARK_BIGNET._playerBytes) do
            local prev = _lastPlySnap[sid] or 0
            if b > prev then
                plys[#plys + 1] = { sid = sid, bytes = b - prev }
            end
            _lastPlySnap[sid] = b
        end
        return msgs, plys
    end

    -- Chaque dump postmortem embarque le top bignet de LA minute du gel :
    -- "CAUSE: ARK_BIGNET" devient "ARK_AccessoryOffsets_PersoSync 41KB/60s".
    hook.Add("ARK_LagPostmortem_Dump", "ARK_BIGNET_AttachTop", function(dump)
        local cutoff = os.time() - 60
        local agg = {}
        for _, rb in pairs(ARK_BIGNET._ring) do
            if rb.t >= cutoff then
                for name, b in pairs(rb.msgs) do
                    agg[name] = (agg[name] or 0) + b
                end
            end
        end
        local arr = {}
        for name, b in pairs(agg) do arr[#arr + 1] = { name = name, bytes = b } end
        table.sort(arr, function(a, b) return a.bytes > b.bytes end)
        local top = {}
        for i = 1, math.min(#arr, 15) do top[i] = arr[i] end
        dump.bignet_top_60s = top
    end)

    -- Cleanup du compteur par joueur au depart (evite la croissance infinie)
    hook.Add("PlayerDisconnected", "ARK_BIGNET_StatCleanup", function(ply)
        local sid = ply._ark_bignet_sid or (ply.SteamID64 and ply:SteamID64())
        if sid then
            timer.Simple(30, function()
                ARK_BIGNET._playerBytes[sid] = nil
                _lastPlySnap[sid] = nil
            end)
        end
    end)

    concommand.Add("ark_bignet_stats", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        local arr = {}
        for name, s in pairs(ARK_BIGNET._stats) do
            arr[#arr + 1] = { name = name, bytes = s.bytes, chunks = s.chunks }
        end
        table.sort(arr, function(a, b) return a.bytes > b.bytes end)
        local out = "[ARK_BIGNET] octets draines par msgName (cumul depuis reset) :\n"
        local total = 0
        for _, e in ipairs(arr) do
            total = total + e.bytes
            out = out .. string.format("  %-46s %9.1f KB  (%d chunks)\n", e.name, e.bytes / 1024, e.chunks)
        end
        out = out .. string.format("  %-46s %9.1f KB\n", "TOTAL", total / 1024)
        if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, out) else print(out) end
    end)

    concommand.Add("ark_bignet_stats_reset", function(ply)
        if IsValid(ply) and not ply:IsSuperAdmin() then return end
        ARK_BIGNET._stats = {}
        print("[ARK_BIGNET] stats reset")
    end)

else

    -- handlers[msgName] = { [id] = fn }. Sans id, slot "default" : re-enregistrer
    -- REMPLACE (semantique net.Receive — sur pour les receivers re-enregistres a
    -- chaque ouverture de panel). Plusieurs fichiers ecoutant le MEME message
    -- passent des ids distincts (ex: ChestList ecoute par 2 UIs).
    local handlers = {}
    local buffers = {}   -- buffers[msgName] = { parts = {}, n = nChunks }
    -- Duree de reception du dernier message de chaque nom (premier morceau ->
    -- dernier), lue par le chrono des menus (ark_chrono_menus).
    ARK_BIGNET.Derniers = ARK_BIGNET.Derniers or {}

    function ARK_BIGNET.Receive(msgName, fn, id)
        handlers[msgName] = handlers[msgName] or {}
        handlers[msgName][id or "default"] = fn
    end

    net.Receive("ARK_BIGNET", function()
        local name = net.ReadString()
        local n    = net.ReadUInt(16)
        local i    = net.ReadUInt(16)
        local len  = net.ReadUInt(16)
        local part = net.ReadData(len)

        local b = buffers[name]
        -- Chunk 1 (ou incoherence de sequence) = nouveau message : reset du buffer.
        if i == 1 or not b or b.n ~= n then
            b = { parts = {}, n = n, debut = SysTime() }
            buffers[name] = b
        end
        b.parts[i] = part

        if i == n then
            local data = table.concat(b.parts, "", 1, n)
            buffers[name] = nil
            ARK_BIGNET.Derniers[name] = { duree = SysTime() - (b.debut or SysTime()), n = n, fin = SysTime() }
            local json = util.Decompress(data)
            local tbl = json and util.JSONToTable(json)
            local slots = handlers[name]
            if slots and istable(tbl) then
                for _, fn in pairs(slots) do
                    fn(tbl)
                end
            end
        end
    end)

end

