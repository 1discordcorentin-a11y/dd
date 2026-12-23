-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/55-ecrans-web-003.lua
KAVEN=KAVEN or {}
KAVEN.EcransWeb=KAVEN.EcransWeb or {}
KAVEN.EcransWeb[3]=[====[


.grand{border-radius:40px;box-shadow:0 0 0 6px var(--encre),0 12px 0 6px var(--encre)}
.grand .embleme{left:-30px;top:-36px;width:176px;height:176px}
.grand .ruban{height:112px;border-radius:28px}
.grand .ruban .titre{left:170px;right:300px;top:13px;font-size:56px;line-height:60px}
.grand .ruban .sous{left:173px;right:300px;top:72px;font-size:24px;line-height:28px}
.grand .info{position:absolute;right:20px;top:0;bottom:0;display:flex;flex-direction:column;align-items:flex-end;justify-content:center;gap:9px}
.grand .direct{display:flex;align-items:center;gap:10px;padding:6px 16px 6px 13px;border-radius:999px;background:var(--encre);font-weight:700;font-size:18px;letter-spacing:.16em;color:var(--lagon)}
.grand .direct i{width:12px;height:12px;border-radius:50%;background:var(--turq);box-shadow:0 0 0 3px rgba(34,201,190,.3),0 0 12px rgba(34,201,190,.9)}
.grand .quoi{font-weight:700;font-size:18px;letter-spacing:.14em;color:rgba(15,42,51,.88);white-space:nowrap}

.grand .podium{position:absolute;left:18px;top:152px;width:588px;display:flex;flex-direction:column;gap:12px}
.grand .pod{display:flex;align-items:center;height:150px;padding:0 24px 0 12px;border-radius:26px;border:3px solid rgba(127,232,220,.12);background:rgba(8,24,32,.42)}
.grand .pod .medaille{width:116px;height:116px;margin-right:16px}
.grand .pod .haut{display:flex;align-items:center;gap:12px;min-width:0}
.grand .pod .nom{flex:0 1 auto;font-weight:700;font-size:39px;line-height:46px}
.grand .pod .val{font-size:44px;line-height:52px;margin-top:2px}
.grand .reste{position:absolute;left:624px;right:18px;top:152px;display:flex;flex-direction:column;gap:9px}
.grand .ligne{display:flex;align-items:center;height:60px;padding:0 22px 0 4px;border-radius:18px;background:rgba(8,24,32,.42);border:2px solid rgba(127,232,220,.10)}
.grand .ligne .rang{width:64px;font-size:30px}
.grand .ligne .nom{flex:1;font-weight:600;font-size:29px;line-height:36px}
.grand .ligne .val{font-size:31px;margin-left:14px}
.grand .libre{display:flex;align-items:center;justify-content:center;border-radius:18px;border:2px dashed rgba(127,232,220,.28);color:rgba(127,232,220,.75);font-weight:700;letter-spacing:.06em}
.grand .reste .libre{height:60px;font-size:22px}
.grand .podium .libre{height:150px;border-radius:26px;font-size:28px}

.tend{flex:none;font-weight:700;font-size:22px;letter-spacing:.02em;margin-left:10px}
.tend.monte{color:var(--lagon)}
.tend.descend{color:var(--saumon)}
.tend.neuf{color:var(--or)}

.xp{height:10px;border-radius:9px;background:rgba(15,42,51,.85);margin-top:8px;overflow:hidden;box-shadow:inset 0 2px 3px rgba(0,0,0,.35);width:92%}
.xp i{display:block;height:100%;border-radius:9px;background:linear-gradient(90deg,#8CC8FF,#4EA8F0)}

.mods{flex:none;display:flex;align-items:center;gap:6px}
.mods .ic{flex:none;border-radius:12px;background:radial-gradient(circle at 50% 40%,rgba(183,140,242,.26),rgba(8,24,32,.55));border:2px solid rgba(183,140,242,.28);display:grid;place-items:center;overflow:hidden}
.mods .ic img{width:118%;height:118%;object-fit:contain}
.mods .plus{flex:none;height:34px;padding:0 10px;border-radius:10px;background:rgba(183,140,242,.22);color:var(--violet-c);font-weight:700;font-size:19px;display:grid;place-items:center}
.vipg .pod .bloc{gap:10px}
.vipg .pod .haut{justify-content:space-between}
.vipg .pod .pal{gap:8px}.vipg .pod .pal img{width:44px;height:44px}.vipg .pod .pal span{font-size:24px}
.vipg .pod .mods .ic{width:52px;height:52px}
.vipg .reste{gap:14px}
.vipg .ligne{height:108px;padding-right:18px}
.vipg .ligne .bloc{gap:4px}
.vipg .ligne .pal{gap:6px}.vipg .ligne .pal img{width:32px;height:32px}.vipg .ligne .pal span{font-size:19px}
.vipg .ligne .mods{margin-left:12px}
.vipg .ligne .mods .ic{width:46px;height:46px}
.vipg .reste .libre{height:108px}

.grand .toi{position:absolute;left:18px;right:18px;bottom:18px;height:94px;border-radius:24px;background:rgba(8,24,32,.62);border:2px solid rgba(127,232,220,.25);display:flex;align-items:center;gap:22px;padding:0 28px 0 26px}
.grand .toi .r{flex:none;font-family:'Titan One';font-size:52px;line-height:1;color:var(--craie)}
.grand .toi .r sup{font-size:.5em;vertical-align:top;position:relative;top:4px}
.grand .toi .col{flex:1;min-width:0;display:flex;flex-direction:column;gap:3px}
.grand .toi .lab{font-weight:700;font-size:17px;letter-spacing:.18em;color:var(--lagon)}
.grand .toi .txt{font-weight:600;font-size:27px;line-height:32px;color:rgba(244,247,243,.92);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.grand .toi .val{font-size:40px}
.grand .toi .pal{gap:10px}.grand .toi .pal img{width:52px;height:52px}.grand .toi .pal span{font-size:30px}
.grand .toi .cta{font-size:26px;padding:10px 24px}
.grand .vide{left:60px;right:60px;top:196px}
.grand .vide .fort{font-size:50px;line-height:56px}
.grand .vide p{margin:18px auto 0;max-width:820px;font-size:28px;line-height:37px}
.grand .vide .icones{display:flex;justify-content:center;gap:16px;margin-top:30px}
.grand .vide .icones div{width:104px;height:104px;border-radius:24px;background:radial-gradient(circle at 50% 40%,rgba(183,140,242,.28),rgba(8,24,32,.55));border:2px solid rgba(183,140,242,.35);display:grid;place-items:center;overflow:hidden}
.grand .vide .icones img{width:112%;height:112%;object-fit:contain}
.grand .vide .cta{margin-top:34px;font-size:30px;padding:12px 30px}


.lois .av{position:relative;flex:none;border-radius:50%;background:#16404b;border:4px solid var(--encre);box-shadow:0 0 0 3px var(--or)}
.lois .av img{width:100%;height:100%;border-radius:50%;display:block;object-fit:cover}
.lois .av .ini{position:absolute;left:0;top:0;right:0;bottom:0;display:grid;place-items:center;font-family:'Titan One';color:var(--craie)}
.lois .maire{position:absolute;border-radius:24px;background:rgba(8,24,32,.45);border:2px solid rgba(127,232,220,.14);display:flex;align-items:center}
.lois .maire .qui{flex:1;min-width:0}
.lois .maire .lab{font-weight:700;letter-spacing:.16em;color:var(--or)}
.lois .maire .n{font-family:'Titan One';white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.lois .maire .dep{font-weight:600;color:rgba(244,247,243,.75)}
.regime{flex:none;font-family:'Titan One';border-radius:999px;border:3px solid var(--encre);box-shadow:0 4px 0 var(--encre);color:var(--encre)}
.regime.demo{background:linear-gradient(135deg,#9BF2E6,#22C9BE)}
.regime.dicta{background:linear-gradient(135deg,#FFB3A6,#F06A5A);color:#2a0c08}
.regime.aucun{background:linear-gradient(135deg,#E3EEF4,#9FB6C4)}
.lois .corps{position:absolute;overflow:hidden;--fs:30px;--lh:38px;--pad:12px;--gap:10px;display:flex;flex-direction:column;justify-content:center}
.lois .corps ol{width:100%}
.lois ol{list-style:none;margin:0;padding:0;display:grid;gap:var(--gap)}
.lois ol.deux{grid-template-columns:1fr 1fr}
.lois li{display:flex;align-items:flex-start;gap:calc(var(--fs) * .5);padding:var(--pad) calc(var(--pad) * 1.3);border-radius:18px;background:rgba(8,24,32,.4);border:2px solid rgba(127,232,220,.08)}
.lois li .num{flex:none;width:var(--lh);height:var(--lh);border-radius:12px;display:grid;place-items:center;font-family:'Titan One';font-size:calc(var(--fs) * .82);color:var(--encre);background:linear-gradient(145deg,#FFE9A8,#FFD166 60%,#EDB23E);border:2px solid var(--encre)}
.lois li .t{flex:1;min-width:0;font-weight:500;font-size:var(--fs);line-height:var(--lh);overflow-wrap:anywhere}
.lois li.neuve{border-color:rgba(255,209,102,.6);background:rgba(255,209,102,.10)}
.lois li.encore{grid-column:1 / -1;justify-content:center;font-weight:700;font-size:calc(var(--fs) * .78);line-height:var(--lh);color:var(--lagon);background:rgba(34,201,190,.12);border-color:rgba(127,232,220,.32)}
.lois .rien{text-align:center;font-family:'Titan One';color:rgba(244,247,243,.8)}


.mur.lois .embleme{left:-30px;top:-34px;width:168px;height:168px}
.mur.lois .ruban{height:112px}
.mur.lois .ruban .titre{left:160px;right:20px;top:22px;font-size:60px;line-height:64px}
.mur.lois .maire{left:18px;right:18px;top:146px;height:96px;padding:0 22px 0 14px;gap:18px}
.mur.lois .maire .av{width:70px;height:70px}
.mur.lois .maire .av .ini{font-size:30px}
.mur.lois .maire .lab{font-size:15px}
.mur.lois .maire .n{font-size:40px;line-height:46px}
.mur.lois .regime{font-size:22px;padding:9px 20px}
.mur.lois .corps{left:18px;right:18px;top:258px;bottom:18px}
.mur.lois .rien{font-size:40px}

.mur.lois.large .ruban{height:100px}
.mur.lois.large .ruban .titre{top:16px;font-size:58px;line-height:62px}
.mur.lois.large .maire{top:134px;bottom:18px;height:auto;right:auto;width:300px;flex-direction:column;justify-content:center;text-align:center;padding:14px 16px;gap:10px}
.mur.lois.large .maire .av{width:96px;height:96px}
.mur.lois.large .maire .av .ini{font-size:40px}
.mur.lois.large .maire .qui{flex:none;width:100%}
.mur.lois.large .maire .n{font-size:38px;line-height:44px}
.mur.lois.large .regime{font-size:22px;padding:8px 18px}
.mur.lois.large .corps{left:336px;top:134px}


.grand.lois .maire{left:18px;top:152px;bottom:18px;width:356px;flex-direction:column;justify-content:center;text-align:center;padding:24px 22px;gap:0}
.grand.lois .maire .av{width:128px;height:128px;margin-bottom:18px}
.grand.lois .maire .av .ini{font-size:52px}
.grand.lois .maire .qui{flex:none;width:100%}
.grand.lois .maire .lab{font-size:16px}
.grand.lois .maire .n{font-size:38px;line-height:44px;margin-top:4px}
.grand.lois .maire .dep{font-size:20px;margin-top:6px}
.grand.lois .regime{margin-top:20px;font-size:22px;padding:9px 22px}
.grand.lois .note{margin-top:28px;padding-top:22px;border-top:2px solid rgba(127,232,220,.14);font-weight:500;font-size:19px;line-height:27px;color:rgba(244,247,243,.78)}
.grand.lois .note b{color:var(--or);font-weight:700}
.grand.lois .corps{left:394px;right:18px;top:152px;bottom:18px}
.grand.lois .rien{font-size:40px}



.sk{position:relative;flex:none;border-radius:16px;overflow:hidden;display:grid;place-items:center;background:#12313B;border:2px solid rgba(255,255,255,.08)}
.sk .om{position:absolute;left:18%;right:18%;top:64%;height:16%;border-radius:50%;background:radial-gradient(closest-side,rgba(0,0,0,.42),transparent)}
.sk img{position:relative;width:90%;height:70%;object-fit:contain}
.sk .tr{position:absolute;left:0;right:0;bottom:0;height:6px}
.sk.M{background:linear-gradient(180deg,rgba(255,209,102,0) 25%,rgba(255,209,102,.34) 100%),radial-gradient(closest-side,rgba(255,226,154,.3),transparent),#2A2008;border-color:rgba(255,209,102,.62)}

.sk.S{background:linear-gradient(180deg,rgba(255,59,59,0) 20%,rgba(255,59,59,.4) 100%),radial-gradient(closest-side,rgba(255,150,130,.3),transparent),#2A0C0C;border-color:rgba(255,59,59,.75)}
.sk .coin{position:absolute;right:7%;top:6%;width:18%;height:auto;line-height:0}
.sk .coin svg{width:100%;height:auto;display:block}
.sk.plusn{background:rgba(8,24,32,.55);border:2px dashed rgba(127,232,220,.3);font-family:'Titan One';color:var(--lagon)}
.rangee{flex:1;min-width:0;display:flex;align-items:center;overflow:hidden}

.mur.skins .embleme{left:-38px;top:-44px;width:204px;height:204px}
.mur.skins .ruban{height:124px}
.mur.skins .ruban .titre{left:180px;right:250px;top:30px;font-size:62px;line-height:66px}
.mur.skins .info{position:absolute;right:22px;top:0;bottom:0;display:flex;align-items:center}
.mur.skins .direct{display:flex;align-items:center;gap:12px;padding:9px 20px 9px 16px;border-radius:999px;background:var(--encre);font-weight:700;font-size:24px;letter-spacing:.16em;color:var(--lagon)}
.mur.skins .direct i{width:15px;height:15px;border-radius:50%;background:var(--turq);box-shadow:0 0 0 4px rgba(34,201,190,.3),0 0 14px rgba(34,201,190,.9)}
.mur.skins .liste{position:absolute;left:18px;right:18px;top:162px;bottom:18px;display:flex;flex-direction:column;justify-content:space-between}
.mur.skins .ligne{flex:none;display:flex;align-items:center;gap:16px;height:142px;margin:0;padding:0 14px 0 8px;border-radius:26px;background:rgba(8,24,32,.42);border:2px solid rgba(127,232,220,.10)}
.mur.skins .ligne.p1{height:178px;border-width:3px}
.mur.skins .ligne.p2,.mur.skins .ligne.p3{height:154px;border-width:3px}
.mur.skins .medaille{width:118px;height:118px;margin:0 -2px 0 -2px}
.mur.skins .ligne.p1 .medaille{width:136px;height:136px}
.mur.skins .rang{width:114px;margin:0;font-size:58px}

.mur.skins .qui{flex:1;width:auto;min-width:0;display:flex;flex-direction:column;gap:16px}
.mur.skins .jetons{display:flex;align-items:center;gap:12px;min-width:0;overflow:hidden}
.mur.skins .jt{flex:none;height:54px;padding:0 20px 0 14px;border-radius:16px;display:flex;align-items:center;gap:10px;border:2px solid}
.mur.skins .jt svg{flex:none;width:30px;height:30px}
.mur.skins .jt i{flex:none;width:15px;height:15px;margin:0 6px;border-radius:3px;transform:rotate(45deg)}
.mur.skins .jt b{font-family:'Titan One';font-weight:400;font-size:34px;line-height:1}
.mur.skins .jt small{font-weight:700;font-size:25px}
.mur.skins .ligne.p1 .jt{height:60px}
.mur.skins .ved{flex:none;width:330px;height:122px;padding:4px 6px}
.mur.skins .ligne.p1 .ved{width:390px;height:160px}
.mur.skins .ligne.p2 .ved,.mur.skins .ligne.p3 .ved{width:350px;height:136px}
.mur.skins .ved img{display:block;width:100%;height:100%;object-fit:contain;filter:drop-shadow(0 8px 10px rgba(0,0,0,.5))}
.mur.skins .qui .nom{font-weight:700;font-size:40px;line-height:46px}
.mur.skins .ligne.p1 .qui .nom{font-size:48px;line-height:54px}
.mur.skins .qui .cpt{font-weight:600;font-size:23px;line-height:28px;color:rgba(244,247,243,.72);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.mur.skins .cpt b{font-weight:700}
.mur.skins .rangee{gap:12px}
.mur.skins .sk{width:150px;height:116px}
.mur.skins .ligne.p1 .sk{width:166px;height:142px;border-radius:18px}
.mur.skins .ligne.p2 .sk,.mur.skins .ligne.p3 .sk{width:154px;height:122px}
.mur.skins .sk.plusn{font-size:40px}
.mur.skins .vide{left:60px;right:60px;top:330px}
.mur.skins .vide .fort{font-size:58px;line-height:64px}
.mur.skins .vide p{margin:22px 0 0;font-size:34px;line-height:42px}


.grand.skins .ruban .titre{right:330px}
.grand.skins .liste{position:absolute;left:18px;right:18px;top:148px;display:flex;flex-direction:column;gap:6px}
.grand.skins .ligne{display:flex;align-items:center;gap:14px;height:54px;padding:0 12px 0 4px;border-radius:16px;background:rgba(8,24,32,.42);border:2px solid rgba(127,232,220,.10)}
.grand.skins .rang{width:56px;font-size:30px}
.grand.skins .ligne.p1 .rang{color:var(--or)}
.grand.skins .ligne.p2 .rang{color:#E3EEF4}
.grand.skins .ligne.p3 .rang{color:#EC9B5C}
.grand.skins .qui{flex:none;width:300px;min-width:0;display:flex;align-items:baseline;gap:10px}
.grand.skins .qui .nom{flex:0 1 auto;font-weight:700;font-size:27px;line-height:34px}
.grand.skins .qui .cpt{flex:none;font-weight:600;font-size:17px;color:rgba(244,247,243,.6);white-space:nowrap}
.grand.skins .rangee{gap:8px}
.grand.skins .sk{width:84px;height:44px;border-radius:10px;border-width:1.5px}
.grand.skins .sk .tr{height:4px}
.grand.skins .sk.plusn{font-size:22px}
.grand.skins .libre{height:54px;font-size:20px}
.grand.skins .toi .conseil{font-weight:700;font-size:24px;color:var(--or);white-space:nowrap}



.carte.statue{border-radius:26px;border-color:#FFE29A;background:radial-gradient(ellipse 30% 90% at 50% 70%,rgba(255,209,102,.22),rgba(255,209,102,0) 70%),linear-gradient(180deg,#17475250 0%,transparent 34%),linear-gradient(180deg,#123A45 0%,#0F2A33 42%,#0B222A 100%);
  box-shadow:0 0 0 5px var(--encre),0 10px 0 5px var(--encre)}
.carte.statue::after{display:none}
.statue .col{position:absolute;top:12px;bottom:12px}
.statue .gauche{left:12px;width:430px}
.statue .milieu{left:452px;width:400px}
.statue .droite{left:862px;right:12px}


.statue .titre-st{position:absolute;left:0;right:0;top:0;height:92px;border-radius:20px;border:3px solid var(--encre);box-shadow:0 5px 0 var(--encre);overflow:hidden;
  background:linear-gradient(145deg,#FFE9A8,#FFD166 60%,#EDB23E);text-align:center}
.statue .titre-st::before{content:"";position:absolute;left:-30px;top:-50px;width:200px;height:90px;background:rgba(255,255,255,.32);transform:rotate(-12deg);border-radius:50%}
.statue .titre-st .t{position:relative;margin:2px 10px 0;font-family:'Titan One';font-size:48px;line-height:58px;overflow:hidden;color:var(--craie);white-space:nowrap}
.statue .titre-st .s{position:relative;font-weight:700;font-size:19px;line-height:22px;letter-spacing:.16em;color:rgba(15,42,51,.88)}
.statue .halo{position:absolute;left:-60px;right:-60px;top:70px;bottom:-12px;
  background:repeating-conic-gradient(from 0deg at 50% 92%,rgba(255,226,154,.26) 0deg 4deg,rgba(255,226,154,0) 4deg 12deg);
  -webkit-mask-image:radial-gradient(ellipse 60% 85% at 50% 92%,#000 0,rgba(0,0,0,.5) 45%,transparent 75%)}
.statue .ici{position:absolute;left:0;right:0;bottom:6px;text-align:center}
.statue .ici .f{font-family:'Titan One';font-size:30px;line-height:34px;color:var(--or-c);text-shadow:0 3px 0 var(--encre)}
.statue .ici .p{font-weight:700;font-size:17px;letter-spacing:.14em;color:rgba(255,226,154,.8)}
.statue .ici .fl{font-family:'Titan One';font-size:34px;line-height:30px;color:var(--or)}


.statue .premier{position:absolute;left:0;right:0;top:0;height:218px;border-radius:22px;overflow:hidden;
  background:radial-gradient(circle at 86px 128px,rgba(255,226,154,.45) 0,rgba(255,209,102,.12) 90px,rgba(255,209,102,0) 200px),linear-gradient(180deg,#1B4954,#10303A 60%,#0C2730);
  border:3px solid #FFD166;box-shadow:0 0 0 4px var(--encre),0 0 30px rgba(255,209,102,.28)}
.statue .premier .rayons{position:absolute;left:-164px;top:-122px;width:500px;height:500px;
  background:repeating-conic-gradient(from 3deg,rgba(255,226,154,.22) 0deg 5deg,rgba(255,226,154,0) 5deg 15deg);
  -webkit-mask-image:radial-gradient(circle,#000 0,rgba(0,0,0,.5) 26%,transparent 56%)}
.statue .portrait{position:absolute;left:22px;top:66px;width:128px;height:128px;border-radius:50%;padding:7px;
  background:linear-gradient(150deg,#FFF3C4 0%,#FFD166 40%,#E9A92C 72%,#B9791C 100%);box-shadow:0 0 0 4px var(--encre),0 6px 0 4px var(--encre),0 0 26px rgba(255,209,102,.55)}
.statue .portrait img,.statue .portrait .ini{display:block;width:100%;height:100%;border-radius:50%;object-fit:cover;box-shadow:0 0 0 3px var(--encre)}
.statue .portrait .ini{display:grid;place-items:center;background:linear-gradient(160deg,#21535F,#123A45);font-family:'Titan One';font-size:58px;color:var(--or-c)}
.statue .premier.libre .portrait{background:linear-gradient(150deg,rgba(255,243,196,.55),rgba(233,169,44,.45))}
.statue .couronne{position:absolute;left:42px;top:2px;width:88px;height:88px;object-fit:contain;transform:rotate(-9deg);z-index:2;
  filter:drop-shadow(0 4px 0 rgba(15,42,51,.85)) drop-shadow(0 0 12px rgba(255,209,102,.6))}
.statue .premier .medaille{position:absolute;left:110px;top:150px;width:56px;height:56px;margin:0;transform:rotate(8deg);z-index:2}
.statue .premier .infos{position:absolute;left:170px;right:14px;top:20px;bottom:14px;display:flex;flex-direction:column}
.statue .premier .infos>*{flex:none}
.statue .premier .lab{font-weight:700;font-size:20px;line-height:24px;letter-spacing:.16em;color:var(--or)}
.statue .premier .n{margin-top:2px;font-family:'Titan One';font-weight:400;font-size:46px;line-height:52px;color:var(--craie)}
.statue .premier .pts{display:flex;align-items:baseline;gap:8px;white-space:nowrap}
.statue .premier .pts>*{flex:none}
.statue .premier .pts b{font-family:'Titan One';font-weight:400;font-size:58px;line-height:62px;
  background:linear-gradient(180deg,#FFF3C4 0%,#FFD166 46%,#E9A92C 100%);-webkit-background-clip:text;color:transparent;filter:drop-shadow(0 4px 0 var(--encre))}
.statue .premier .pts span{font-weight:700;font-size:17px;letter-spacing:.12em;color:var(--or-c)}
.statue .premier .tient{margin-top:auto;font-weight:600;font-size:17px;line-height:20px;color:rgba(244,247,243,.86)}
.statue .premier .tient b{color:var(--or)}
.statue .suivants{position:absolute;left:0;right:0;top:228px;bottom:0;display:flex;flex-direction:column;gap:8px}
.statue .suivants .p{flex:1;min-height:0;display:flex;align-items:center;gap:10px;padding:0 16px 0 4px;border-radius:16px;border:2px solid;background-color:rgba(8,24,32,.42)}
.statue .suivants .medaille{width:44px;height:44px;margin:0}
.statue .suivants .bloc{flex:1;min-width:0;display:flex;flex-direction:row;align-items:center;justify-content:space-between;gap:12px}
.statue .suivants .nom{flex:1;font-family:'Titan One';font-weight:400;font-size:26px;line-height:30px;color:var(--craie)}
.statue .suivants .val{flex:none;font-size:26px;line-height:30px}
.statue .suivants .val small{font-family:'Fredoka';font-weight:700;font-size:16px;letter-spacing:.06em;margin-left:5px;color:rgba(244,247,243,.7)}
.statue .suivants .p2 .val{color:#E3EEF4}
.statue .suivants .p3 .val{color:#F1A86E}
.statue .suivants .libre{border-style:dashed;border-color:rgba(244,247,243,.28);background:rgba(8,24,32,.30)}
.statue .suivants .libre .medaille{opacity:.45;filter:grayscale(.6)}
.statue .suivants .libre .nom{font-family:'Fredoka';font-weight:700;font-size:21px;color:rgba(244,247,243,.6)}
.statue .suivants .libre .val{font-family:'Fredoka';font-weight:600;font-size:18px;color:rgba(244,247,243,.5)}


.statue .gains{position:absolute;left:0;right:0;top:0;height:156px}
.statue .gains .lab{text-align:center;font-weight:700;font-size:19px;line-height:24px;letter-spacing:.16em;color:var(--or-c)}
.statue .gains .lab b{color:var(--or)}
.statue .cases{position:absolute;left:0;right:0;top:30px;bottom:0;display:flex;gap:10px}
.statue .case{position:relative;flex:1;border-radius:18px;background:radial-gradient(ellipse at 50% 40%,rgba(255,209,102,.20),rgba(255,209,102,0) 70%),rgba(8,24,32,.45);border:2px solid rgba(255,209,102,.38)}
.statue .case img{position:absolute;left:50%;top:4px;width:96px;height:60px;margin-left:-48px;object-fit:contain;filter:drop-shadow(0 3px 0 rgba(15,42,51,.8))}
.statue .case .t{position:absolute;left:4px;right:4px;bottom:4px;height:42px;display:flex;align-items:center;justify-content:center;text-align:center;font-family:'Titan One';font-size:17px;line-height:19px;color:var(--craie)}
.statue .appel{position:absolute;left:0;right:0;bottom:0;height:142px;display:flex;flex-direction:column;gap:10px}
.statue .bouton{flex:1;min-height:0;display:flex;align-items:center;gap:14px;padding:0 16px 0 12px;border-radius:20px;
  background:linear-gradient(180deg,#FFEDB5 0%,#FFD166 52%,#EDB23E 100%);border:3px solid var(--encre);box-shadow:0 5px 0 var(--encre)}
.statue .touche{flex:none;width:52px;height:52px;border-radius:12px;display:grid;place-items:center;background:var(--encre);color:var(--craie);
  font-family:'Titan One';font-size:30px;box-shadow:inset 0 -4px 0 rgba(0,0,0,.35),0 0 0 2px rgba(255,255,255,.35)}
.statue .bouton .tx{min-width:0;display:flex;flex-direction:column}
.statue .bouton .t1{font-family:'Titan One';font-size:32px;line-height:34px;color:var(--encre);white-space:nowrap}
.statue .bouton .t2{font-weight:700;font-size:19px;line-height:22px;color:rgba(15,42,51,.85);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.statue .fin{flex:none;height:48px;border-radius:16px;background:var(--encre);border:3px solid rgba(255,209,102,.65);display:flex;align-items:center;justify-content:center;gap:12px}
.statue .fin .l{font-weight:700;font-size:18px;letter-spacing:.2em;color:rgba(255,226,154,.82)}
.statue .fin .v{font-family:'Titan One';font-size:30px;line-height:34px;color:var(--or);white-space:nowrap}
.statue .fin.rdv{background:linear-gradient(180deg,#F38575,#D9503F);border-color:var(--encre)}
.statue .fin.rdv .l,.statue .fin.rdv .v{color:var(--craie)}


.panneau{position:absolute;display:flex;align-items:center;justify-content:center;gap:28px}
.panneau .logo{width:140px;height:140px;flex:none;filter:drop-shadow(0 10px 0 rgba(15,42,51,.9)) drop-shadow(0 18px 24px rgba(0,0,0,.35));transform:rotate(-6deg)}
.panneau .mots{min-width:0;display:flex;flex-direction:column;align-items:center}
.panneau .gros{max-width:100%;font-family:'Titan One';font-size:100px;line-height:108px;color:var(--craie);letter-spacing:.01em;white-space:nowrap}
.panneau .petit{margin-top:4px;font-weight:700;font-size:20px;letter-spacing:.3em;color:var(--or);white-space:nowrap}
.panneau .cerne{text-shadow:0 4px 0 var(--encre),3px 3px 0 var(--encre),-3px 3px 0 var(--encre),3px -3px 0 var(--encre),-3px -3px 0 var(--encre),0 -3px 0 var(--encre),3px 0 0 var(--encre),-3px 0 0 var(--encre),0 9px 0 var(--encre),0 16px 22px rgba(0,0,0,.45)}



.enseigne{position:absolute;display:flex;align-items:center;justify-content:center;gap:58px}
.enseigne .mot{font-family:'Titan One';font-size:150px;line-height:170px;color:var(--craie);letter-spacing:.03em;white-space:nowrap;
  text-shadow:0 5px 0 var(--encre),5px 5px 0 var(--encre),-5px 5px 0 var(--encre),5px -5px 0 var(--encre),-5px -5px 0 var(--encre),
  0 -5px 0 var(--encre),5px 0 0 var(--encre),-5px 0 0 var(--encre),0 10px 0 var(--encre),4px 10px 0 var(--encre),-4px 10px 0 var(--encre),
  0 16px 0 var(--encre),0 0 46px rgba(127,232,220,.55),0 0 90px rgba(34,201,190,.35)}
.enseigne .rond{position:relative;width:420px;height:420px;flex:none}
.enseigne .rond::before{content:"";position:absolute;left:-60px;top:-60px;right:-60px;bottom:-60px;border-radius:50%;
  background:radial-gradient(circle,rgba(127,232,220,.45),rgba(34,201,190,.18) 45%,rgba(34,201,190,0) 70%)}
.enseigne .rond img{position:relative;width:100%;height:100%;filter:drop-shadow(0 14px 0 rgba(10,31,38,.95))}



.affiche{position:absolute;left:0;top:0;overflow:hidden;border-radius:20px;color:var(--craie)}
.af-cadre{position:absolute;left:10px;top:10px;right:10px;bottom:10px;border-radius:13px;border:3px solid rgba(255,226,154,.82)}

.af-fond{position:absolute;left:0;top:0;width:100%;height:100%;display:block}
.af-voile{position:absolute;left:0;top:0;right:0;bottom:0}


.af-tete{position:absolute}
.af-sur{display:flex;align-items:center;font-weight:700;white-space:nowrap}
.af-nom{display:flex;align-items:center;font-family:'Titan One';white-space:nowrap}
.af-matiere{font-weight:600;white-space:nowrap}

.af-cerne{text-shadow:4px 0 0 var(--af-bord),-4px 0 0 var(--af-bord),0 4px 0 var(--af-bord),0 -4px 0 var(--af-bord),3px 3px 0 var(--af-bord),-3px 3px 0 var(--af-bord),3px -3px 0 var(--af-bord),-3px -3px 0 var(--af-bord),
  4px 2px 0 var(--af-bord),-4px 2px 0 var(--af-bord),4px -2px 0 var(--af-bord),-4px -2px 0 var(--af-bord),2px 4px 0 var(--af-bord),-2px 4px 0 var(--af-bord),2px -4px 0 var(--af-bord),-2px -4px 0 var(--af-bord),
  0 9px 0 var(--af-bord),3px 8px 0 var(--af-bord),-3px 8px 0 var(--af-bord),0 7px 0 var(--af-bord),0 16px 22px rgba(0,0,0,.35)}


.af-atouts{position:absolute}
.af-atout{display:flex;align-items:center;font-weight:600;white-space:nowrap}
.af-atout b{font-family:'Titan One';font-weight:400;color:var(--or)}
.af-coche{flex:none}


.af-scene{position:absolute}
.af-lueur,.af-embleme,.af-vedette,.af-eclat{position:absolute}
.af-embleme{display:block}
.af-vedette img{display:block;width:100%;height:100%}

.af-eclat{filter:drop-shadow(0 0 6px rgba(255,236,170,.95))}


.af-rayons{position:absolute}
.af-rang{position:relative;display:flex;justify-content:space-between;align-items:flex-end}
.af-arme{position:relative;flex:none}
.af-arme img{position:relative;display:block;width:100%;height:100%}


.af-atoi{position:absolute;z-index:1;display:flex;align-items:center;white-space:nowrap;font-family:'Titan One';color:var(--af-bord);
  background:linear-gradient(180deg,#FFEDB5 0%,#FFD166 55%,#EDB23E 100%);border:3px solid var(--af-bord);box-shadow:0 3px 0 var(--af-bord)}
.af-arme .af-atoi{left:-6px;bottom:1px;height:32px;padding:0 11px 0 7px;border-radius:16px;font-size:19px}
.af-arme .af-atoi svg{width:20px;height:20px;margin-right:5px}

.af-arme .af-atoi.af-rond{left:-12px;width:32px;padding:0;justify-content:center}
.af-arme .af-atoi.af-rond svg{margin:0}
.af-vedette .af-atoi{left:49%;top:73%;height:44px;padding:0 16px 0 10px;border-radius:22px;font-size:26px}
.af-vedette .af-atoi svg{width:28px;height:28px;margin-right:7px}


.af-appel{position:absolute;display:flex;align-items:center;justify-content:space-between}
.af-offre{display:flex;flex-direction:column;justify-content:center}
.af-prix,.af-net,.af-avant{display:flex;align-items:center;white-space:nowrap}
.af-k{flex:none}
.af-net b{font-family:'Titan One';font-weight:400;background:linear-gradient(180deg,#FFF3C4 0%,#FFD166 46%,#E9A92C 100%);-webkit-background-clip:text;color:transparent;filter:drop-shadow(0 5px 0 var(--af-bord))}
.af-avant s{position:relative;text-decoration:none;font-family:'Titan One';color:rgba(255,232,170,.62)}
.af-avant s::after{content:"";position:absolute;left:-5px;right:-5px;top:50%;height:5px;margin-top:-2px;border-radius:3px;background:#F06A5A;transform:rotate(-7deg)}
.af-avant i{font-style:normal;font-family:'Titan One';color:var(--af-bord);background:linear-gradient(180deg,#FFEDB5,#FFD166 60%,#EDB23E);border:3px solid var(--af-bord);box-shadow:0 4px 0 var(--af-bord);transform:rotate(-5deg)}
.af-seule{display:flex;align-items:center;font-weight:600;white-space:nowrap;color:rgba(244,247,243,.92)}
.af-seule b{font-family:'Titan One';font-weight:400;color:var(--or)}

.af-fait{flex-direction:row;align-items:center}
.af-sceau{flex:none;filter:drop-shadow(0 4px 0 var(--af-bord))}
.af-sceau circle{fill:#FFD166;stroke:var(--af-bord);stroke-width:1.5}
.af-sceau path{stroke:var(--af-bord)}
.af-complet{font-family:'Titan One';white-space:nowrap;filter:drop-shadow(0 5px 0 var(--af-bord))}
.af-complet span{background:linear-gradient(180deg,#FFF3C4 0%,#FFD166 46%,#E9A92C 100%);-webkit-background-clip:text;color:transparent}
.af-bouton{flex:none;display:flex;align-items:center;background:linear-gradient(180deg,#FFEDB5 0%,#FFD166 52%,#EDB23E 100%);border:4px solid var(--af-bord);box-shadow:0 8px 0 var(--af-bord),0 0 34px rgba(255,209,102,.35)}
.af-touche{flex:none;display:flex;align-items:center;justify-content:center;font-family:'Titan One';color:var(--craie);
  background:linear-gradient(180deg,var(--af-touche-h),var(--af-touche-b));box-shadow:inset 0 -6px 0 rgba(0,0,0,.42),inset 0 2px 0 rgba(255,255,255,.28),0 0 0 3px var(--af-bord)}
.af-voir{font-family:'Titan One';color:var(--af-bord);white-space:nowrap}



.af-gn{--af-bord:#06102B;--af-touche-h:#21439A;--af-touche-b:#0B1D4C;background:
  radial-gradient(ellipse 50% 62% at 72% 22%,rgba(92,140,255,.62) 0,rgba(46,88,205,.34) 38%,rgba(20,44,110,0) 72%),
  linear-gradient(180deg,#112B66 0%,#0B1D4C 48%,#071233 100%)}
.af-gn .af-voile{background:linear-gradient(90deg,rgba(6,14,44,.5) 0,rgba(6,14,44,.28) 36%,rgba(6,14,44,0) 58%),linear-gradient(0deg,rgba(4,10,32,.7) 0,rgba(4,10,32,.2) 24%,rgba(4,10,32,0) 40%)}
.af-gn .af-tete{left:56px;top:30px;width:540px}
.af-gn .af-sur{height:44px;font-size:38px;letter-spacing:.2em;color:var(--or)}
.af-drapeau{flex:none;display:flex;margin-right:16px;transform:skewX(-12deg)}
.af-drapeau i{width:12px;height:33px}
.af-drapeau i:nth-child(1){background:#2D5BE3;border-radius:3px 0 0 3px}
.af-drapeau i:nth-child(2){background:#F2F4F7}
.af-drapeau i:nth-child(3){background:#E0313B;border-radius:0 3px 3px 0}
.af-gn .af-nom{font-size:70px;line-height:80px;letter-spacing:.01em}
.af-gn .af-matiere{margin-top:2px;font-size:38px;line-height:46px;color:#FFE9A8}
.af-gn .af-atouts{left:56px;top:204px}
.af-gn .af-atout{height:44px;font-size:37px}
.af-gn .af-coche{width:32px;height:32px;margin-right:13px}
.af-gn .af-coche circle{fill:var(--or)}
.af-gn .af-coche path{stroke:#06102B}


.af-gn .af-scene{left:588px;top:24px;width:700px;height:312px}

.af-gn .af-lueur{left:46%;top:50%;width:760px;height:560px;margin:-280px 0 0 -380px;background:radial-gradient(ellipse 50% 50% at 50% 50%,rgba(110,150,255,.34) 0,rgba(110,150,255,.12) 50%,rgba(110,150,255,0) 100%)}
.af-gn .af-embleme{left:150px;top:92px;width:204px;height:204px;filter:drop-shadow(0 10px 10px rgba(3,8,28,.55))}

.af-gn .af-vedette{filter:drop-shadow(0 18px 16px rgba(3,8,28,.6)) drop-shadow(0 0 22px rgba(3,8,28,.6))}

.af-gn .af-rayons{left:56px;top:356px;width:1232px}
.af-gn .af-rang{margin-bottom:34px}

.af-gn .af-rang::before{content:"";position:absolute;left:-24px;right:-24px;top:-10%;bottom:-3px;background:linear-gradient(0deg,rgba(120,160,255,.26) 0,rgba(120,160,255,.09) 55%,rgba(120,160,255,0) 100%);
  -webkit-mask-image:linear-gradient(90deg,rgba(0,0,0,0),#000 12%,#000 88%,rgba(0,0,0,0))}
.af-gn .af-rang::after{content:"";position:absolute;left:-18px;right:-18px;bottom:-6px;height:4px;border-radius:2px;
  background:linear-gradient(90deg,rgba(255,226,154,0),#FFE29A 9%,#FFE29A 91%,rgba(255,226,154,0));box-shadow:0 7px 9px rgba(2,6,22,.55)}
.af-gn .af-arme img{filter:drop-shadow(0 5px 5px rgba(3,8,28,.55))}


.af-gn .af-appel{left:56px;right:56px;bottom:28px;height:124px}
.af-gn .af-appel::before{content:"";position:absolute;left:0;right:0;top:-12px;height:6px;border-radius:3px;background:linear-gradient(90deg,#2D5BE3 0,#2D5BE3 33.33%,#F2F4F7 33.33%,#F2F4F7 66.66%,#E0313B 66.66%,#E0313B 100%)}
.af-gn .af-net .af-k{width:57px;height:68px;margin-right:14px}
.af-gn .af-net b{font-size:78px;line-height:80px}
.af-gn .af-avant s{margin-left:18px;font-size:40px}
.af-gn .af-avant i{margin-left:18px;padding:7px 13px 5px;border-radius:14px;font-size:37px;line-height:38px}
.af-gn .af-seule{font-size:37px;line-height:44px}
.af-gn .af-seule .af-k{width:28px;height:33px;margin:0 8px 0 11px}
.af-gn .af-complet{font-size:42px;line-height:54px}
.af-gn .af-sceau{width:66px;height:66px;margin-right:18px}
.af-gn .af-bouton{height:92px;padding:0 28px 0 16px;border-radius:26px}
.af-gn .af-touche{min-width:62px;height:62px;padding:0 12px 4px;border-radius:14px;font-size:38px;margin-right:20px}
.af-gn .af-voir{font-size:42px;line-height:46px}
.af-gn .af-long .af-voir{font-size:35px}



.af-gign{--af-bord:#05080B;--af-touche-h:#2A3138;--af-touche-b:#0D1114;background:
  radial-gradien]====]

