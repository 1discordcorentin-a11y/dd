-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/81-caisses-web-005.lua

KAVEN = KAVEN or {}
KAVEN.CaissesWeb = KAVEN.CaissesWeb or {}
KAVEN.CaissesWeb[5] = [==[
margin-top: 56px; }
.kc-pod-skin { position: relative; flex: none; max-width: 100%; margin-top: 4px; font-size: 11px; font-weight: 700; letter-spacing: .06em; text-transform: uppercase; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-pod-nom { position: relative; flex: none; max-width: 100%; margin-top: auto; display: flex; align-items: center; justify-content: center; gap: 6px; min-width: 0; }
.kc-pod-nom b { min-width: 0; font-family: var(--titre); font-weight: 400; font-size: 21px; line-height: 1.15; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-pod.m1 .kc-pod-nom b { font-size: 24px; }
.kc-pod-nom em { flex: none; height: 18px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; font-style: normal; font-size: 11px; font-weight: 700; letter-spacing: .1em; color: #06302E; background: var(--lagon); }
.kc-pod-val { position: relative; flex: none; margin-top: 2px; font-family: var(--titre); font-size: 17px; line-height: 1.2; color: var(--or); white-space: nowrap; }
.kc-pod-val small { margin-left: 6px; font-family: var(--texte); font-size: 12px; font-weight: 600; color: rgba(244,247,243,.55); }
.kc-pod .kc-jetons { position: relative; justify-content: center; margin-top: 8px; }
.kc-pod-socle { position: absolute; left: 0; right: 0; bottom: 0; height: 5px; background: rgb(var(--m)); opacity: .85; }

.kc-jetons { flex: none; display: flex; align-items: center; gap: 5px; min-width: 0; overflow: hidden; }
.kc-j { flex: none; height: 24px; padding: 0 8px 0 6px; border-radius: 8px; display: flex; align-items: center; gap: 4px; border: 1px solid; white-space: nowrap; }
.kc-j svg { flex: none; }
.kc-j i { flex: none; width: 8px; height: 8px; margin: 0 2px; border-radius: 2px; transform: rotate(45deg); }
.kc-j b { font-family: var(--titre); font-weight: 400; font-size: 14px; line-height: 1; }
.kc-j small { font-size: 12px; font-weight: 700; opacity: .92; }
.kc-jetons.grand { margin-top: 6px; gap: 6px; }
.kc-jetons.grand .kc-j { height: 30px; padding: 0 10px 0 8px; border-radius: 10px; gap: 6px; }
.kc-jetons.grand .kc-j b { font-size: 16px; }
.kc-jetons.grand .kc-j small { font-size: 13px; }

.kc-liste { position: absolute; left: 0; right: 0; top: 316px; bottom: 0; padding-right: 10px; overflow-y: auto; display: flex; flex-direction: column; gap: 8px; }
.kc-liste::-webkit-scrollbar, .kc-grille::-webkit-scrollbar { width: 6px; }
.kc-liste::-webkit-scrollbar-thumb, .kc-grille::-webkit-scrollbar-thumb { border-radius: 3px; background: rgba(127,232,220,.28); }
.kc-liste::-webkit-scrollbar-track, .kc-grille::-webkit-scrollbar-track { background: transparent; }
.kc-ligne { position: relative; flex: none; width: 100%; height: 70px; padding: 0 14px 0 8px; border-radius: 16px; display: flex; align-items: center; gap: 12px; text-align: left; background: #12313B; border: 2px solid rgba(127,232,220,.06); animation: kv-monte .4s cubic-bezier(.2,1.2,.4,1) both; }
.kc-ligne::before { content: ''; position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 14px; background: rgba(244,247,243,.05); opacity: 0; transition: opacity .15s; pointer-events: none; }
.kc-ligne:hover::before { opacity: 1; }
.kc-ligne.moi { background: linear-gradient(90deg, rgba(34,201,190,.2), rgba(34,201,190,.03) 70%), #12313B; }

.kc-ligne.on { border-color: var(--lagon); }
.kc-ligne.vide { animation: none; background: rgba(18,49,59,.5); }
.kc-rang { flex: none; width: 44px; text-align: center; font-family: var(--titre); font-size: 22px; color: rgba(244,247,243,.55); }
.kc-rang.long { font-size: 16px; }
.kc-med { flex: none; width: 44px; height: 44px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-family: var(--titre); font-size: 21px; line-height: 1; color: #3A2600; background: linear-gradient(180deg, #FFEDBB, #FFD166 55%, #E9A92E); box-shadow: 0 3px 0 #9A6A12, inset 0 0 0 2px rgba(255,255,255,.32); }
.kc-med.m2 { color: #1E2A30; background: linear-gradient(180deg, #FBFDFE, #CCD8DE 55%, #9AADB6); box-shadow: 0 3px 0 #63757D, inset 0 0 0 2px rgba(255,255,255,.4); }
.kc-med.m3 { color: #3A1A05; background: linear-gradient(180deg, #F8D2AE, #E8A874 55%, #BF7440); box-shadow: 0 3px 0 #7A4318, inset 0 0 0 2px rgba(255,255,255,.28); }
.kc-med.grand { width: 76px; height: 76px; font-size: 38px; }
.kc-qui { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 6px; }
.kc-nom, .kc-nom2 { display: flex; align-items: center; gap: 8px; min-width: 0; }
.kc-nom b { min-width: 0; font-family: var(--titre); font-weight: 400; font-size: 18px; line-height: 1.15; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-nom em, .kc-nom2 em { flex: none; height: 18px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; font-style: normal; font-size: 11px; font-weight: 700; letter-spacing: .1em; color: #06302E; background: var(--lagon); }
.kc-cpt { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.6); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-cpt b, .kc-detail b { font-weight: 700; }
.kc-ved { flex: none; width: 116px; height: 58px; display: flex; align-items: center; justify-content: center; }
.kc-ved img { width: 112px; height: 54px; object-fit: contain; filter: drop-shadow(0 5px 6px rgba(0,0,0,.45)); }
.kc-val { flex: none; width: 96px; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.kc-val b { font-family: var(--titre); font-weight: 400; font-size: 17px; line-height: 1.1; color: var(--or); white-space: nowrap; }
.kc-val small { font-size: 12px; font-weight: 600; color: rgba(244,247,243,.5); white-space: nowrap; }
.kc-droite { position: absolute; left: 752px; right: 28px; top: 20px; bottom: 96px; border-radius: 24px; overflow: hidden; background: rgba(5,15,20,.32); border: 1px solid rgba(127,232,220,.1); }
.kc-tete { position: absolute; left: 0; right: 0; top: 0; height: 226px; overflow: hidden; border-bottom: 1px solid rgba(127,232,220,.08); }
.kc-tete .rayons { position: absolute; left: 368px; top: -206px; width: 620px; height: 620px; pointer-events: none; }
.kc-vedette { position: absolute; right: 18px; top: 10px; width: 420px; height: 206px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 6px; }
.kc-vedette img { width: 390px; height: 160px; object-fit: contain; filter: drop-shadow(0 14px 16px rgba(0,0,0,.55)); }
.kc-ved-nom { font-size: 12px; font-weight: 700; letter-spacing: .1em; text-transform: uppercase; white-space: nowrap; }
.kc-ved-nom b { font-family: var(--titre); font-weight: 400; font-size: 17px; letter-spacing: .02em; text-transform: none; margin-left: 4px; }
.kc-id { position: absolute; left: 24px; right: 450px; top: 20px; height: 186px; display: flex; align-items: center; gap: 18px; }
.kc-grang { flex: none; font-family: var(--titre); font-size: 44px; line-height: 1; }
.kc-grang .o { font-size: 22px; }
.kc-lui { min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.kc-k { font-size: 12px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.kc-nom2 b { min-width: 0; font-family: var(--titre); font-weight: 400; font-size: 32px; line-height: 1.1; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-sous { font-size: 15px; font-weight: 600; color: rgba(244,247,243,.72); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-sous b { font-weight: 700; color: var(--or); }
.kc-filtres { position: absolute; left: 20px; right: 20px; top: 240px; height: 38px; display: flex; gap: 6px; }
.kc-filtres button { height: 36px; padding: 0 12px; border-radius: 11px; display: flex; align-items: center; gap: 7px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.75); background: rgba(5,15,20,.5); border: 1px solid rgba(244,247,243,.08); }
.kc-filtres button.on { color: #06302E; background: var(--lagon); border-color: transparent; }
.kc-filtres i { font-style: normal; font-family: var(--titre); font-size: 13px; opacity: .8; }
.kc-filtres .pt { width: 8px; height: 8px; border-radius: 50%; }
.kc-grille { position: absolute; left: 20px; right: 12px; top: 290px; bottom: 0; padding: 0 8px 20px 0; overflow-y: auto; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); grid-auto-rows: 156px; gap: 12px; align-content: start; }
.kc-tuile { position: relative; overflow: hidden; padding: 10px 10px 12px; border-radius: 16px; display: flex; flex-direction: column; align-items: stretch; text-align: left; border: 1.5px solid; animation: kv-monte .35s cubic-bezier(.2,1.2,.4,1) both; transition: transform .15s ease; }
.kc-tuile:hover { transform: translateY(-3px); }
.kc-tuile.vide { animation: none; background: rgba(18,49,59,.5); border-color: rgba(127,232,220,.06); }
.kc-tuile img { flex: none; width: 100%; height: 72px; margin-top: 8px; object-fit: contain; filter: drop-shadow(0 6px 8px rgba(0,0,0,.45)); }

.kc-haut { position: absolute; z-index: 2; left: 8px; right: 8px; top: 8px; display: flex; gap: 4px; pointer-events: none; }
.kc-num { height: 20px; padding: 0 7px; border-radius: 6px; display: flex; align-items: center; font-size: 11px; font-weight: 700; color: #3A2600; background: var(--or); }
.kc-num.s { color: #2B0005; background: #FF6B5E; }
.kc-x { margin-left: auto; height: 20px; padding: 0 7px; border-radius: 6px; display: flex; align-items: center; font-family: var(--titre); font-size: 12px; color: var(--craie); background: rgba(5,15,20,.72); }

.kc-a { flex: none; margin-top: 6px; font-size: 10px; font-weight: 700; letter-spacing: .1em; color: rgba(244,247,243,.48); }
.kc-s { flex: none; font-size: 14px; font-weight: 700; line-height: 1.2; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-puces { flex: none; min-height: 18px; margin-top: auto; display: flex; gap: 4px; overflow: hidden; }
.kc-puces span { flex: none; height: 18px; padding: 0 6px; border-radius: 6px; display: flex; align-items: center; gap: 3px; font-size: 10px; font-weight: 700; white-space: nowrap; }
.kc-st { color: #2E1200; background: #FFB48A; }
.kc-eq { color: #06302E; background: var(--lagon); }
.kc-mv { color: var(--craie); background: rgba(244,247,243,.14); }
.kc-trait { position: absolute; left: 0; right: 0; bottom: 0; height: 3px; }
.kc-rien { position: absolute; left: 0; right: 0; top: 0; bottom: 0; padding: 0 40px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 10px; text-align: center; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.6); }
.kc-rien b { font-family: var(--titre); font-weight: 400; font-size: 24px; color: var(--craie); }
.kc-rien.bas { top: 226px; }
.kc-rien.petit { position: static; padding: 30px 20px; font-size: 14px; }
.kc-bas { position: absolute; left: 0; right: 0; bottom: 0; height: 76px; padding: 0 28px; display: flex; align-items: center; gap: 16px; background: rgba(5,15,20,.5); border-top: 1px solid rgba(127,232,220,.14); }
.kc-maplace { flex: none; font-family: var(--titre); font-size: 32px; line-height: 1; }
.kc-maplace .o { font-size: 18px; }
.kc-sur { flex: none; margin-left: -8px; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.5); white-space: nowrap; }
.kc-pas { flex: none; font-family: var(--titre); font-size: 22px; line-height: 1; }
.kc-detail { flex: none; font-size: 15px; font-weight: 600; color: rgba(244,247,243,.7); white-space: nowrap; }
.kc-conseil { min-width: 0; font-size: 15px; font-weight: 700; color: var(--lagon); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.kc-actions { flex: none; margin-left: auto; display: flex; align-items: center; gap: 12px; }
.kc-actions .bplat { height: 48px; padding: 0 18px; border-radius: 15px; font-size: 15px; }
.kc-actions .b3d { height: 48px; padding: 0 24px; border-radius: 15px; font-size: 17px; box-shadow: 0 5px 0 var(--or-f), 0 12px 28px rgba(255,209,102,.22); }

.carte-modale.fiche { position: relative; width: 920px; padding: 0; gap: 0; overflow: hidden; }
.fi-scene { position: relative; height: 330px; overflow: hidden; display: flex; align-items: center; justify-content: center; }
.fi-scene .rayons { position: absolute; left: 50%; top: 50%; width: 900px; height: 900px; margin: -450px 0 0 -450px; }
.fi-scene img { position: relative; width: 600px; height: 300px; object-fit: contain; filter: drop-shadow(0 18px 22px rgba(0,0,0,.55)); }
.fi-x { position: absolute; right: 16px; top: 16px; }
.fi-corps { padding: 22px 30px 28px; display: flex; flex-direction: column; gap: 6px; }
.fi-qui { font-size: 12px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.fi-qui b { font-weight: 700; color: var(--lagon); }
.fi-arme { margin-top: 6px; font-size: 13px; font-weight: 700; letter-spacing: .12em; color: rgba(244,247,243,.55); }
.fi-nom { font-family: var(--titre); font-weight: 400; font-size: 40px; line-height: 1.05; }
.fiche kv-feu.fi-nom { align-self: flex-start; font-size: 40px; }
.fiche .chips { margin-top: 10px; }
.fi-bas { margin-top: 20px; display: flex; align-items: center; gap: 24px; }
.fi-cote { display: flex; flex-direction: column; gap: 2px; }
.fi-cote span, .fi-or span { font-size: 11px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.5); }
.fi-cote b { font-family: var(--titre); font-weight: 400; font-size: 30px; line-height: 1.1; color: var(--or); }
.fi-cote small { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.55); }
.fi-or { margin-left: auto; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; text-align: right; }
.fi-or b { font-family: var(--titre); font-weight: 400; font-size: 22px; }
.fi-bas .b3d { flex: none; height: 54px; padding: 0 22px; border-radius: 16px; font-size: 17px; }


.borne-bandeau { position: absolute; left: 32px; right: 32px; top: 20px; height: 56px; padding: 0 20px; border-radius: 16px; display: flex; align-items: center; gap: 14px; color: var(--or); background: rgba(255,209,102,.1); border: 2px solid rgba(255,209,102,.45); animation: kv-entre .3s ease-out both; }
.borne-bandeau.liste { top: 18px; }
.vue.net .borne-bandeau { animation: none; }
.borne-bandeau svg { flex: none; }
.borne-bandeau .t { font-size: 18px; font-weight: 600; color: var(--craie); }
.borne-autour { margin-left: auto; font-size: 16px; font-weight: 700; color: var(--lagon); white-space: nowrap; }
.borne-visuel { position: absolute; left: 32px; top: 96px; width: 500px; height: 596px; border-radius: 24px; overflow: hidden; }
.borne-visuel .ombre { position: absolute; left: 100px; top: 470px; width: 300px; height: 40px; border-radius: 50%; background: radial-gradient(closest-side, rgba(0,0,0,.55), transparent); }
.borne-visuel .boite { position: absolute; left: 30px; top: 66px; width: 440px; height: 440px; object-fit: contain; object-position: bottom; will-change: transform; animation: kv-pose .7s cubic-bezier(.2,1.4,.4,1) both; }
.vue.net .borne-visuel .boite { animation: none; }
.vue .borne-visuel.reveil .boite { animation: kv-flotte 1.8s ease-in-out 1; }
.vue .borne-visuel.eclate .boite { animation: kv-eclate .62s cubic-bezier(.3,.6,.3,1) both; }
.borne-droite { position: absolute; left: 564px; right: 32px; top: 96px; height: 596px; display: flex; flex-direction: column; }
.borne-droite .nom-c { font-family: var(--titre); font-weight: 400; font-size: 44px; line-height: 1; }
.borne-droite .prix-c { margin-top: 8px; font-size: 17px; font-weight: 600; color: rgba(244,247,243,.65); }
.borne-myths { margin-top: 20px; display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 12px; }
.borne-myths.seul { grid-template-columns: minmax(0, 1fr); }
.borne-myth { height: 108px; padding: 0 16px; border-radius: 16px; display: flex; align-items: center; gap: 14px; background: radial-gradient(90% 90% at 25% 120%, rgba(255,209,102,.36), transparent 70%), #12313B; border: 2px solid rgba(255,209,102,.5); }
.borne-myth img { flex: none; width: 150px; height: 80px; object-fit: contain; }
.borne-myth > span { min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.borne-myth .k { font-family: var(--titre); font-size: 14px; letter-spacing: .1em; color: var(--or); }
.borne-myth .n { font-size: 16px; font-weight: 700; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.borne-myth .r { font-size: 14px; font-weight: 600; color: rgba(244,247,243,.58); }

.borne-contenu { margin-top: 12px; display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 8px; }
.borne-contenu span { height: 66px; border-radius: 12px; display: flex; align-items: center; justify-content: center; border: 2px solid; }
.borne-contenu img { width: 100px; height: 54px; object-fit: contain; }
.borne-bas { margin-top: auto; display: flex; align-items: center; gap: 14px; }
.segments.borne-x { flex: none; border-radius: 16px; background: rgba(5,15,20,.45); }
.segments.borne-x button { width: 60px; height: 60px; border-radius: 12px; font-size: 20px; color: rgba(244,247,243,.65); }
.segments.borne-x button.on { color: #06302E; background: linear-gradient(180deg, #8FF0E5, var(--turq)); }
.b3d.ecran { flex: 1; height: 72px; border-radius: 20px; flex-direction: column; gap: 2px; box-shadow: 0 6px 0 var(--or-f), 0 16px 36px rgba(255,209,102,.26); }
.b3d.ecran b { font-family: var(--titre); font-weight: 400; font-size: 24px; letter-spacing: .03em; line-height: 1; }
.b3d.ecran small { font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; color: rgba(58,38,0,.72); }
.b3d.ecran:disabled { cursor: default; opacity: .75; transform: none; }
.borne-ici { margin-top: 12px; align-self: flex-end; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.55); transition: color .15s; }
.borne-ici:hover { color: var(--craie); }


.carte-modale.net { animation: none; }
.carte-modale.large { width: 620px; padding: 32px; border-radius: 28px; gap: 20px; background: linear-gradient(180deg, #17404C, #0F2A33 200px); }
.large .offre { gap: 20px; }
.large .o-tete .vign { flex: none; width: 80px; height: 80px; border-radius: 20px; display: grid; place-items: center; }
.large .o-tete .vign img { width: 80px; height: 80px; object-fit: contain; }
.large .o-tete .k { font-size: 13px; font-weight: 700; letter-spacing: .14em; color: rgba(244,247,243,.55); }
.large .o-tete b { font-size: 30px; }
.large .o-sous { font-size: 13px; color: rgba(244,247,243,.6); }
.large .premier { margin-top: 0; }
.large .o-packs { gap: 8px; }
.large .o-pack { height: 96px; padding: 0 4px; justify-content: center; gap: 4px; background: #12313B; border: 2px solid rgba(127,232,220,.12); }
.large .o-pack b { font-size: 28px; }
.large .o-pack > span { font-size: 13px; font-weight: 600; color: rgba(244,247,243,.6); }
.large .o-pack u { margin-top: 0; font-size: 16px; color: var(--or); }
.large .o-pack.on { border-color: var(--turq); background: linear-gradient(180deg, rgba(34,201,190,.18), rgba(34,201,190,.05)), #12313B; }
.large .o-pack s { top: -11px; bottom: auto; height: 22px; padding: 0 10px; border-radius: 11px; display: flex; align-items: center; font-size: 12px; color: #06302E; background: var(--turq); }
.large .o-payer { margin-top: 0; height: 84px; border-radius: 20px; }
.large .o-dollars { height: 52px; padding: 0 18px; border-radius: 16px; border: 2px solid rgba(255,209,102,.2); background: rgba(5,15,20,.3); }
.large .o-dollars > span { font-size: 15px; font-weight: 600; color: var(--craie); }
.large .o-bas { align-items: center; padding-top: 12px; border-top: 1px solid rgba(127,232,220,.1); }
.large .o-bas > span:first-child { font-size: 12px; font-weight: 600; color: rgba(244,247,243,.42); }
.large .o-bas .liens { display: flex; gap: 18px; }
.large .o-bas button { font-size: 14px; }


.uc { display: flex; flex-direction: column; gap: 10px; }
.uc .majeur { margin-top: 0; }
.b3d.maintenir { flex-direction: column; gap: 4px; }
.maintenir .remplir { position: absolute; left: 0; top: 0; bottom: 0; width: 100%; background: rgba(255,255,255,.4); border-right: 3px solid rgba(255,255,255,.95); transform: translateX(-101%); transition: transform .3s ease-out; will-change: transform; pointer-events: none; }
.maintenir.tient .remplir { transform: none; transition: transform 1s linear; }
.maintenir.envoye .remplir { transform: none; transition: none; border-right-color: transparent; }
.maintenir b { position: relative; font-family: var(--titre); font-weight: 400; font-size: 24px; letter-spacing: .03em; line-height: 1; }
.maintenir .carte-l { position: relative; display: flex; align-items: center; gap: 8px; font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; color: rgba(58,38,0,.78); white-space: nowrap; }
.maintenir .carte-l svg { flex: none; }
.maintenir .fondateur { height: 20px; padding: 0 7px; border-radius: 6px; display: flex; align-items: center; font-size: 11px; font-weight: 700; color: var(--or); background: #3A2600; }
.b3d.maintenir:disabled { cursor: default; transform: none; }
.achat .uc { margin-top: 10px; gap: 8px; }
.achat .maintenir.payer { margin-top: 0; height: 64px; }
.achat .maintenir b { font-size: 20px; }
.achat .maintenir .carte-l { font-size: 12px; }
.uc-ligne { display: flex; align-items: center; justify-content: space-between; gap: 12px; }
.uc-ligne > span:first-child { min-width: 0; font-size: 13px; font-weight: 600; color: rgba(244,247,243,.5); }
.uc-ligne .faux, .uc-astuce.faux { color: var(--alerte); }
.uc-ligne .liens { flex: none; display: flex; gap: 18px; }
.uc-ligne .liens button { font-size: 14px; font-weight: 700; color: rgba(244,247,243,.55); transition: color .15s; }
.uc-ligne .liens button:hover { color: var(--craie); }
.uc-ligne .liens button.autre { color: var(--lagon); }
.uc-astuce { font-size: 13px; font-weight: 600; line-height: 1.35; text-align: center; color: rgba(244,247,243,.5); }
.achat .note.uc-astuce { flex: none; margin-top: 8px; font-size: 12px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.achat .payer, .achat .uc, .achat .majeur { flex: none; }
.uc-oublier { display: flex; flex-direction: column; gap: 12px; padding: 16px; border-radius: 18px; background: rgba(5,15,20,.4); border: 1px solid rgba(244,247,243,.1); }
.uc-oublier > span { font-size: 15px; font-weight: 600; line-height: 1.35; text-align: center; color: rgba(244,247,243,.8); }
.uc-oublier .rangee-m .bplat, .uc-oublier .rangee-m .b3d { height: 48px; }
.achat .uc-oublier { margin-top: 12px; }


.carte-modale.paye { width: 620px; padding: 40px 32px 28px; border-radius: 28px; gap: 0; align-items: center; text-align: center; background: radial-gradient(70% 50% at 50% 0%, rgba(34,201,190,.2), transparent), linear-gradient(180deg, #17404C, #0F2A33 220px); border-color: rgba(127,232,220,.28); }
.paye-ok { width: 88px; height: 88px; border-radius: 50%; display: grid; place-items: center; color: #06302E; background: linear-gradient(180deg, #A2F5EB, var(--turq)); box-shadow: 0 7px 0 var(--turq-f), 0 0 44px rgba(34,201,190,.45); animation: kv-pop .5s cubic-bezier(.2,1.4,.4,1) .08s both; }
.paye-ok.valider { color: #3A2600; background: linear-gradient(180deg, #FFE7A6, var(--or) 60%, #EBAF35); box-shadow: 0 7px 0 var(--or-f), 0 0 44px rgba(255,209,102,.35); }
.carte-modale.net .paye-ok, .carte-modale.net + .paye-pil { animation: none; }
.paye-t { margin-top: 24px; font-family: var(--titre); font-weight: 400; font-size: 40px; line-height: 1; }
.paye-l1 { margin-top: 12px; font-size: 20px; font-weight: 600; color: rgba(244,247,243,.85); }
.paye-l1 b { font-family: var(--titre); font-weight: 400; }
.paye-l2 { margin-top: 6px; font-size: 14px; font-weight: 600; color: rgba(244,247,243,.5); }
.b3d.paye-ouvrir { margin-top: 28px; width: 100%; height: 80px; border-radius: 20px; flex-direction: column; gap: 2px; }
.paye-ouvrir b { font-family: var(--titre); font-weight: 400; font-size: 26px; letter-spacing: .04em; line-height: 1; }
.paye-ouvrir small { font-family: var(--texte); font-size: 14px; font-weight: 700; letter-spacing: 0; color: rgba(58,38,0,.72); }
.b3d.paye-ouvrir:disabled { cursor: default; opacity: .7; transform: none; }
.paye-fermer { margin-top: 16px; font-size: 14px; font-weight: 700; color: rgba(244,247,243,.6); }
.paye-fermer:hover { color: var(--craie); }
.paye-compris { margin-top: 28px; width: 260px; height: 56px; border-radius: 16px; font-size: 15px; }

.paye-pil { position: absolute; z-index: 1; height: 44px; padding: 0 8px 0 12px; border-radius: 14px; display: flex; align-items: center; gap: 8px; font-family: var(--titre); font-size: 17px; color: var(--lagon); background: #0B1D24; border: 2px solid var(--lagon); box-shadow: 0 0 24px rgba(127,232,220,.4); animation: kv-surgit .35s cubic-bezier(.2,1.6,.4,1) .25s both; }
.paye-pil i { height: 24px; padding: 0 8px; border-radius: 8px; display: flex; align-items: center; font-style: normal; font-size: 14px; color: #06302E; background: var(--turq); }


body.spect #scene { width: 2400px; height: 280px; }
body.spect #voile, body.spect #fete, body.spect #lueurFen, body.spect #modale, body.spect #toast, body.spect header { display: none; }
body.spect #fen { left: 0; top: 0; width: 2400px; height: 280px; border-radius: 16px; animation: none; will-change: auto; box-shadow: none;
	border: 2px solid rgba(127,232,220,.18); background: linear-gradient(180deg, #153B46 0%, #0F2A33 55%, #0B222A 100%); }
body.spect #fen::after { border-radius: 16px; border-width: 2px; }
body.spect #fondFen { width: 2400px; height: 280px; background: radial-gradient(45% 120% at 42% 50%, #4A3608 0%, #1A1E10 55%, #0A1F26 100%); }
body.spect #eclair { left: 0; top: 0; width: 2400px; height: 280px; border-radius: 16px; }
body.spect #vue { top: 0; }
body.spect .vue, body.spect .ouverture { width: 2400px; height: 280px; }


body.spect .ouverture .tete { left: 30px; right: auto; top: 0; width: 510px; height: 280px; gap: 22px; }
body.spect .ouverture .vign { width: 188px; height: 164px; border-radius: 26px; }
body.spect .ouverture .vign img { width: 180px; height: 154px; }
body.spect .tete .col { min-width: 0; display: flex; flex-direction: column; gap: 9px; }
body.spect .tete .qui { font-size: 21px; font-weight: 700; letter-spacing: .12em; color: var(--lagon); text-transform: uppercase; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
body.spect .ouverture .tete b { font-size: 46px; white-space: nowrap; }
body.spect .ouverture .tete .sous { font-size: 21px; }
body.spect .ouverture.fin .tete { opacity: 1; }
body.spect .ouverture.or.fin .tete .sous { opacity: 1; }


body.spect .bande { left: 560px; right: auto; width: 1400px; top: 0; height: 280px; border: 0; border-left: 2px solid rgba(127,232,220,.1); border-right: 2px solid rgba(127,232,220,.1); }
body.spect .bande .aiguille { top: 0; height: 280px; }
body.spect .bande .pointe.h { top: 0; }
body.spect .bande .pointe.b { bottom: 0; }


body.spect .gros { left: 1986px; right: 26px; top: 20px; }
body.spect .gros .etiquette { font-size: 15px; letter-spacing: .14em; }
body.spect .gros .rang { margin-top: 12px; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 10px; }
body.spect .gros .tuile { height: 106px; padding: 8px 10px 12px; }
body.spect .gros .tuile img { height: 56px; }
body.spect .gros .tuile:nth-child(n+5) { display: none; }
body.spect .annonce-or { left: 1986px; right: 26px; top: 0; height: 280px; gap: 14px; }
body.spect .annonce-or span { font-size: 17px; }
body.spect .annonce-or b { font-size: 31px; }
body.spect .ouverture.or .gros { opacity: 0; }


body.spect .rv { width: 2400px; height: 280px; }
body.spect .rv .rayons { left: 560px; top: -310px; }
body.spect .rv .halo { left: 610px; top: -100px; width: 800px; height: 480px; }
body.spect .rv .ombre-a { left: 780px; width: 460px; }
body.spect .rv-chip { left: 1290px; right: auto; top: 46px; justify-content: flex-start; }
body.spect .rv-txt { left: 1290px; right: auto; top: 96px; align-items: flex-start; }
body.spect .rv-txt .arme { font-size: 18px; }
body.spect .rv-txt .nom { font-size: 62px; }
body.spect .rv-txt .nom.M { font-size: 70px; }
body.spect .rv-txt .chips { margin-top: 18px; justify-content: flex-start; }
body.spect .rv .actions { display: none; }


body.spect .bandes { right: auto; width: 1400px; transform-origin: 0 0; }

body.spect .bandes.deux { width: 2834px; display: grid; grid-template-columns: 1400px 1400px; grid-template-rows: repeat(3, 104px); grid-auto-flow: column; column-gap: 34px; row-gap: 14px; }
body.spect .bandes.deux .voie { margin: 0; }
body.spect .ouverture.cinq .tete { left: 22px; width: 372px; gap: 14px; }
body.spect .ouverture.cinq .vign { width: 128px; height: 112px; border-radius: 20px; }
body.spect .ouverture.cinq .vign img { width: 122px; height: 104px; }
body.spect .ouverture.cinq .tete b { font-size: 36px; }
body.spect .ouverture.cinq .annonce-or { left: 22px; right: auto; width: 372px; }
body.spect .ouverture.cinq.or .tete { opacity: 0; }
body.spect .dix { right: auto; top: 14px; gap: 14px; }
body.spect .dix.grand .lot { height: 252px; }
body.spect .dix.grand .lot .face img { height: 136px; }
body.spect .ouverture > .comptes { position: absolute; left: 1986px; right: 26px; top: 0; height: 280px; margin: 0; display: flex; flex-direction: column; justify-content: center; align-items: flex-start; gap: 10px; font-size: 19px; }
body.spect .ouverture > .comptes span { height: 46px; padding: 0 16px; border-radius: 12px; }


.spect-repos .sp-appel { position: absolute; left: 30px; top: 0; width: 640px; height: 280px; display: flex; align-items: center; gap: 22px; }
.spect-repos .vign { flex: none; width: 188px; height: 164px; border-radius: 26px; display: grid; place-items: center; background: radial-gradient(closest-side, rgba(255,209,102,.3), transparent), rgba(5,15,20,.35); }
.spect-repos .vign img { width: 180px; height: 154px; object-fit: contain; }
.spect-repos .col { min-width: 0; display: flex; flex-direction: column; gap: 10px; }
.spect-repos .qui { font-size: 20px; font-weight: 700; letter-spacing: .14em; color: var(--lagon); white-space: nowrap; }
.spect-repos b { font-family: var(--titre); font-weight: 400; font-size: 42px; line-height: 1; color: var(--or-c); text-shadow: 0 3px 0 #5C4100; white-space: nowrap; }
.spect-repos .sous { font-size: 21px; font-weight: 600; color: rgba(244,247,243,.72); white-space: nowrap; }
.spect-repos .sp-fil { position: absolute; left: 780px; right: 30px; top: 22px; bottom: 22px; display: flex; flex-direction: column; }
.spect-repos .sp-fil .etiquette { font-size: 16px; font-weight: 700; letter-spacing: .2em; color: rgba(244,247,243,.5); }
.spect-repos .sp-fil .rang { margin-top: 12px; flex: 1; min-height: 0; display: grid; grid-template-columns: repeat(5, minmax(0, 1fr)); gap: 14px; }
.spect-repos .tuile { height: auto; padding: 10px 14px 14px; border-radius: 18px; }
.spect-repos .tuile img { flex: none; height: 116px; }
.spect-repos .tuile .a { font-size: 13px; }
.spect-repos .tuile .s { font-size: 21px; }
.spect-repos .tuile .q { margin-top: 3px; font-size: 16px; font-weight: 600; color: var(--lagon); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
.spect-repos .sp-rien { grid-column: 1 / -1; display: flex; align-items: center; justify-content: center; gap: 16px; font-family: var(--titre); font-size: 30px; color: rgba(244,247,243,.6); border: 2px dashed rgba(127,232,220,.2); border-radius: 18px; }
.spect-repos .sp-file { position: absolute; right: 30px; top: 16px; display: flex; align-items: center; gap: 10px; font-size: 15px; font-weight: 700; letter-spacing: .08em; color: rgba(244,247,243,.55); }
.spect-repos .sp-file b { height: 28px; padding: 0 10px; border-radius: 8px; display: flex; align-items: center; color: var(--or-c); background: rgba(255,209,102,.12); letter-spacing: 0; }


kv-feu { position: relative; display: inline-block; font-family: var(--titre); font-weight: 400; font-style: normal; line-height: 1; letter-spacing: 0; white-space: nowrap; text-shadow: none; }
kv-feu kv-o, kv-feu kv-t { display: block; padding: .05em .03em .16em; margin: -.05em -.03em -.16em; }
kv-feu kv-o { position: absolute; left: 0; top: .065em; color: #4A0C05; }
kv-feu kv-t { position: relative; color: #FF8A1F; background: linear-gradient(180deg, #FFF0B4 10%, #FFC53D 36%, #FF7A1F 62%, #EE2B1E 90%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; }
.rubis { flex: none; display: inline-block; }
.feu { display: block; position: absolute; background: center bottom / contain no-repeat; transform-origin: 50% 100%; will-change: transform; pointer-events: none; }


.avec-evt .direct { right: 404px; }
.hero-evt { position: absolute; left: 32px; right: 32px; top: 88px; height: 248px; border-radius: 22px; cursor: pointer; animation: kv-monte .45s cubic-bezier(.2,1.2,.4,1) both; }
.vue.net .hero-evt { animation: none; }
.hero-evt .fond { position: absolute; left: 0; top: 0; right: 0; bottom: 0; border-radius: 22px; overflow: hidden; border: 1px solid rgba(255,122,31,.5);
	background: radial-gradient(40% 120% at 85% 70%, rgba(255,106,31,.5), transparent 70%), radial-gradient(36% 90% at 16% 118%, rgba(255,90,31,.2), transparent 70%), linear-gradient(90deg, #171112 0%, #1D1010 50%, #3A130A 100%);
	transition: border-color .22s ease; }
.hero-evt:hover .fond { border-color: rgba(255,210,63,.85); }
.hero-evt .feu { left: 852px; bottom: -6px; width: 600px; height: 330px; }
.hero-evt .boite { position: absolute; right: 2px; bottom: -6px; width: 380px; height: 346px; object-fit: contain; object-position: 50% 100%; transform: translateZ(0); transition: transform .35s cubic-bezier(.2,1.4,.4,1); pointer-events: none; }
.hero-evt:hover .boite { transform: translateY(-6px) scale(1.03) translateZ(0); }
.hero-evt.reveil .boite { animation: kv-flotte-lent 1.8s ease-in-out 1; }
.hero-evt.reveil .feu { animation: kv-flamme 1.7s ease-in-out 1; }
.hero-evt .gauche { position: absolute; left: 32px; top: 0; bottom: 0; width: 600px; display: flex; flex-direction: column; justify-content: center; align-items: flex-start; }
.tag-evt { flex: none; height: 28px; padding: 0 12px; border-radius: 9px; display: inline-flex; align-items: center; gap: 6px; font-size: 12px; font-weight: 700; letter-spacing: .16em; white-space: nowrap; color: rgba(244,247,243,.72); background: #0B0A0B; border: 1px solid rgba(255,210,63,.5); }
.tag-evt b { font-weight: 700; color: #FFD23F; }
.titre-evt { margin-top: 8px; font-size: 92px; }
.ligne-s { margin-top: 12px; height: 28px; display: flex; align-items: center; gap: 10px; font-size: 16px; white-space: nowrap; }
.ligne-s .palier-chip { height: 26px; padding: 0 11px; border-radius: 8px; gap: 6px; font-size: 12px; }
.ligne-s b { font-weight: 700; color: var(--craie); }
.ligne-s em { font-style: normal; font-weight: 700; color: #FF8A7A; }
.serie-evt { margin-top: 12px; height: 22px; display: flex; align-items: center; gap: 12px; font-size: 14px; font-weight: 600; white-space: nowrap; color: rgba(244,247,243,.72); }
.pierres { flex: none; display: flex; gap: 3px; }
.pierres i { width: 19px; height: 19px; display: grid; place-items: center; }
.pierres i.pris::before { content: ''; width: 8px; height: 8px; transform: rotate(45deg); border-radius: 2px; border: 1.5px solid rgba(255,110,96,.42); }
.serie-evt .t b { font-weight: 700; color: var(--craie); }
.serie-evt .t em { margin-left: 10px; font-style: normal; color: rgba(244,247,243,.5); }
.hero-evt .milieu { position: absolute; left: 652px; top: 0; bottom: 0; width: 300px; display: flex; flex-direction: column; justify-content: center; gap: 10px; }
.hero-evt .milieu .k { font-size: 12px; font-weight: 700; letter-spacing: .16em; text-align: center; white-space: nowrap; color: #FFC78A; }
.rebours { display: flex; justify-content: center; gap: 6px; }
.rebours .u { width: 66px; height: 62px; border-radius: 12px; display: flex; flex-direction: column; align-items: center; justify-content: center; background: rgba(9,7,7,.78); border: 1px solid rgba(255,140,60,.38); }
.rebours .u b { font-family: var(--titre); font-weight: 400; font-size: 30px; line-height: 1; color: #FFEBC8; }
.rebours .u i { margin-top: 3px; font-style: normal; font-size: 10px; font-weight: 700; letter-spacing: .12em; color: rgba(255,200,140,.72); }
.rebours .u.s b { color: #FF9A4C; }
.hero-evt .milieu .b3d { flex: none; height: 56px; border-radius: 16px; font-size: 20px; flex-direction: row; }
.hero-evt .milieu .b3d small { margin-left: 2px; font-family: var(--texte); font-size: 13px; font-weight: 700; letter-spacing: 0; opacity: .72; }
.b3d.sombre { color: #FFD9A8; background: linear-gradient(180deg, #2A1A16, #1A0F0D); border: 1px solid rgba(255,170,90,.5); box-shadow: 0 6px 0 #0A0606, 0 16px 30px rgba(0,0,0,.35); font-size: 17px; }
.hero-evt:hover .b3d.sombre { background: linear-gradient(180deg, #3A221A, #22130F); }
.hero-evt .fini { text-align: center; font-size: 15px; font-weight: 600; line-height: 1.3; color: rgba(244,247,243,.66); }
.lien-evt { align-self: center; display: flex; align-items: center; gap: 6px; font-size: 13px; font-weight: 700; color: var(--or); transition: color .15s; }
.lien-evt:hover { color: var(--or-c); }
.lien-evt.k { color: var(--lagon); }
.lien-evt.k:hover { color: #B8F8F0; }
.lien-evt .kristal { margin-right: 0; }
.hero-evt .verrou-c { position: absolute; right: 150px; top: 112p]==]

