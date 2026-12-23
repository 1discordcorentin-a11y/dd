-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-003.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[3] = [==[
tion: kv-reflet 1.6s ease-in-out .4s 2; pointer-events: none; }
.reveil .b3d .reflet, .b3d.reveil .reflet { animation: kv-reflet 1.6s ease-in-out 1; }
.bplat { height: 44px; padding: 0 18px; border-radius: 14px; display: flex; align-items: center; justify-content: center; gap: 8px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.82); background: rgba(5,15,20,.45); border: 1px solid rgba(244,247,243,.12); transition: background .15s, border-color .15s; }
.bplat:hover { background: rgba(244,247,243,.07); border-color: rgba(244,247,243,.2); }
.bplat .sous { font-size: 12px; font-weight: 600; color: var(--or); }


.direct { position: absolute; left: 32px; right: 32px; top: 24px; height: 44px; display: flex; align-items: center; gap: 8px; overflow: hidden; -webkit-mask-image: linear-gradient(90deg, #000 88%, transparent); }
.direct .rouge { flex: none; display: flex; align-items: center; gap: 8px; padding-right: 8px; font-size: 12px; font-weight: 700; letter-spacing: .14em; color: var(--alerte); }
.direct .rouge i { width: 8px; height: 8px; border-radius: 50%; background: var(--alerte); animation: kv-pouls 1.6s 3; }
.puce { flex: none; height: 36px; padding: 0 14px 0 6px; border-radius: 10px; display: flex; align-items: center; gap: 8px; background: rgba(5,15,20,.45); border: 1px solid transparent; animation: kv-glisse .5s cubic-bezier(.2,1.2,.4,1) both; }
.puce img { width: 44px; height: 28px; object-fit: contain; }
.puce .qui { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.64); }
.puce .quoi { font-size: 13px; font-weight: 700; }
.puce.M { background: rgba(255,209,102,.1); border-color: rgba(255,209,102,.35); }
.puce.moi { background: rgba(34,201,190,.14); border-color: rgba(127,232,220,.4); }


.liste-defil { position: absolute; left: 0; right: 8px; top: 0; bottom: 116px; overflow-x: hidden; overflow-y: scroll; }
.liste-defil::-webkit-scrollbar { width: 6px; }
.liste-defil::-webkit-scrollbar-thumb { border-radius: 3px; background: rgba(127,232,220,.28); }
.liste-defil::-webkit-scrollbar-track { margin: 24px 0 8px; background: transparent; }
.liste-defil .direct, .liste-defil .hero-evt, .liste-defil .borne-bandeau { right: 18px; }
.liste-fondu { position: absolute; left: 0; right: 14px; bottom: 116px; height: 32px; background: linear-gradient(180deg, rgba(15,42,51,0), #0F2A33); pointer-events: none; }
.grille-caisses { margin: 78px 18px 0 32px; padding-bottom: 40px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 36px 24px; }
.avec-evt .grille-caisses { margin-top: 340px; }

.f-armes { --f-rgb: 255,209,102; --f-c: #FFE29A; }
.f-gants { --f-rgb: 255,143,207; --f-c: #FFC4E7; }
.f-cosm { --f-rgb: 212,255,122; --f-c: #E8FFB4; }
.famille { min-width: 0; }
.famille-g { display: grid; gap: 28px 24px; }
.famille-t { height: 32px; margin: 0 0 38px 2px; display: flex; align-items: center; gap: 10px; min-width: 0; }
.famille-t .pic { flex: none; width: 32px; height: 32px; border-radius: 10px; display: flex; align-items: center; justify-content: center; color: #10262E; background: rgb(var(--f-rgb)); box-shadow: 0 3px 0 rgba(0,0,0,.35), 0 0 22px rgba(var(--f-rgb),.3); }
.famille-t b { flex: none; font-family: var(--titre); font-weight: 400; font-size: 23px; line-height: 1; color: rgb(var(--f-rgb)); text-shadow: 0 2px 0 rgba(0,0,0,.35); }
.famille-t .l { min-width: 0; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.6); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.famille-t::after { content: ''; flex: 1 1 24px; min-width: 24px; height: 2px; border-radius: 2px; background: linear-gradient(90deg, rgba(var(--f-rgb),.5), rgba(var(--f-rgb),0)); }
.famille .carte { border-color: rgba(var(--f-rgb),.18); }
.famille .carte::after { content: ''; position: absolute; left: 24px; right: 24px; bottom: -1px; height: 3px; border-radius: 3px 3px 0 0; background: rgb(var(--f-rgb)); opacity: .85; }
.famille .carte:hover { border-color: rgba(var(--f-rgb),.75); }
.famille .carte::before { box-shadow: 0 0 0 5px rgba(var(--f-rgb),.08), 0 22px 46px rgba(0,0,0,.38); }
.famille .carte .degats-c { color: var(--f-c); border-color: rgba(var(--f-rgb),.6); }
.famille .carte .degats-c svg { color: rgb(var(--f-rgb)); }
.carte { position: relative; height: 220px; border-radius: 20px; text-align: left; background: #12313B; border: 1px solid rgba(255,255,255,.06); transition: transform .22s ease, border-color .22s ease; animation: kv-monte .45s cubic-bezier(.2,1.2,.4,1) both; }
.carte::before { content: ''; position: absolute; left: -1px; top: -1px; right: -1px; bottom: -1px; border-radius: 20px; box-shadow: 0 0 0 5px rgba(255,209,102,.07), 0 22px 46px rgba(0,0,0,.38); opacity: 0; transition: opacity .22s ease; pointer-events: none; }
.carte:hover::before { opacity: 1; }
.carte .amb { position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 20px; opacity: .85; transition: opacity .25s; }
.carte:hover { transform: translateY(-5px); border-color: rgba(255,209,102,.7); }
.carte:hover .amb { opacity: 1; }
.carte .boite { position: absolute; left: 50%; top: -24px; width: 280px; height: 170px; margin-left: -140px; object-fit: contain; transition: transform .35s cubic-bezier(.2,1.4,.4,1); }
.carte .flotte::before { content: ''; position: absolute; left: 50%; top: 122px; width: 170px; height: 24px; margin-left: -85px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.55), transparent); }
.carte .flotte { position: absolute; left: 0; top: 0; width: 100%; height: 100%; transform: translateZ(0); }
.carte.reveil .flotte { animation: kv-flotte-lent 1.6s ease-in-out 1; }
.carte:hover .boite { transform: translateY(-6px) scale(1.05) rotate(-1.5deg); }
.carte .txt { position: absolute; left: 18px; right: 16px; top: 142px; display: flex; flex-direction: column; align-items: flex-start; gap: 4px; }
.carte .ligne { align-self: stretch; height: 26px; display: flex; align-items: center; justify-content: space-between; gap: 10px; }
.carte .nom { min-width: 0; font-family: var(--titre); font-size: 21px; line-height: 1.1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.carte .ligne .chip-cle { flex: none; height: 26px; padding: 0 9px; border-radius: 9px; }
.carte .myth { max-width: 100%; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 600; line-height: 1.3; color: var(--or-c); }
.carte .myth svg { flex: none; }
.carte .myth span { min-width: 0; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.carte .recent { max-width: 100%; display: flex; align-items: center; gap: 6px; font-size: 12px; font-weight: 600; line-height: 1.3; color: rgba(244,247,243,.6); white-space: nowrap; }
.carte .recent i { flex: none; width: 6px; height: 6px; border-radius: 50%; }
.carte .recent .l2 { min-width: 0; overflow: hidden; text-overflow: ellipsis; }
.carte .recent .l2 b { font-weight: 700; color: var(--craie); }
.carte .recent .qd { flex: none; color: rgba(244,247,243,.38); }
.chip-cle { height: 28px; padding: 0 10px; border-radius: 10px; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; color: var(--lagon); background: rgba(34,201,190,.14); }
.fleche { width: 36px; height: 36px; border-radius: 12px; display: grid; place-items: center; color: rgba(244,247,243,.7); background: rgba(244,247,243,.06); transition: background .2s, color .2s, transform .2s; }
.carte:hover .fleche { background: var(--turq); color: #06302E; transform: translateX(3px); }
.ruban { position: absolute; right: 16px; top: -12px; height: 26px; padding: 0 10px; border-radius: 9px; display: flex; align-items: center; font-size: 11px; font-weight: 700; letter-spacing: .12em; color: #06302E; background: var(--lagon); box-shadow: 0 6px 16px rgba(34,201,190,.35); animation: kv-surgit .35s cubic-bezier(.2,1.6,.4,1) .3s both; }
.ruban.or { color: #3A2600; background: var(--or); box-shadow: 0 6px 16px rgba(255,209,102,.35); }

.pied { position: absolute; left: 32px; right: 32px; bottom: 32px; height: 68px; display: flex; align-items: center; gap: 24px; }
.jour { flex: 0 0 404px; height: 68px; padding: 0 12px; border-radius: 18px; display: flex; align-items: center; gap: 12px; background: linear-gradient(90deg, rgba(34,201,190,.16), rgba(34,201,190,.05)); border: 1px solid rgba(127,232,220,.3); }
.jour.pris { background: rgba(5,15,20,.35); border-color: rgba(244,247,243,.06); }
.jour .ico { width: 44px; height: 44px; flex: none; border-radius: 12px; display: grid; place-items: center; color: #06302E; background: var(--turq); box-shadow: 0 0 18px rgba(34,201,190,.45); }
.jour.pris .ico { color: rgba(244,247,243,.5); background: rgba(244,247,243,.06); box-shadow: none; }
.jour .lignes { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.jour .l1 { font-size: 15px; font-weight: 700; }
.jour .l2 { font-size: 13px; font-weight: 500; color: rgba(244,247,243,.64); }
.jour .go { height: 40px; padding: 0 16px; border-radius: 12px; font-size: 14px; font-weight: 700; color: #06302E; background: linear-gradient(180deg, #8FF0E5, var(--turq)); }
.sep { width: 1px; height: 40px; background: rgba(244,247,243,.08); }
.collection { flex: 1; display: flex; flex-direction: column; gap: 10px; text-align: left; }
.collection .l { display: flex; justify-content: space-between; font-size: 13px; font-weight: 700; }
.collection .l span:first-child { color: rgba(244,247,243,.64); }
.barre { height: 6px; border-radius: 6px; background: rgba(5,15,20,.6); overflow: hidden; }
.barre i { display: block; height: 100%; border-radius: 6px; background: var(--turq); transition: width .8s cubic-bezier(.2,1,.4,1); }


.scene-caisse { position: absolute; left: 32px; top: 24px; width: 500px; height: 388px; border-radius: 20px; overflow: hidden; }
.scene-caisse .rayons { position: absolute; left: -250px; top: -340px; width: 1000px; height: 1000px; }
.scene-caisse .halo { position: absolute; left: 60px; top: 10px; width: 380px; height: 320px; }
.scene-caisse .ombre { position: absolute; left: 150px; top: 270px; width: 220px; height: 26px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.6), transparent); }
.scene-caisse .boite { position: absolute; left: 90px; top: 6px; width: 320px; height: 282px; object-fit: contain; object-position: bottom; will-change: transform; animation: kv-pose .7s cubic-bezier(.2,1.4,.4,1) both; }

.scene-caisse.cosm .boite { top: 44px; height: 244px; }
.vue .scene-caisse.reveil .boite, .scene-caisse.reveil .boite { animation: kv-flotte 1.8s ease-in-out 1; }
.scene-caisse::after { content: ''; position: absolute; left: 0; top: 0; right: 0; bottom: 0; background: radial-gradient(closest-side at 50% 42%, rgba(255,255,255,.95), rgba(255,255,255,0)); opacity: 0; pointer-events: none; }
.scene-caisse::after { will-change: opacity; }
.scene-caisse.eclate::after { animation: kv-blanc .62s ease-out .28s both; }

.scene-caisse .onde { position: absolute; left: 150px; top: 47px; width: 200px; height: 200px; border-radius: 50%; border: 4px solid; opacity: 0; pointer-events: none; }
.scene-caisse.eclate .onde { animation: kv-onde .6s cubic-bezier(.2,.7,.3,1) .32s both; }
.scene-caisse.eclate .boite { animation: kv-eclate .62s cubic-bezier(.3,.6,.3,1) both; }
.retour { position: absolute; left: 16px; top: 16px; height: 36px; padding: 0 14px 0 10px; border-radius: 12px; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; color: rgba(244,247,243,.82); background: rgba(5,15,20,.5); transition: background .15s; }
.retour:hover { background: rgba(5,15,20,.75); }
.scene-caisse .legende { position: absolute; left: 24px; right: 24px; bottom: 22px; display: flex; flex-direction: column; gap: 6px; }
.scene-caisse .legende b { font-family: var(--titre); font-weight: 400; font-size: 34px; line-height: 1; text-shadow: 0 2px 0 rgba(0,0,0,.45); }
.scene-caisse .legende span { font-size: 15px; font-weight: 500; color: rgba(244,247,243,.72); }

.panneau { position: absolute; left: 32px; top: 428px; width: 500px; height: 268px; padding: 24px; border-radius: 20px; background: rgba(5,15,20,.35); border: 1px solid rgba(127,232,220,.1); display: flex; flex-direction: column; }
.panneau .l1 { height: 28px; display: flex; align-items: center; justify-content: space-between; font-size: 14px; }
.panneau .prix { display: flex; align-items: center; gap: 8px; font-weight: 600; color: rgba(244,247,243,.64); }
.panneau .prix b { font-weight: 700; color: var(--craie); }
.panneau .n { font-weight: 700; color: var(--lagon); }
.panneau .n.zero { color: rgba(244,247,243,.44); }
.ouvrir { margin-top: 16px; height: 72px; font-size: 30px; border-radius: 20px; }

.ouvrir.ecran { font-size: 22px; letter-spacing: .01em; }
.b3d.turq.ouvrir::after { content: ''; position: absolute; left: -6px; right: -6px; top: -6px; bottom: -10px; border-radius: 24px; border: 2px solid rgba(127,232,220,.7); opacity: 0; animation: kv-respire 2.4s ease-in-out 2; pointer-events: none; }
.reveil .b3d.turq.ouvrir::after { animation: kv-respire 2.4s ease-in-out 1; }
.vol { position: absolute; z-index: 20; width: 34px; height: 34px; border-radius: 10px; display: grid; place-items: center; color: #06302E; background: #7FE8DC; box-shadow: 0 0 18px rgba(127,232,220,.8); pointer-events: none; animation: kv-vol .9s cubic-bezier(.3,.6,.3,1) forwards; }
.panneau .l3 { margin-top: 14px; height: 40px; display: flex; align-items: center; justify-content: space-between; }
.segments { display: flex; gap: 4px; padding: 4px; border-radius: 12px; background: rgba(5,15,20,.5); }
.segments button { width: 52px; height: 32px; border-radius: 9px; font-family: var(--titre); font-size: 14px; color: rgba(244,247,243,.64); transition: color .15s, background .15s; }
.segments button:hover { color: var(--craie); }
.segments button.on { color: #06302E; background: var(--lagon); }
.interrupteur { height: 32px; display: flex; align-items: center; gap: 10px; font-size: 13px; font-weight: 600; color: rgba(244,247,243,.64); }
.interrupteur .rail { position: relative; width: 36px; height: 20px; border-radius: 10px; background: rgba(244,247,243,.16); transition: background .2s; }
.interrupteur .rail i { position: absolute; top: 2px; left: 2px; width: 16px; height: 16px; border-radius: 50%; background: var(--craie); transition: left .2s cubic-bezier(.2,1.4,.4,1); }
.interrupteur.on .rail { background: var(--turq); }
.interrupteur.on .rail i { left: 18px; }

.contenu { position: absolute; left: 556px; top: 24px; width: 812px; display: flex; flex-direction: column; }
.myths { margin-top: 8px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
.myth-tuile { position: relative; height: 120px; border-radius: 16px; overflow: hidden; background: radial-gradient(80% 120% at 22% 60%, rgba(255,209,102,.26), transparent 70%), #1E1A0D; border: 1px solid rgba(255,209,102,.55); }
.myth-tuile.seul { grid-column: span 2; }
.myth-tuile.seul img { left: 40px; width: 300px; }
.myth-tuile.seul .t { left: 380px; }
.myth-tuile img { position: absolute; left: 8px; top: 10px; width: 176px; height: 100px; object-fit: contain; filter: drop-shadow(0 8px 10px rgba(0,0,0,.55)); }
.myth-tuile .t { position: absolute; left: 194px; right: 18px; top: 18px; bottom: 16px; display: flex; flex-direction: column; gap: 4px; }
.myth-tuile .a { font-size: 11px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.myth-tuile .s { font-family: var(--titre); font-size: 19px; line-height: 1.1; color: var(--or-c); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.myth-tuile .serie { margin-top: auto; font-size: 12px; font-weight: 700; color: var(--or); }
.myth-tuile .barre i { background: var(--or); }
.myth-tuile .brille { position: absolute; top: 0; bottom: 0; left: 0; width: 18%; background: linear-gradient(90deg, transparent, rgba(255,240,200,.14), transparent); will-change: transform; transform: translateX(-120%); animation: kv-reflet 2.2s ease-in-out .5s 1; }
.reveil .myth-tuile .brille { animation: kv-reflet 2.2s ease-in-out 1; }
.legende-paliers { margin-top: 20px; display: flex; gap: 16px; }
.reste { margin-top: 8px; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 10px; }
.tuile { position: relative; height: 96px; padding: 6px 10px 10px; border-radius: 14px; overflow: hidden; display: flex; flex-direction: column; background: #12313B; border: 1px solid rgba(255,255,255,.05); transition: transform .18s ease; }
.tuile:hover { transform: translateY(-3px); }
.reste .tuile { height: auto; }
.tuile img { width: 100%; height: 50px; flex: 1 1 auto; min-height: 0; object-fit: contain; filter: drop-shadow(0 6px 8px rgba(0,0,0,.5)); }
.tuile .a { margin-top: auto; font-size: 10px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.44); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tuile .s { font-size: 13px; font-weight: 700; line-height: 1.15; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tuile .trait { position: absolute; left: 10px; right: 10px; bottom: 0; height: 3px; border-radius: 3px 3px 0 0; }
.tuile .possede { position: absolute; right: 8px; top: 8px; width: 18px; height: 18px; border-radius: 50%; display: grid; place-items: center; color: #06302E; background: var(--lagon); }


.choix-cles { position: absolute; left: 32px; top: 24px; width: 820px; }
.grille-cles { margin-top: 16px; display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 16px; }
.tuile-cle { position: relative; height: 200px; padding: 0 16px 16px; border-radius: 20px; display: flex; flex-direction: column; text-align: left; background: #12313B; border: 1px solid rgba(255,255,255,.06); transition: transform .18s ease, border-color .18s; }
.tuile-cle:hover { transform: translateY(-3px); }
.tuile-cle::before { content: ''; position: absolute; left: 50%; top: 104px; width: 124px; height: 20px; margin-left: -62px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.45), transparent); pointer-events: none; }
.tuile-cle img { position: relative; align-self: center; width: 160px; height: 124px; object-fit: contain; transition: transform .3s cubic-bezier(.2,1.4,.4,1); }
.tuile-cle:hover img { transform: translateY(-4px) scale(1.04); }
.tuile-cle .nom { margin-top: 2px; font-family: var(--titre); font-size: 17px; line-height: 1.1; }

.tuile-cle .fam { margin-top: auto; font-size: 10px; font-weight: 700; letter-spacing: .12em; color: rgb(var(--f-rgb)); }
.tuile-cle::after { content: ''; position: absolute; left: 22px; right: 22px; bottom: -1px; height: 3px; border-radius: 3px 3px 0 0; background: rgb(var(--f-rgb)); opacity: .85; pointer-events: none; }
.tuile-cle .l { margin-top: 6px; display: flex; align-items: center; justify-content: space-between; font-size: 13px; font-weight: 700; }
.coche { position: absolute; right: 12px; top: 12px; width: 26px; height: 26px; border-radius: 50%; display: grid; place-items: center; color: #3A2600; background: var(--or); animation: kv-surgit .3s cubic-bezier(.2,1.6,.4,1); }
.serie-jours { position: absolute; left: 32px; top: 508px; width: 820px; height: 180px; padding: 20px 24px 20px 16px; border-radius: 20px; display: flex; align-items: center; gap: 20px; background: linear-gradient(90deg, rgba(34,201,190,.14), rgba(34,201,190,.03) 70%); border: 1px solid rgba(127,232,220,.24); }
.serie-jours > img { flex: none; width: 150px; height: 140px; object-fit: contain; filter: drop-shadow(0 12px 14px rgba(0,0,0,.5)); }
.serie-jours .mil { flex: 1; display: flex; flex-direction: column; }
.serie-jours .t1 { font-family: var(--titre); font-size: 20px; line-height: 1; }
.serie-jours .t2 { margin-top: 6px; font-size: 14px; font-weight: 500; color: rgba(244,247,243,.64); }
.jours { margin-top: 16px; display: flex; gap: 8px; }
.j { width: 56px; height: 56px; border-radius: 14px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 3px; font-size: 11px; font-weight: 700; color: rgba(244,247,243,.38); background: rgba(5,15,20,.4); border: 1px solid transparent; }
.j.fait { color: var(--lagon); background: rgba(34,201,190,.12); }
.j.auj { color: #06302E; background: var(--lagon); animation: kv-anneau 1.8s 3; }
.j.or { color: var(--or); background: rgba(255,209,102,.1); border-color: rgba(255,209,102,.5); }
.serie-jours .droite { flex: none; width: 152px; display: flex; flex-direction: column; gap: 8px; }
.serie-jours .droite .b3d { height: 52px; font-size: 19px; border-radius: 16px; }
.serie-jours .droite .b3d.eteint { color: rgba(244,247,243,.5); background: rgba(244,247,243,.06); box-shadow: none; cursor: default; }
.serie-jours .droite span { text-align: center; font-size: 12px; font-weight: 600; color: rgba(244,247,243,.5); }

.achat { position: absolute; left: 876px; top: 24px; width: 492px; height: 664px; padding: 24px; border-radius: 24px; display: flex; flex-direction: column; background: rgba(5,15,20,.4); }
.achat .tete { height: 88px; display: flex; align-items: center; gap: 16px; }
.achat .vign { flex: none; width: 104px; height: 88px; border-radius: 16px; display: grid; place-items: center; }
.achat .vign img { width: 100px; height: 84px; object-fit: contain; filter: drop-shadow(0 6px 8px rgba(0,0,0,.5)); }
.achat .tete .c { display: flex; flex-direction: column; gap: 6px; }
.achat .tete .k { font-size: 12px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.achat .tete b { font-family: var(--titre); font-weight: 400; font-size: 26px; line-height: 1; }
.packs { margin-top: 20px; display: flex; flex-direction: column; gap: 8px; }
.pack { height: 58px; padding: 0 16px; border-radius: 14px; display: flex; align-items: center; gap: 12px; text-align: left; background: rgba(5,15,20,.4); border: 1px solid rgba(255,255,255,.06); transition: background .15s, border-color .15s, transform .15s; }

.premier { margin-top: 14px; padding: 10px 14px; border-radius: 14px; display: flex; align-items: center; gap: 10px; color: #3A2600; background: linear-gradient(180deg, #FFE7A6, #FFD166 60%, #EBAF35); box-shadow: 0 8px 22px rgba(255,209,102,.25); }
.premier span { display: flex; flex-direction: column; gap: 1px; }
.premier b { font-family: var(--titre); font-weight: 400; font-size: 16px; line-height: 1.1; }
.premier small { font-size: 11px; font-weight: 700; opacity: .75; }
.pack .nb .double { margin-left: 8px; font-style: normal; font-size: 11px; font-weight: 700; padding: 2px 6px; border-radius: 6px; color: #3A2600; background: var(--or); }
.b3d .x2 { margin-left: 4px; padding: 2px 7px; border-radius: 8px; font-size: 14px; color: var(--or); background: #3A2600; }
.pack:hover { background: rgba(34,201,190,.05); }
.pack.on { background: rgba(34,201,190,.1); border: 1.5px solid var(--turq); }
.pack .rond { flex: none; width: 20px; height: 20px; border-radius: 50%; display: grid; place-items: center; border: 2px solid rgba(244,247,243,.24); }
.pack.on .rond { border-color: var(--turq); }
.pack .rond i { width: 10px; height: 10px; border-radius: 50%; background: transparent; transition: transform .2s cubic-bezier(.2,1.6,.4,1); transform: scale(0); }
.pack.on .rond i { background: var(--turq); transform: scale(1); }
.pack .nb { font-family: var(--titre); font-size: 17px; }
.pack .remise { height: 22px; padding: 0 8px; border-radius: 7px; display: flex; align-items: center; font-size: 12px; font-weight: 700; color: #3A2600; background: var(--or); }
.pack .tag { font-size: 12px; font-weight: 700; color: var(--lagon); }
.pack .px { margin-left: auto; display: flex; align-items: baseline; gap: 8px; }
.pack .avant { font-size: 13px; font-weight: 600; text-decoration: line-through; color: rgba(244,247,243,.38); }
.pack .px b { font-family: var(--titre); font-weight: 400; font-size: 18px; }
.payer { margin-top: 10px; height: 64px; font-size: 24px; border-radius: 18px; }

.majeur { margin-top: 16px; display: flex; align-items: center; gap: 9px; width: 100%; padding: 0; background: none; border: 0; cursor: pointer; text-align: left; font-family: inherit; font-size: 13px; font-weight: 600; color: rgba(244,247,243,.72); }
.majeur .coche-m { flex: none; width: 20px; height: 20px; display: grid; place-items: center; border-radius: 6px; border: 2px solid rgba(244,247,243,.35); color: transparent; transition: background .15s, border-color .15s; }
.majeur.on .coche-m { background: #22C9BE; border-color: #22C9BE; color: #0F2A33; }
.majeur:hover .coche-m { border-color: #7FE8DC; }
.majeur.tremble { animation: kv-tremble .4s ease-out; }
.majeur.tremble .coche-m { border-color: #F06A5A; }
@keyframes kv-tremble { 20% { transform: translateX(-6px); } 40% { transform: translateX(5px); } 60% { transform: translateX(-3px); } 80% { transform: translateX(2px); } }
.offre .majeur { margin-top: 12px; }
.achat .note { margin-top: 10px; text-align: center; font-size: 13px; font-weight: 500; color: rgba(244,247,243,.5); }
.ou { margin-top: auto; display: flex; align-items: center; gap: 12px; font-size: 12px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.38); }
.ou i { flex: 1; height: 1px; background: rgba(244,247,243,.1); }
.dollars { margin-top: 12px; height: 52px; padding: 0 18px; border-radius: 16px; display: flex; align-items: center; justify-content: space-between; color: var(--or); background: rgba(255,209,102,.06); border: 1px solid rgba(255,209,102,.3); transition: background .15s; }
.dollars:hover { background: rgba(255,209,102,.12); }
.dollars.court { opacity: .55; }
.dollars span { font-size: 14px; font-weight: 700; color: rgba(244,247,243,.72); }
.dollars b { font-family: var(--titre); font-weight: 400; font-size: 18px; }
.achat .reste-d { margin-top: 8px; height: 16px; text-align: center; font-size: 12px; font-weight: 600; color: rgba(244,247,243,.5); }
.achat .reste-d.manque { color: var(--alerte); }


.armes { position: absolute; left: 32px; top: 24px; width: 248px; height: 664px; display: flex; flex-direction: column; }
.armes .liste { margin-top: 12px; display: flex; flex-direction: column; gap: 4px; }
.armes .liste button { height: 40px; padding: 0 12px 0 14px; border-radius: 12px; display: flex; align-items: center; justify-content: space-between; font-size: 15px; font-weight: 700; color: rgba(244,247,243,.82); transition: background .15s; }
.armes .liste button:hover { background: rgba(244,247,243,.05); }
.armes .liste button.on { color: #06302E; background: var(--lagon); }
.armes .liste button span { font-size: 12px; color: rgba(244,247,243,.38); }
.armes .liste button.on span { color: rgba(6,48,46,.7); }
.armes .total { margin-top: auto; height: 56px; padding: 0 14px; border-radius: 14px; display: flex; flex-direction: column; justify-content: center; gap: 8px; background: rgba(5,15,20,.35); }
.armes .total .l { display: flex; justify-content: space-between; font-size: 13px; font-weight: 700; }
.armes .total .l span { color: rgba(244,247,243,.64); }
.vitrine { position: absolute; left: 304px; top: 24px; width: 1064px; height: 240px; border-radius: 20px; overflow: hidden; border: 1px solid rgba(255,255,255,.08); }
.vitrine::before { content: ''; position: absolute; left: 104px; top: 196px; width: 340px; height: 30px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.5), transparent); }
.vitrine .im { position: absolute; left: 24px; top: 20px; width: 500px; height: 200px; object-fit: contain; animation: kv-pose .6s cubic-bezier(.2,1.4,.4,1) both; }
.vitrine .t { position: absolute; left: 560px; right: 32px; top: 32px; bottom: 32px; display: flex; flex-direction: column; }
.vitrine .k { display: flex; align-items: center; gap: 8px; font-size: 12px; font-weight: 700; letter-spacing: .14em; color: var(--lagon); }
.vitrine b { margin-top: 10px; font-family: var(--titre); font-weight: 400; font-size: 40px; line-height: 1; }
.chips { margin-top: 14px; display: flex; gap: 8px; flex-wrap: wrap; }
.chip { height: 28px; padding: 0 10px; border-radius: 9px; display: flex; align-items: center; gap: 6px; font-size: 12px; font-weight: 700; }
.vitrine .actions { margin-top: auto; display: flex; gap: 10px; }
.vitrine .actions > * { flex: 1; min-width: 0; height: 52px; padding: 0 10px; border-radius: 14px; flex-direction: column; gap: 1px; font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; }
.vitrine .actions small { font-size: 12px; font-weight: 700; opacity: .8; white-space: nowrap; }
.vitrine .actions .bplat small { color: var(--or); opacity: 1; }
.vitrine .vide { position: absolute; left: 0; right: 0; top: 0; bottom: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; color: rgba(244,247,243,.64); font-size: 15px; font-weight: 600; }
.vitrine .vide b { font-size: 24px; margin: 0; color: var(--craie); }
.skins-titre { position: absolute; left: 304px; top: 288px; width: 1064px; }
.grille-skins { position: absolute; left: 304px; top: 332px; width: 1064px; height: 356px; display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); grid-auto-rows: 172px; gap: 12px; overflow-y: auto; }
.skin { position: relative; padding: 12px 14px 14px; border-radius: 18px; overflow: hidden; display: flex; flex-direction: column; text-align: left; background: #12313B; border: 1px solid rgba(255,255,255,.06); transition: transform .18s ease, border-color .18s; }
.skin:hover { transform: translateY(-3px); }
.skin.manque { background: rgba(5,15,20,.3); border: 1px dashed rgba(244,247,243,.12); }
.skin.equipe { border: 1.5px solid rgba(127,232,220,.7); }
.skin.choisi { box-shadow: 0 0 0 3px rgba(255,209,102,.5); }
.skin img { width: 100%; height: 78px; object-fit: contain; filter: drop-shadow(0 8px 10px rgba(0,0,0,.5)); }
.skin.manque img { filter: brightness(0) opacity(.42); }
.skin .n { margin-top: auto; display: flex; align-items: center; gap: 6px; font-size: 15px; font-weight: 700; line-height: 1.2; }
.skin.manque .n { color: rgba(244,247,243,.5); }
.skin .n i { width: 7px; height: 7px; border-radius: 50%; flex: none; }
.skin .info { margin-top: 6px; font-size: 12px; font-weight: 600; color: rgba(244,247,243,.5); }
.skin .ou-trouver { margin-top: 6px; display: flex; align-items: center; gap: 4px; font-size: 12px; font-weight: 700; color: var(--lagon); }
.skin .badge { position: absolute; right: 10px; top: 10px; height: 24px; padding: 0 8px; border-radius: 8px; display: flex; align-items: center; gap: 4px; font-size: 11px; font-weight: 700; color: #06302E; background: var(--lagon); }
.skin .nb { position: absolute; left: 10px; top: 10px; height: 22px; padding: 0 7px; border-radius: 7px; display: flex; align-items: center; font-size: 11px; font-weight: 700; color: var(--craie); background: rgba(5,15,20,.6); }


.vers-contrat { margin-top: 12px; height: 64px; padding: 0 14px; border-radius: 14px; display: flex; flex-direction: column; justify-content: center; gap: 3px; text-align: left; background: radial-gradient(90% 120% at 0% 50%, rgba(255,209,102,.16), transparent 70%), rgba(5,15,20,.35); border: 1px solid rgba(255,209,102,.35); transition: border-color .15s, transform .15s; }
.vers-contrat:hover { border-color: rgba(255,209,102,.7); transform: translateY(-2px); }
.vers-contrat b { font-family: var(--titre); font-weight: 400; font-size: 17px; color: var(--or-c); }
.vers-contrat span { font-size: 12px; font-weight: 600; color: rgba(244,247,243,.6); }
.armes .total { margin-top: 12px; }
.armes .liste { flex: 1; }
.contrat-tete { position: absolute; left: 32px; right: 32px; top: 24px; height: 48px; display: flex; align-items: center; gap: 16px; }
.retour-plat { height: 40px; padding: 0 14px 0 10px; border-radius: 12px; display: flex; align-items: center; gap: 6px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.82); background: rgba(5,15,20,.45); }
.contrat-tete .c { display: flex; flex-direction: column; gap: 3px; }
.contrat-tete b { font-family: var(--titre); font-weight: 400; font-size: 24px; line-height: 1; color: var(--or-c); }
.contrat-tete .c span { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.6); }
.contrat-paliers { position: absolute; left: 32px; top: 88px; }
.contrat-paliers button { width: auto; height: 36px; padding: 0 14px; display: flex; align-items: center; gap: 6px; font-family: var(--texte); font-size: 13px; font-weight: 700; color: rgba(244,247,243,.6); }
.contrat-paliers button i { font-style: normal; min-width: 22px; height: 20px; padding: 0 6px; border-radius: 10px; display: inline-flex; align-items: center; justify-content: center; font-size: 11px; color: var(--craie); background: rgba(244,247,243,.1); }
.contrat-paliers button.on i { color: #06302E; background: rgba(6,48,46,.15); }
.contrat-emplacements { position: absolute; left: 32px; right: 32px; top: 140px; height: 84px; display: flex; align-items: center; gap: 8px; }
.emplacement { width: 92px; height: 72px; border-radius: 14px; display: grid; place-items: center; font-family: var(--titre); font-size: 18px; color: rgba(244,247,243,.18); background: rgba(5,15,20,.45); border: 1.5px dashed rgba(244,247,243,.14); }
.emplacement.plein { border-style: solid; background: #12313B; }
.emplacement.plein.nouveau { animation: kv-surgit .25s cubic-bezier(.2,1.6,.4,1); }
.emplacement.plein img { width: 82px; height: 56px; object-fit: contain; filter: drop-shadow(0 4px 6px rgba(0,0,0,.5)); }
.emplacement.aspire { animation: kv-aspire .5s cubic-bezier(.6,0,.8,.3) forwards; }
.fleche-c { margin-left: 4px; color: rgba(244,247,243,.4); }
.resultat-c { margin-left: auto; width: 150px; height: 72px; border-radius: 14px; display: flex; align-items: center; justify-content: center; gap: 8px; border: 1.5px solid; }
.resultat-c b { font-family: var(--titre); font-weight: 400; font-size: 17px; }
.contrat-grille { position: absolute; left: 32px; right: 24px; top: 240px; bottom: 104px; padding-right: 8px; overflow-y: auto; display: grid; grid-template-columns: repeat(8, minmax(0, 1fr)); grid-auto-rows: 118px; gap: 10px; align-content: start; }
.tuile-c { position: relative; padding: 6px 8px 8px; border-radius: 14px; display: flex; flex-direction: column; text-align: left; border: 1.5px solid rgba(255,255,255,.06); transition: transform .15s, border-color .15s; }
.tuile-c:hover { transform: translateY(-2px); }
.tuile-c.pris { border-color: var(--lagon); box-shadow: inset 0 0 0 1px rgba(127,232,220,.4); }
.tuile-c img { width: 100%; height: 58px; object-fit: contain; filter: drop-shadow(0 6px 8px rgba(0,0,0,.5)); }
.tuile-c .a { margin-top: auto; font-size: 9px; font-weight: 700; letter-spacing: .08em; color: rgba(244,247,243,.44); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tuile-c .s { font-size: 12px; font-weight: 700; line-height: 1.15; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.tuile-c .eq { position: absolute; left: 6px; top: 6px; height: 18px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; font-size: 10px; font-weight: 700; color: #06302E; background: var(--lagon); }
.tuile-c .ok { position: absolute; right: 6px; top: 6px; width: 20px; height: 20px; border-radius: 50%; display: grid; place-items: center; color: #06302E; background: var(--lagon); }
.contrat-vide { grid-column: 1 / -1; padding: 60px 0; text-align: center; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.6); }
.contrat-bas { position: absolute; left: 32px; right: 32px; bottom: 32px; height: 60px; display: flex; align-items: center; justify-content: center; gap: 16px; }
.contrat-bas .bplat { height: 52px; padding: 0 22px; border-radius: 16px; font-size: 14px; }
.contrat-bas .signer { width: 340px; height: 60px; flex-direction: column; gap: 2px; border-radius: 18px; }
.contrat-bas .signer b { font-family: var(--titre); font-weight: 400; font-size: 22px; line-height: 1; }
.contrat-bas .signer small { font-family: var(--texte); font-size: 12px; font-weight: 700; opacity: .72; letter-spacing: 0; }


.marche-barre { position: absolute; left: 32px; right: 32px; top: 24px; height: 44px; display: flex; align-items: center; gap: 12px; }
.recherche { flex: 1; height: 44px; padding: 0 14px; border-radius: 14px; display: flex; align-items: center; gap: 10px; color: rgba(244,247,243,.5); background: rgba(5,15,20,.45); border: 1px solid rgba(244,247,243,.08); }
.recherche input { flex: 1; min-width: 0; height: 40px; border: 0; outline: 0; background: transparent; font-family: var(--texte); font-size: 15px; font-weight: 600; color: var(--craie); }
.recherche input::placeholder { color: rgba(244,247,243,.38); }
.marche-barre .segments { flex: none; }
.marche-barre .segments button { width: auto; padding: 0 12px; font-family: var(--texte); font-size: 13px; font-weight: 700; }
.marche-barre .bplat.on, .bplat.on { color: #06302E; background: var(--lagon); border-color: var(--lagon); }
.marche-grille { position: absolute; left: 32px; right: 24px; top: 92px; bottom: 52px; padding-right: 8px; overflow-y: auto; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); grid-auto-rows: 212px; gap: 12px; align-content: start; }
.annonce { position: relative; padding: 12px 14px 14px; border-radius: 18px; overflow: hidden; display: flex; flex-direction: column; border: 1px solid rgba(255,255,255,.08); animation: kv-entre .3s ease-out both; }
.annonce.a-moi { box-shadow: inset 0 0 0 1.5px rgba(127,232,220,.5); }
.annonce img { width: 100%; height: 84px; object-fit: contain; filt]==]

