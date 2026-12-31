-- oink.industries
-- lua source: addons/lp_sonorisation/lua/lp_sonorisation/cl_stage.lua
local S=LP_Sono
-- Aide de proximité du porte-bloc. Aucun affichage passif pour le public.
local hints=CreateClientConVar("lp_sono_hints","1",true,false,"Aide discrète du porte-bloc",0,1)
local function describe(p,e)
    local kind=e.LPKind
    if kind=="rig" then return e.LPProduct=="case" and "E  ·  Sélectionner" or "Structure" end
    if kind=="supply" then
        if e:GetTripped() then return "Surcharge  ·  Alt + E pour réarmer",true end
        return (e:GetRunning() and "En marche" or "Arrêté").."  ·  Alt + E"
    end
    if p:KeyDown(IN_DUCK) and (IsValid(S.RouteTarget(e,1)) or IsValid(e:GetSupply())) then
        return "Ctrl + E  ·  Câblage"
    end
    if kind=="desk" then return "E  ·  Ouvrir la régie" end
    if kind=="fog" then
        local state,warning=S.FogStatus(e,CurTime())
        if e:GetMuted() and S.On(e) and e:GetReserve()>0 then
            state="Alt + E  ·  Réactiver"
        elseif not warning and not IsValid(e:GetDesk()) and IsValid(S.LastDesk) and S.FogOutput(e,CurTime())==0 then
            state="E  ·  Relier à la régie"
        end
        return state.."  ·  Liquide "..e:GetReserve().." %",warning
    end
    if not IsValid(e:GetDesk()) then
        local d=S.LastDesk
        if IsValid(d) and (d.LPProduct~="dmx" or S.IsLight(e)) then return "E  ·  Relier à la régie" end
        return "Sélectionnez une régie avec E"
    end
    if not S.On(e) then return "Hors tension",true end
    if e:GetMuted() then return "Alt + E  ·  Réactiver",true end
    if kind=="mic" then
        if e.LPProduct=="voxhf" then
            return IsValid(e:GetHolder()) and "E  ·  Rappeler" or "E  ·  Prendre le micro"
        end
        return IsValid(e:GetAnnouncer()) and "E  ·  Fermer" or "E  ·  Ouvrir le micro"
    end
    if S.IsAudio(e) then return (S.Zones[e:GetSoundZone()] or "Son").."  ·  Groupe "..e:GetBank() end
    return "Groupe "..e:GetBank()
end

local function connector(p,e)
    local k,point=S.AimedPort(p,e)
    if not k then return "Câblage","Visez une prise" end
    local pt=point:ToScreen()
    local name=k==2 and "Courant" or e.LPKind=="desk" and "Horloge" or S.IsLight(e) and "DMX" or "Audio"
    surface.SetDrawColor(k==2 and S.UI.gold or S.UI.blue)
    surface.DrawOutlinedRect(pt.x-8,pt.y-8,16,16,2)
    return name,IsValid(S.RouteTarget(e,k)) and "E  ·  Débrancher" or "E  ·  Brancher"
end

local target,since,intro,alpha=nil,0,0,0
local title,detail,warning
local function reset()
    target,title,intro,alpha=nil,nil,0,0
end
hook.Add("HUDPaint","LP_SonoHint",function()
    local p=LocalPlayer()
    if not IsValid(p) or not p:Alive() or p:InVehicle() then return reset() end
    if not hints:GetBool() then return reset() end
    local tool=S.ToolEquipped(p)
    local wiring=p:KeyDown(IN_DUCK) and p:KeyDown(IN_SPEED) and not p:KeyDown(IN_RELOAD)
        and (tool or S.Staff(p,"spawn") or S.Tech(p))
    if not tool and not wiring then return reset() end
    if S.RouteDraft or S.Mount or S.DiffActive or S.GuideActive() or IsValid(S.Frame)
        or IsValid(S.SceneWindow) or IsValid(S.DiffWindow) or gui.IsGameUIVisible() or vgui.CursorVisible() then
        return reset()
    end
    local now=RealTime()
    local e=p:GetEyeTrace().Entity
    if not IsValid(e) or not e.LPDevice or EyePos():DistToSqr(e:NearestPoint(EyePos()))>=180^2 then e=nil end
    wiring=wiring and e and e.LPKind~="rig" and e.LPKind~="supply"
    if intro==0 and tool then intro=now+2.6 end
    if target~=e then
        target,since=e,now
        if e then intro=-1 end
    end
    local show=false
    if wiring then
        title,detail=connector(p,e)
        warning,show=false,true
    elseif tool and e and now-since>=.28 then
        local action,warn=describe(p,e)
        if title~=S.Product(e).ref or action~=detail then since=now-.28 end
        title,detail,warning=S.Product(e).ref,action,warn
        show=now-since<3.2
    elseif tool and not e and now<intro then
        title,detail,warning,show="Clic droit","Montage et matériel",false,true
    end
    alpha=math.Approach(alpha,show and 1 or 0,RealFrameTime()*(show and 6 or 8))
    if not title or alpha<=0 then return end
    local U=S.UI
    local t=alpha*alpha*(3-2*alpha)
    local cap=math.min(480,ScrW()-32)
    local action=U.fit(detail,"LP.Note",cap*.57)
    surface.SetFont("LP.Note")
    local aw=surface.GetTextSize(action)
    local name=U.fit(title,"LP.Tag",cap-aw-52)
    surface.SetFont("LP.Tag")
    local tw=surface.GetTextSize(name)
    local w=tw+aw+52
    local x,y=math.floor((ScrW()-w)/2),math.floor(ScrH()*.81-17+5*(1-t))
    local accent=warning and U.gold or U.primary
    draw.RoundedBox(8,x,y,w,34,Color(10,17,28,193*t))
    draw.RoundedBox(2,x+12,y+11,3,12,Color(accent.r,accent.g,accent.b,245*t))
    draw.SimpleText(name,"LP.Tag",x+23,y+17,Color(247,250,255,255*t),0,1)
    draw.SimpleText(action,"LP.Note",x+w-14,y+17,Color(accent.r,accent.g,accent.b,255*t),2,1)
end)

hook.Add("PopulateToolMenu","LP_SonoStage",function()
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoStage","Matériel de scène","","",function(p)
        p:Help("Porte-bloc en main · Clic droit pour ouvrir le montage.")
        p:CheckBox("Afficher les indications du porte-bloc","lp_sono_hints")
        p:CheckBox("Membranes, curseurs et dalles LED","lp_sono_motion")
        p:Help("Cue 8 · Maj + E sur un curseur pour régler son groupe.")
        p:Help("Ctrl + Maj + E • visez une prise pour y relier la régie ou le groupe sélectionné. Répétez pour débrancher.")
        p:CheckBox("Écrans et témoins de proximité","lp_sono_displays")
        p:Button("Vérifier l’installation","lp_sono_check")
        p:Help("Vox HF • E sur le récepteur pour prendre le micro. Clic gauche pour parler, clic droit pour transmettre, R pour rendre.")
        p:Help("Micro sur pied • E pour ouvrir ou fermer le micro. Utilisez votre touche vocale habituelle.")
    end)
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoWiring","Câbles et courant","","",function(p)
        p:CheckBox("Afficher les câbles","lp_sono_cables")
        p:CheckBox("Repérer les câbles en couleur","lp_sono_cables_color")
        p:Button("État des câbles dans la console","lp_sono_cables_check")
        p:Help("Ctrl + E sur un appareil relié pour tracer son signal ou son alimentation. Posez les attaches depuis l’appareil vers la régie ou le groupe.")
        p:Help("E poser • Alt + E retirer • Maj + E valider • Ctrl + E annuler")
        p:Button("Annuler la pose","lp_sono_route","cancel")
        p:Help("Bleu = audio, violet = DMX, orange = secteur. E sur la console puis E sur chaque appareil.")
        p:Help("E sur un groupe puis R + E pour brancher ou débrancher. Alt + E sur le groupe pour démarrer. Maj + R + E pour revenir au secteur.")
        p:Button("Changer de départ A / B (groupe arrêté)","lp_sono_branch")
        p:Button("Remplir le réservoir visé","lp_sono_refill")
    end)
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoTests","Diagnostic et performances","","",function(p)
        p:Button("Vérifier les appareils et leurs liaisons","lp_sono_check")
        p:Button("Mesurer les FPS et la synchro • 30 s","lp_sono_session")
        p:Button("Comparer avec et sans effets • 30 s","lp_sono_bench")
        p:Help("La comparaison coupe vos effets pendant 10 s. Un second clic arrête la mesure. Rapports dans data/lp_sonorisation.")
    end)
    spawnmenu.AddToolMenuOption("Options","Liberty Paris","LPSonoPark","Stock et entreprise","","",function(p)
        local U=S.UI
        p:Help("Pour prolonger une structure, visez le bord du module précédent. Visez le centre pour empiler. Alt désactive l’aimantation.")
        if S.Staff(LocalPlayer(),"spawn") then
            for _,id in ipairs({"dmx","mic","voxhf","supply","podium","truss","case","steps","tower","ledwall"}) do p:Button(S.Products[id].ref.." • "..S.Products[id].style,"gm_spawnsent","lp_sono_"..id) end
        end
        if TEAM_LP_SONO then
            local function firm(label,op)
                p:Button(label,"lp_sono_firm",op)
            end
            p:Help("Entreprise • les dépôts sont définitifs. La caisse finance uniquement le matériel partagé.")
            firm("Mon entreprise et sa caisse","etat")
            for _,entry in ipairs({{"Créer une entreprise","creer","Nom de l’entreprise"},{"Déposer des fonds","depot","Montant définitif en euros"},{"Facturer la personne visée","facturer","Montant en euros, paiement sur accord"}}) do
                local title,op,question=unpack(entry)
                p:Button(title).DoClick=function()
                    U.prompt(title,question,"",function(v)
                        if v=="" then return end
                        RunConsoleCommand("lp_sono_firm",op,v)
                    end)
                end
            end
            firm("Inviter le technicien visé","inviter")
            firm("Accepter une invitation","accepter")
            firm("Retirer le technicien visé","retirer")
            firm("Lister les membres dans la console","membres")
            p:Button("Retirer un membre par identifiant").DoClick=function()
                U.prompt("Retirer un membre","Identifiant affiché dans la liste des membres","",function(v)
                    if v~="" then RunConsoleCommand("lp_sono_firm","retirer_membre",v) end
                end)
            end
            p:Button("Dissoudre l’entreprise").DoClick=function()
                U.confirm("La caisse, le stock et le matériel déployé doivent être vides. La dissolution est définitive.",
                    "Dissoudre l’entreprise","Demander la dissolution",function()
                        RunConsoleCommand("lp_sono_firm","dissoudre")
                        U.confirm("Confirmer la dissolution sous 30 secondes ?","Dissoudre l’entreprise","Dissoudre",
                            function() RunConsoleCommand("lp_sono_firm","dissoudre","confirmer") end,"Annuler")
                    end,"Annuler")
            end
            p:Button("Stock de l’entreprise","lp_sono_stock","societe")
            p:Help("Location technicien pour la durée du service, sans remboursement. Visez le sol.")
            p:Button("Ranger ou restituer l’appareil visé","lp_sono_return")
            p:Help("E sur un Tour 32 pour le sélectionner. Débranchez le projecteur acheté avant rangement.")
            p:Help("Tour 32 sélectionné • visez votre véhicule à l’arrêt, près du coffre. Un emplacement de transport par véhicule.")
            p:Button("Charger le Tour 32","lp_sono_truck","load")
            p:Button("Décharger derrière le véhicule","lp_sono_truck","unload")
            p:Button("Ranger le projecteur visé dans le Tour 32","lp_sono_pack")
            p:Button("Sortir le dernier projecteur au sol","lp_sono_unpack")
            p:Button("Afficher mes achats dans le chat","lp_sono_stock")
            p:Button("Autoriser ou retirer le technicien visé","lp_sono_assist")
            p:Help("Équipez le porte-bloc avant de poser un appareil.")
            local search=vgui.Create("DTextEntry")
            search:SetPlaceholderText("Rechercher un modèle ou une marque")
            U.input(search)
            p:AddItem(search)
            local results={}
            search.OnChange=function(self)
                local q=U.searchKey(string.Trim(self:GetValue()))
                for b,name in pairs(results) do b:SetVisible(string.find(name,q,1,true)~=nil) end
                p:InvalidateLayout(true)
            end
            local ids={}
            for id,item in pairs(S.Products) do if not item.diffusion then ids[#ids+1]=id end end
            table.sort(ids)
            for _,id in ipairs(ids) do
                local t=S.Products[id]
                local ref=id
                local b=p:Button(t.ref.." • "..t.style)
                results[b]=U.searchKey(t.ref.." "..t.style)
                b.DoClick=function()
                    local menu=S.UI.menu()
                    menu:AddOption("Sortir du stock",function() RunConsoleCommand("lp_sono_deploy",ref) end)
                    menu:AddOption("Louer • "..S.Price(t).." €",function()
                        U.confirm("La location prend fin à la déconnexion, sans remboursement.","Louer "..t.ref,"Louer",
                            function() RunConsoleCommand("lp_sono_rent",ref) end,"Annuler")
                    end)
                    local price=S.Price(t)*S.Stage.buyFactor
                    menu:AddOption("Acheter • "..price.." €",function()
                        S.UI.confirm("Acheter "..t.ref.." pour "..price.." € ?","Parc du technicien","Acheter",
                            function() RunConsoleCommand("lp_sono_buy",ref) end,"Annuler")
                    end)
                    menu:AddSpacer()
                    menu:AddOption("Sortir du parc de l’entreprise",function() RunConsoleCommand("lp_sono_deploy",ref,"societe") end)
                    menu:AddOption("Achat entreprise • "..price.." €",function()
                        S.UI.confirm("Débiter "..price.." € de la caisse pour "..t.ref.." ?","Direction","Acheter",
                            function() RunConsoleCommand("lp_sono_buy",ref,"societe") end,"Annuler")
                    end)
                    menu:Open()
                end
            end
        end
    end)
end)

