-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/40-f4-web-009.lua

KAVEN = KAVEN or {}
KAVEN.F4WebParts = KAVEN.F4WebParts or {}
KAVEN.F4WebParts[9] = [=[
h'] },
  { g:'Construction', n:'Lois du maire', o:'affichées en haut', d:"Les lois s'affichent en haut de l'écran. Une loi abusive sera annulée par le staff, les autres s'appliquent à tous.", w:['/law'] },
];

const fmt = n => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
const CUR = 55, LVL = 12, MYJOB = 'Dépanneur';

class ReferenceComponent extends DCLogic {
  state = { section:'metiers', sel:null, query:'' };
  wrapRef = React.createRef(); stageRef = React.createRef(); bgRef = React.createRef();

  componentDidMount() {
    this.fit(); this._r = () => this.fit();
    window.addEventListener('resize', this._r);
    if (window.ResizeObserver && this.wrapRef.current) { this._ro = new ResizeObserver(() => this.fit()); this._ro.observe(this.wrapRef.current); }
    this.paintBlur();
  }
  componentDidUpdate() { this.paintBlur(); }
  componentWillUnmount() { window.removeEventListener('resize', this._r); if (this._ro) this._ro.disconnect(); }
  paintBlur() { const b = this.bgRef.current; if (b) b.style.filter = 'blur(' + (this.props.gameBlur ?? 8) + 'px)'; }
  fit() {
    const w = this.wrapRef.current, s = this.stageRef.current; if (!w || !s) return;
    const cw = w.clientWidth || (w.parentElement && w.parentElement.clientWidth) || 0;
    if (!cw) { requestAnimationFrame(() => this.fit()); return; }
    const k = Math.min(1, cw / 1920);
    s.style.transform = 'scale(' + k + ')'; w.style.height = (k * 1080) + 'px';
  }
  data() { const s = this.state.section; return s === 'metiers' ? JOBS : s === 'entites' ? ENTS : s === 'armement' ? ARMS : s === 'boutique' ? SHOP : RULES; }

  renderVals() {
    const S = this.state, sec = S.section, isJobs = sec === 'metiers', isRules = sec === 'regles', src = this.data();
    
    const sansAcc = (t) => String(t || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
    const q = sansAcc(S.query.trim());
    const rows = src.map((x, i) => ({ ...x, i })).filter(x => !q || sansAcc(x.n).includes(q));

    const order = [];
    rows.forEach(r => { if (!order.includes(r.g)) order.push(r.g); });
    if (isJobs) order.sort((a, b) => GORDER.indexOf(a) - GORDER.indexOf(b));
    const groups = order.map(name => {
      const color = isJobs ? (GC[name] || TQ) : TQ;
      return { name, color, fade: faint(color),
        rows: rows.filter(r => r.g === name).map(r => {
          const on = r.i === S.sel, full = isJobs && r.m && r.u >= r.m, cur = isJobs && r.n === MYJOB;
          return { name:r.n, color: isJobs ? (GC[r.g] || TQ) : TQ, tint: tint(isJobs ? (GC[r.g] || TQ) : TQ),
            pay: isJobs ? (r.s + ' $ / paie') : isRules ? r.o : (fmt(r.p) + (sec === 'boutique' ? ' pts' : ' $')),
            hasSlot: isJobs && !!r.m, slot: r.m ? (full ? 'complet' : r.u + ' / ' + r.m) : '',
            slotColor: full ? '#F8907F' : 'rgba(127,232,220,.75)',
            cur, dim: full && !on ? '.55' : '1',
            vip: !!r.vip, on, vipOff: !on && !!r.vip, off: !on && !r.vip,
            go:() => this.setState({ sel:r.i }) };
        }) };
    });

    const cur = S.sel === null ? null : src[S.sel];
    let detail = { color:TQ, tint:tint(TQ), faint:faint(TQ), cat:'', name:'', desc:'', vip:false, stats:[], list:[], listLabel:'', cta:'', ctaBg:'linear-gradient(135deg,#7FE8DC,#22C9BE)', ctaText:'#0F2A33', ctaGlow:'rgba(34,201,190,.4)', deltaLabel:'', delta:'', deltaColor:'#7FE8DC' };
    if (cur) {
      const c = isJobs ? (GC[cur.g] || TQ) : cur.vip ? GD : TQ;
      detail.color = c; detail.tint = tint(c); detail.faint = faint(c);
      detail.cat = cur.g; detail.name = cur.n; detail.desc = cur.d; detail.vip = !!cur.vip;
      detail.list = cur.w.map(t => ({ t }));
      if (isJobs) {
        const d = cur.s - CUR, locked = !!cur.vip || cur.l > LVL;
        detail.stats = [ {k:'Salaire', v:cur.s + ' $', c:'#FFD166'}, {k:'Places', v: cur.m ? cur.u + ' / ' + cur.m : '∞', c:'#F4F7F3'}, {k:'Niveau', v:cur.l, c: cur.l > LVL ? '#F8907F' : '#7FE8DC'} ];
        detail.listLabel = 'Équipement fourni';
        detail.deltaLabel = 'Écart avec ton métier'; detail.delta = (d >= 0 ? '+' : '−') + Math.abs(d) + ' $';
        detail.deltaColor = d >= 0 ? '#7FE8DC' : '#F8907F';
        const full = cur.m && cur.u >= cur.m, mine = cur.n === MYJOB;
        detail.cta = mine ? 'TON MÉTIER ACTUEL' : cur.vip ? ('AVEC LA ' + (cur.carte || 'Carte Gold')).toUpperCase() : cur.l > LVL ? 'NIVEAU ' + cur.l + ' REQUIS' : full ? 'AUCUNE PLACE LIBRE' : 'DEVENIR ' + cur.n.toUpperCase();
        if (locked) { detail.ctaBg = 'linear-gradient(135deg,#FFE29A,#FFD166)'; detail.ctaGlow = 'rgba(255,209,102,.4)'; }
        if (full && !mine) { detail.ctaBg = 'rgba(240,106,90,.2)'; detail.ctaText = '#F8907F'; detail.ctaGlow = 'rgba(240,106,90,.25)'; }
        if (mine) { detail.ctaBg = 'rgba(127,232,220,.14)'; detail.ctaText = '#7FE8DC'; detail.ctaGlow = 'rgba(34,201,190,.2)'; detail.deltaLabel = 'Salaire'; detail.delta = cur.s + ' $'; }
      } else if (isRules) {
        detail.stats = [ {k:'Règle', v:String(cur.i + 1).padStart(2, '0'), c:'#7FE8DC'}, {k:'Sanction', v:cur.w[0], c:'#F8907F'}, {k:'Version', v:'2.4', c:'#F4F7F3'} ];
        detail.listLabel = 'En cas de doute'; detail.list = [{t:'/report en jeu'},{t:'Discord · support'},{t:'3 staff en ligne'}];
        detail.deltaLabel = 'Tes sanctions'; detail.delta = 'aucune'; detail.cta = "J'AI COMPRIS";
      } else {
        const pts = sec === 'boutique';
        detail.stats = [ {k:'Prix', v: fmt(cur.p) + (pts ? ' pts' : ' $'), c:'#FFD166'}, {k:'Limite', v:cur.o, c:'#F4F7F3'}, {k: pts ? 'Tes points' : 'Revente', v: pts ? '1 250' : fmt(Math.round(cur.p * 0.6 / 50) * 50) + ' $', c:'#7FE8DC'} ];
        detail.listLabel = 'Détails';
        detail.deltaLabel = pts ? 'Après échange' : 'Après achat';
        detail.delta = pts ? fmt(Math.max(0, 1250 - cur.p)) + ' pts' : fmt(Math.max(0, 12450 - cur.p)) + ' $';
        detail.deltaColor = ((pts ? 1250 : 12450) - cur.p) < 0 ? '#F8907F' : '#7FE8DC';
        detail.cta = pts ? 'ÉCHANGER' : 'ACHETER';
        if (cur.vip) { detail.ctaBg = 'linear-gradient(135deg,#FFE29A,#FFD166)'; detail.ctaGlow = 'rgba(255,209,102,.4)'; detail.cta = 'DÉBLOQUER AVEC VIP'; }
      }
    }

    const T = { metiers:['Métiers', 'Choisis ta vie à Kaven'], entites:['Entités', 'Limite par joueur indiquée'],
      armement:['Armement', "Cargaisons, armes à l'unité, munitions"], boutique:['Boutique', 'Payable en Kristaux'],
      regles:['Règlement', 'Lu en deux minutes, valable pour tous'] }[sec];

    const nav = ['metiers','entites','armement','boutique'].map((id, k) => ({
      id, label:['Métiers','Entités','Armement','Boutique'][k], on:sec === id, off:sec !== id,
      go:() => this.setState({ section:id, sel:null, query:'' }) }));
    const links = [
      { id:'discord', label:'Discord', color:'#7FE8DC' },
      { id:'workshop', label:'Workshop', color:'#8CC8FF' },
      { id:'regles', label:'Règlement', color:'#FFD166' },
    ].map(l => ({ ...l, on: sec === l.id, off: sec !== l.id,
      go:() => { if (l.id === 'regles') this.setState({ section:'regles', sel:null, query:'' }); } }));

    return { wrapRef:this.wrapRef, stageRef:this.stageRef, bgRef:this.bgRef,
      nav, links, groups, detail, open: S.sel !== null, title:T[0], subtitle:T[1],
      query:S.query, onQuery:(e) => this.setState({ query:e.target.value }),
      onCloseDetail:() => this.setState({ sel:null }), onConfirm:() => {}, onClose:() => {} };
  }
}

 
const KAVEN_DEMO = /(?:[?&])demo=1(?:&|$)/.test(window.location.search) || window.KAVEN_F4_DEMO === true;
const KAVEN_SECTIONS = ['metiers', 'entites', 'armement', 'boutique', 'regles'];
const kvText = (value, fallback = '') => value === null || value === undefined ? fallback : String(value);
const kvNumber = (value, fallback = 0) => Number.isFinite(Number(value)) ? Number(value) : fallback;
const kvModels = value => (Array.isArray(value) ? value : value ? [value] : []).filter(x => typeof x === 'string' && x.length > 0);
const kvLimited = row => row.unlimited === false || (row.unlimited !== true && kvNumber(row.m) > 0);
const kvWheel = (delta, mode, page) => {
  const amount = kvNumber(delta), absolute = Math.abs(amount);
  if (!amount) return 0;
  if (mode === 2) return Math.sign(amount)*page;
  if (!mode && absolute < 40) return amount;
  return Math.sign(amount)*48*Math.min(10,Math.max(1,Math.round(absolute/(mode === 1 ? 3 : 100))));
};






const KV_FAVORIS_MAX = 100;
const kvFavs = value => (Array.isArray(value) ? value : []).filter((x, i, all) => typeof x === 'string' && /^job:[\w-]{1,128}$/.test(x) && all.indexOf(x) === i).slice(0, KV_FAVORIS_MAX);
const kvCardId = card => String(card).indexOf('top:') === 0 ? String(card).slice(4) : String(card);



const kvMoney = value => {
  const n = Math.round(kvNumber(value)), a = Math.abs(n), sign = n < 0 ? '−' : '';
  if (a >= 1e9) return sign + (a / 1e9).toFixed(1).replace('.', ',').replace(',0', '') + ' Md $';
  if (a >= 1e8) return sign + (a / 1e6).toFixed(1).replace('.', ',').replace(',0', '') + ' M $';
  return sign + fmt(a) + ' $';
};
const kvShort = value => {
  const n = Math.round(kvNumber(value)), a = Math.abs(n), sign = n < 0 ? '−' : '';
  if (a >= 1e6) return sign + (a / 1e6).toFixed(a >= 1e7 ? 0 : 1).replace('.', ',').replace(',0', '') + ' M';
  if (a >= 1e4) return sign + Math.round(a / 1e3) + ' k';
  return sign + fmt(a);
};
const KV_MONTHS = ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'];
const kvHex = (value, fallback) => /^#[\da-f]{6}$/i.test(value || '') ? value : fallback;

const kvIcon = d => d;
const kvIconSrc = (d, color) => 'data:image/svg+xml,' + encodeURIComponent("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'><path fill-rule='evenodd' fill='" + color + "' d='" + d + "'/></svg>");
const KV_ICONS = {
  couronne: kvIcon('M2.5 7.5l5 4.2L12 4l4.5 7.7 5-4.2-2.2 12H4.7z'),
  bouclier: kvIcon('M12 2l8.5 3.2v6.3c0 5.1-3.6 9.4-8.5 10.9-4.9-1.5-8.5-5.8-8.5-10.9V5.2zm0 4.5l-4 1.5v3.4c0 2.8 1.7 5.2 4 6.3z'),
  gemme: kvIcon('M6.5 3h11l4.5 6.2L12 21.5 2 9.2zm1.3 2.2L5.5 8.6h4.1zm8.4 0l-1.8 3.4h4.1zM12 6.2l-1.7 2.4h3.4z'),
  drapeau: kvIcon('M4.5 2h2.2v20H4.5zM8 3.2h11.5l-3 4.4 3 4.4H8z'),
  commerce: kvIcon('M4.2 3h15.6L22 9.2a3.3 3.3 0 0 1-5 2.8 3.3 3.3 0 0 1-5 0 3.3 3.3 0 0 1-5 0 3.3 3.3 0 0 1-5-2.8zM4 13.4c1.3.5 2.7.5 4 0 1.3.6 2.7.6 4 0 1.3.6 2.7.6 4 0 1.3.5 2.7.5 4 0V21h-6.2v-5h-3.6v5H4z'),
  horloge: kvIcon('M12 1.8a10.2 10.2 0 1 1 0 20.4 10.2 10.2 0 0 1 0-20.4zm-1.2 4.4v6.8l5.4 3.3 1.1-1.9-4.2-2.5V6.2z'),
  etoile: kvIcon('M12 1.5l3.2 6.6 7.3 1-5.3 5.1 1.3 7.2L12 18l-6.5 3.4 1.3-7.2L1.5 9.1l7.3-1z'),
  flamme: kvIcon('M12.5 1.5c.8 3.6 6.5 6.2 6.5 12.1a7 7 0 0 1-14 0c0-2.7 1.3-4.7 2.9-6 .1 2.3 1.2 3.7 2.6 3.9-.6-3.4.2-6.9 2-10z'),
  insigne: kvIcon('M12 1.2l2.9 5 5.7-.6-2.3 5.4 2.3 5.4-5.7-.6-2.9 5-2.9-5-5.7.6 2.3-5.4-2.3-5.4 5.7.6zm0 7a3.8 3.8 0 1 0 0 7.6 3.8 3.8 0 0 0 0-7.6z'),
  pieces: kvIcon('M12 2.5c4.7 0 8.5 1.4 8.5 3.2S16.7 9 12 9 3.5 7.5 3.5 5.7 7.3 2.5 12 2.5zM3.5 8.6C5 10 8.2 10.8 12 10.8s7-.8 8.5-2.2v3.2c0 1.8-3.8 3.2-8.5 3.2s-8.5-1.4-8.5-3.2zm0 6.1c1.5 1.3 4.7 2.2 8.5 2.2s7-.9 8.5-2.2V18c0 1.8-3.8 3.3-8.5 3.3S3.5 19.8 3.5 18z'),
  haut_de_forme: kvIcon('M7 2.5h10v12.2H7zM2.5 15.8h19v2.4c0 1.6-1.3 2.9-2.9 2.9H5.4a2.9 2.9 0 0 1-2.9-2.9zM7 10.6h10v2H7z'),
};
const KV_STATUS = {
  tourne:{t:'Ça tourne', c:'#7FE8DC'},
  metier:{t:'En pause, hors métier', c:'rgba(244,247,243,.55)'},
  afk:{t:'En pause, absent', c:'rgba(244,247,243,.55)'},
  dossier:{t:'Dossier en attente', c:'#FFD166'},
  rouge:{t:'Caisse dans le rouge', c:'#F8907F'},
  ferme:{t:'Fermée', c:'#F8907F'},
  rupture:{t:'Rupture de stock', c:'#F7A24B'},
  vente:{t:'En vente', c:'#8CC8FF'},
};
const KV_COTE = {A:'#7FE8DC', B:'#22C9BE', C:'#FFD166', D:'#F8907F'};

function kvProfile(raw, thumbs, openJob) {
  const pr = raw && typeof raw === 'object' ? raw : {};
  const level = Math.max(0, Math.floor(kvNumber(pr.level)));
  const xp = kvNumber(pr.xp), xpNext = kvNumber(pr.xpNext), maxLevel = kvNumber(pr.maxLevel, 99);
  const grade = pr.grade && typeof pr.grade === 'object' ? pr.grade : {};
  const gradeColor = kvHex(grade.color, '#B5C3C8');
  const family = pr.family && typeof pr.family === 'object' && pr.family.name ? pr.family : null;
  const stats = pr.stats && typeof pr.stats === 'object' ? pr.stats : {};
  const cap = pr.cap && typeof pr.cap === 'object' ? pr.cap : null;
  const affaires = cap && Array.isArray(cap.affaires) ? cap.affaires.filter(a => a && typeof a === 'object') : [];
  const money = kvNumber(pr.money), bankKnown = pr.bank !== undefined && pr.bank !== null, bank = kvNumber(pr.bank);
  const inBusiness = cap ? kvNumber(cap.valeurs) + kvNumber(cap.caisses) - kvNumber(cap.dettes) : 0;
  const worth = money + bank + inBusiness;

  const meta = [];
  const day = /^(\d{4})-(\d{2})-(\d{2})$/.exec(kvText(pr.firstDay));
  if (day) {
    const sameYear = Number(day[1]) === new Date().getFullYear();
    meta.push({t:'En ville depuis le ' + Number(day[3]) + (day[3] === '01' ? 'er' : '') + ' ' + KV_MONTHS[Number(day[2]) - 1] + (sameYear ? '' : ' ' + day[1])});
  }
  const seconds = kvNumber(pr.playtime);
  if (seconds > 0) meta.push({t: seconds >= 3600 ? fmt(Math.floor(seconds / 3600)) + ' h de jeu' : Math.max(1, Math.floor(seconds / 60)) + ' min de jeu'});

  const atMax = level >= maxLevel;
  const unlock = pr.unlock && typeof pr.unlock === 'object' && Array.isArray(pr.unlock.names) && pr.unlock.names.length ? pr.unlock : null;
  const names = unlock ? unlock.names.slice(0, 3).map(n => kvText(n)) : [];
  const joined = names.length > 1 ? names.slice(0, -1).join(', ') + ' et ' + names[names.length - 1] : names[0];
  const unlockText = unlock ? 'Au niveau ' + kvNumber(unlock.level) + ', tu débloques ' + joined + (unlock.names.length > 3 ? ' et d’autres' : '')
    : 'Tous les métiers te sont ouverts';

  let tiles = 0;
  const tile = (label, value, note, gold) => ({label, value, note,
    flex: gold ? '1.25' : '1', pad: tiles++ ? '0 0 0 20px' : '0 20px 0 0',
    divider: tiles > 1 ? '1px solid rgba(127,232,220,.14)' : '0',
    labelColor: gold ? '#FFD166' : '#7FE8DC', color: gold ? '#FFD166' : '#F4F7F3',
    glow: gold ? '0 2px 0 #0A1D24' : 'none'});
  const moneyTiles = [
    tile('Portefeuille', kvMoney(money), 'en poche', false),
    tile('Banque', bankKnown ? kvMoney(bank) : '—', bankKnown ? 'sur ton compte' : 'aucun compte ouvert', false),
    tile('Patrimoine', kvMoney(worth), affaires.length ? 'dont ' + kvShort(inBusiness) + ' $ en affaires' : 'liquide et banque', true),
  ];

  let capView = {has:false, none:true, count:'', rank:'', cote:'', coteColor:'#7FE8DC', rankWidth:'0%', rankText:'', rows:[], hasMore:false, more:'',
    pitch: (level < 8 ? 'Ouvert à partir du niveau 8. ' : '') + 'Tu achètes un commerce, tu embauches, tu fixes tes prix. Le métier qui rapporte le plus, et le plus risqué.',
    go: openJob};
  if (cap && affaires.length) {
    const sorted = affaires.slice().sort((a, b) => kvNumber(b.value) - kvNumber(a.value));
    const shown = sorted.slice(0, 3);
    const from = kvNumber(cap.rankXp), to = kvNumber(cap.nextXp), cur = kvNumber(cap.xp);
    const cote = kvText(cap.cote, 'B');
    const rest = sorted.length - shown.length;
    capView = {...capView, has:true, none:false, rank:kvText(cap.rank), cote, coteColor:KV_COTE[cote] || '#7FE8DC',
      rankWidth: to > from ? Math.min(100, Math.max(2, (cur - from) / (to - from) * 100)) + '%' : '100%',
      rankText: to > from ? kvShort(cur) + ' / ' + kvShort(to) + ' vers ' + kvText(cap.nextRank) : 'Rang le plus haut',
      rows: shown.map(a => {
        const st = KV_STATUS[kvText(a.status)] || KV_STATUS.tourne, cash = kvNumber(a.cash), profit = kvNumber(a.profit);
        const thumb = thumbs && thumbs[kvText(a.type)];
        return {name:kvText(a.name), status:st.t, statusColor:st.c, cash:kvMoney(cash), cashColor: cash < 0 ? '#F8907F' : '#FFD166',
          profit:(profit >= 0 ? '+' : '−') + kvShort(Math.abs(profit)) + ' $/h', thumb: thumb || '', hasThumb: !!thumb};
      }),
      hasMore: rest > 0, more: '', count: sorted.length + (sorted.length > 1 ? ' affaires' : ' affaire')};
  }

  const stat = (k, n, c, text) => ({k, v:text || fmt(n), c: n > 0 ? c : 'rgba(244,247,243,.38)'});
  const statList = [
    stat('Éliminations', kvNumber(stats.kills), '#F4F7F3'),
    stat('Morts', kvNumber(stats.deaths), '#F4F7F3'),
    stat('Meilleure série', kvNumber(stats.streak), '#F8907F'),
    stat('Arrestations', kvNumber(stats.arrests), '#8CC8FF'),
    stat('Incarcérations', kvNumber(stats.jailed), '#F4F7F3'),
    stat('Salaires touchés', kvNumber(stats.salary), '#FFD166', kvShort(kvNumber(stats.salary)) + ' $'),
  ];

  const role = grade.id === 'fondateur' || grade.id === 'superadmin' ? {id:'fondateur', name:'Fondateur', desc:'A construit Kaven.', icon:'couronne', c:'#FFD166'}
    : grade.genre === 'staff' ? {id:'staff', name:kvText(grade.name, 'Staff'), desc:'Fait partie de l’équipe qui veille sur la ville.', icon:'bouclier', c:gradeColor}
    : grade.genre === 'vip' ? {id:'vip', name:kvText(grade.name, 'VIP'), desc:'Soutient le serveur.', icon:'gemme', c:'#B78CF2'} : null;
  const earned = {
    pionnier: !!day && kvText(pr.firstDay) <= '2026-10-10',
    affaire: affaires.length > 0,
    veteran: seconds >= 100 * 3600,
    niveau50: level >= 50,
    serie: kvNumber(stats.streak) >= 10,
    sherif: kvNumber(stats.arrests) >= 50,
    million: worth >= 1e6,
    baron: !!cap && kvNumber(cap.rankIndex) >= 5,
  };
  const defs = [
    {id:'pionnier', name:'Pionnier', desc:'Arrivé dès la première semaine, avant le 11 octobre 2026.', icon:'drapeau', c:'#22C9BE'},
    {id:'affaire', name:'Premier commerce', desc:'Posséder une affaire Kaven Capital.', icon:'commerce', c:'#4EA8F0'},
    {id:'veteran', name:'Vétéran', desc:'Cent heures passées en ville.', icon:'horloge', c:'#EE8DC4'},
    {id:'niveau50', name:'Niveau 50', desc:'Atteindre le niveau 50.', icon:'etoile', c:'#F7A24B'},
    {id:'serie', name:'Série de 10', desc:'Dix éliminations sans mourir.', icon:'flamme', c:'#F06A5A'},
    {id:'sherif', name:'Shérif', desc:'Cinquante arrestations.', icon:'insigne', c:'#79B8F5'},
    {id:'million', name:'Millionnaire', desc:'Un patrimoine d’un million de dollars.', icon:'pieces', c:'#FFD166'},
    {id:'baron', name:'Baron de Kaven', desc:'Le plus haut rang de Kaven Capital.', icon:'haut_de_forme', c:'#B78CF2'},
  ];
  const list = (role ? [{...role, got:true}] : []).concat(defs.map(d => ({...d, got:!!earned[d.id]})));
  list.sort((a, b) => (b.got ? 1 : 0) - (a.got ? 1 : 0));
  const badges = list.map(b => ({id:b.id, name:b.name,
    desc: b.got ? b.desc : 'À débloquer : ' + b.desc.charAt(0).toLowerCase() + b.desc.slice(1),
    icon:kvIconSrc(KV_ICONS[b.icon], b.got ? '#0F2A33' : 'rgba(127,232,220,.4)'),
    bg: b.got ? 'radial-gradient(circle at 35% 28%,rgba(255,255,255,.38),transparent 58%),' + b.c : 'rgba(10,29,36,.6)',
    border: b.got ? '2.5px solid #0F2A33' : '1.5px dashed rgba(127,232,220,.22)',
    glow: b.got ? '0 4px 12px ' + b.c + '38' : 'none',
    tipColor: b.got ? b.c : '#7FE8DC', tipBorder: b.got ? b.c + '99' : 'rgba(127,232,220,.3)'}));

  return {
    name:kvText(pr.name, 'Chargement…'), model:kvText(pr.model), stagePreview:kvText(pr.stagePreview, 'transparent'),
    grade:kvText(grade.name, 'Membre').toLocaleUpperCase(), gradeColor, gradeGlow:gradeColor + '55',
    hasFamily:!!family, family:family ? kvText(family.name) : '', familyRank:family ? kvText(family.rank) : '', familyColor:family ? kvHex(family.color, '#7FE8DC') : '#7FE8DC',
    job:kvText(pr.job), jobColor:kvHex(pr.jobColor, '#22C9BE'), meta,
    level:level || '—', levelSize: level >= 100 ? '16.71px' : '19.3px', levelTop: level >= 100 ? '19px' : '17px',
    
    insigne: ['@@KVN_IMAGE_insigne_or@@', '@@KVN_IMAGE_insigne_bronze@@', '@@KVN_IMAGE_insigne_argent@@', '@@KVN_IMAGE_insigne_or@@',
      '@@KVN_IMAGE_insigne_diamant@@'][Math.min(4, Math.max(0, Math.floor(kvNumber(pr.cadre))))] || '@@KVN_IMAGE_insigne_or@@',
    xpText: atMax ? 'Niveau maximum' : fmt(Math.floor(xp)) + ' / ' + fmt(Math.floor(xpNext)) + ' XP',
    xpWidth: atMax ? '100%' : Math.min(100, Math.max(0, xpNext > 0 ? xp / xpNext * 100 : 0)) + '%',
    unlockText, money:moneyTiles, cap:capView, stats:statList, badges,
    
    statCols: capView.has ? 'repeat(2,minmax(0,1fr))' : 'repeat(3,minmax(0,1fr))',
    statGap: capView.has ? '13px' : '18px', statSize: capView.has ? '19px' : '26px',
    badgeCount: list.filter(b => b.got).length + ' sur ' + list.length,
  };
}

class Component extends ReferenceComponent {
  state = { section:'profil', sel:null, query:'', payload:null, selectedModel:'', error:'', thumbs:{}, favs:[] };
  scrollRef = React.createRef();
  detailRef = React.createRef();
  avatarRef = React.createRef();

  componentDidMount() {
    this.fit();
    this._resize = () => this.resize();
    this._scroll = event => this.onViewportScroll(event);
    this._motion = event => this.trackCardHover(event);
    this._wheel = event => {
      if (KAVEN_DEMO || event.ctrlKey || !event.deltaY) return;
      const viewport = this.state.sel !== null ? this.detailRef.current : this.scrollRef.current;
      if (!viewport || !viewport.contains(event.target)) return;
      event.preventDefault();
      this.scroll(kvWheel(event.deltaY,event.deltaMode,viewport.clientHeight));
    };
    this._pointerDown = () => this.cancelScroll();
    this._key = e => {
      if (e.key === 'Escape' || e.key === 'F4' || e.keyCode === 115) {
        e.preventDefault();
        if (e.key === 'Escape') this.escape();
        else this.bridge('close');
      }
    };
    window.addEventListener('resize', this._resize);
    document.addEventListener('scroll', this._scroll, true);
    document.addEventListener('mouseover', this._motion);
    document.addEventListener('mouseout', this._motion);
    document.addEventListener('wheel', this._wheel, {passive:false});
    document.addEventListener('pointerdown', this._pointerDown);
    document.addEventListener('keydown', this._key);
    if (window.ResizeObserver && this.wrapRef.current) {
      this._observer = new ResizeObserver(this._resize);
      this._observer.observe(this.wrapRef.current);
    }
    const pending = window.KavenF4 && window.KavenF4._pending;
    const pendingVisibility = window.KavenF4 && window.KavenF4._visiblePending;
    window.KavenF4 = {
      receive: payload => this.receive(payload),
      select: id => this.select(id),
      navigate: section => this.navigate(section),
      hover: (kind,id) => this.hover(kind,id),
      scroll: delta => this.scroll(delta),
      escape: () => this.escape(),
      showError: message => this.showError(message),
      setVisible: visible => this.setVisible(visible),
      prepare: payload => {this.setVisible(false);if(payload)this.receive(payload);this.fit();},
      refreshLayout: () => {this._modelElements = null; this._lastLayout = null; this.scheduleLayout();},
      thumbs: map => this.receiveThumbs(map),
      has: key => !!(this.state.thumbs && this.state.thumbs[key])
    };
    if (pendingVisibility !== undefined) this.setVisible(pendingVisibility);
    if (pending) this.receive(pending);
    this.installNativeHover();
    this.paintBlur();
    this._layoutDetailOpen = this.state.sel !== null;
    this.scheduleLayout();
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => this.scheduleLayout());
    this._ready = setInterval(() => {
      if (window.kaven && typeof window.kaven.ready === 'function') {
        clearInterval(this._ready);
        this.bridge('ready');
      }
    }, 100);
  }

  componentDidUpdate() {
    this.keepFavAnchor();
    this.paintBlur();
    this._modelElements = null;
    this._hitElements = null;
    this.reconcileNativeHover();
    const detailOpen = this.state.sel !== null;
    const enteringDetail = detailOpen && !this._layoutDetailOpen;
    this._layoutDetailOpen = detailOpen;
    this.scheduleLayout(enteringDetail ? 250 : 0);
  }

  paintBlur() {
    if (!KAVEN_DEMO) return;
    const background = this.bgRef.current;
    if (!background) return;
    const filter = 'blur(' + (this.props.gameBlur ?? 8) + 'px)';
    if (background.style.filter !== filter) background.style.filter = filter;
  }

  trackCardHover(event) {
    if (KAVEN_DEMO || this.state.sel !== null) return;
    const card = node => node && node.nodeType === 1 ? node.closest('[data-kaven-card]') : null;
    const target = card(event.target), related = card(event.relatedTarget);
    if (target !== related && (target || related)) this.scheduleLayout(170);
  }

  installNativeHover() {
    if (KAVEN_DEMO || this._nativeHoverSheet) return;
    const rules = [];
    Array.from(document.styleSheets).forEach(sheet => {
      try {
        Array.from(sheet.cssRules).forEach(rule => {
          if (rule.selectorText && /\.scp[\da-z]+:hover\b/i.test(rule.selectorText)) {
            rules.push(rule.selectorText.replace(/:hover\b/g,'.kaven-native-hover')+'{'+rule.style.cssText+'}');
          }
        });
      } catch (_) {}
    });
    const sheet = document.createElement('style');
    sheet.setAttribute('data-kaven-native-hover','');
    sheet.textContent = rules.join('\n');
    document.head.appendChild(sheet);
    this._nativeHoverSheet = sheet;
  }

  reconcileNativeHover() {
    const previous = this._nativeHoverElement, previousFav = this._nativeFavElement;
    const hover = this._nativeHover;
    let next = null, nextFav = null;
    if (hover && this.wrapRef.current && !(hover.kind === 'card' && this.state.sel !== null)) {
      
      const fav = hover.kind === 'card' && hover.id.indexOf('fav:') === 0, id = fav ? hover.id.slice(4) : hover.id;
      const attribute = hover.kind === 'nav' ? 'data-kaven-nav' : 'data-kaven-card';
      next = Array.from(this.wrapRef.current.querySelectorAll('['+attribute+']')).find(element => element.getAttribute(attribute) === id) || null;
      if (fav && next) nextFav = next.querySelector('[data-kaven-fav]');
    }
    if (previous && previous !== next) previous.classList.remove('kaven-native-hover');
    if (next) next.classList.add('kaven-native-hover');
    if (previousFav && previousFav !== nextFav) previousFav.classList.remove('kaven-native-hover');
    if (nextFav) nextFav.classList.add('kaven-native-hover');
    this._nativeHoverElement = next;
    this._nativeFavElement = nextFav;
  }

  hover(kind,id) {
    if (KAVEN_DEMO) return;
    const next = (kind === 'nav' || kind === 'card') && id !== undefined && id !== null && id !== '' ? {kind,id:String(id)} : null;
    const previous = this._nativeHover;
    if ((!next && !previous) || (next && previous && next.kind === previous.kind && next.id === previous.id)) return;
    this._nativeHover = next;
    this.reconcileNativeHover();
    this.scheduleLayout(170);
  }

  componentWillUnmount() {
    window.removeEventListener('resize', this._resize);
    document.removeEventListener('scroll', this._scroll, true);
    document.removeEventListener('mouseover', this._motion);
    document.removeEventListener('mouseout', this._motion);
    document.removeEventListener('wheel', this._wheel);
    document.removeEventListener('pointerdown', this._pointerDown);
    document.removeEventListener('keydown', this._key);
    if (this._observer) this._observer.disconnect();
    if (this._nativeHoverSheet) this._nativeHoverSheet.remove();
    clearInterval(this._ready);
    clearTimeout(this._errorTimer);
    cancelAnimationFrame(this._layoutFrame);
  }

  bridge(name, ...args) {
    if (window.kaven && typeof window.kaven[name] === 'function') {
      try { window.kaven[name](...args); } catch (error) { console.error('Kaven bridge:', name, error); }
    }
  }

  receive(value) {
    let payload = value;
    if (typeof payload === 'string') {
      try { payload = JSON.parse(payload); } catch (_) { return; }
    }
    if (!payload || typeof payload !== 'object') return;
    
    
    const signature = JSON.stringify(payload);
    if (signature === this._payloadSignature) return;
    this._payloadSignature = signature;
    const incoming = payload.sections || {};
    const sections = {};
    const sectionSignatures = this._sectionSignatures || {};
    const previousSections = this.state.payload && this.state.payload.sections;
    KAVEN_SECTIONS.forEach(section => {
      const input = Array.isArray(incoming[section]) ? incoming[section] : [];
      const sectionSignature = JSON.stringify(input);
      if (previousSections && sectionSignatures[section] === sectionSignature) {
        sections[section] = previousSections[section];
        return;
      }
      sectionSignatures[section] = sectionSignature;
      sections[section] = input.filter(row => row && typeof row === 'object').map(row => {
        const models = kvModels(row.models);
        const model = typeof row.model === 'string' ? row.model : models[0] || '';
        if (model && models.indexOf(model) === -1) models.unshift(model);
        return {...row, id:kvText(row.id), g:kvText(row.g, 'Autres'), n:kvText(row.n),
          d:kvText(row.d), w:Array.isArray(row.w) ? row.w.map(x => kvText(x)) : [],
          model, models, canBuy:row.canBuy !== false && row.id !== undefined && row.id !== null};
      });
    });
    this._sectionSignatures = sectionSignatures;
    payload = {...payload, player:payload.player || {}, sections};
    const current = (sections[this.state.section] || []).find(row => row.id === this.state.sel);
    const selectedModel = current && current.models.indexOf(this.state.selectedModel) !== -1 ? this.state.selectedModel : current ? current.model : '';
    
    
    const favs = this._favsLocal ? this.state.favs : kvFavs(payload.favoris);
    this.setState({payload, sel:current ? current.id : null, selectedModel, favs});
  }

  fit() {
    if (KAVEN_DEMO) return ReferenceComponent.prototype.fit.call(this);
    const wrap = this.wrapRef.current, stage = this.stageRef.current;
    if (!wrap || !stage) return;
    const width = window.innerWidth || document.documentElement.clientWidth;
    const height = window.innerHeight || document.documentElement.clientHeight;
    const size = width + ':' + height;
    if (size === this._fittedSize) return false;
    this._fittedSize = size;
    const scale = Math.min(width / 1920, height / 1080);
    wrap.style.width = width + 'px'; wrap.style.height = height + 'px';
    stage.style.transform = 'scale(' + scale + ')';
    stage.style.left = ((width - 1920 * scale) / 2) + 'px';
    stage.style.top = ((height - 1080 * scale) / 2) + 'px';
    return true;
  }

  resize() {this.cancelScroll();if(this.fit() !== false)this.scheduleLayout();}

  setVisible(visible) {
    const showing = visible !== false;
    if (this._visible === showing) return;
    this._visible = showing;
    this.cancelScroll();
    document.documentElement.classList.toggle('kaven-suspended',!showing);
    if (!showing) {
      this.hover('','');
      if (this._layoutFrame) cancelAnimationFrame(this._layoutFrame);
      this._layoutFrame = 0;this._layoutUntil = 0;
      return;
    }
    
    
    this.fit();this._modelElements = null;this._hitElements = null;this._lastLayout = null;
    this.reportLayout();
    this.scheduleLayout();
  }

  data() {
    if (KAVEN_DEMO) return ReferenceComponent.prototype.data.call(this);
    if (this.state.section === 'profil') return [];
    return this.state.payload ? this.state.payload.sections[this.state.section] || [] : [];
  }

  navigate(section) {
    const id = String(section);
    if (!KAVEN_SECTIONS.includes(id) && id !== 'discord' && id !== 'workshop' && id !== 'profil') return;
    this.cancelScroll();
    if (!KAVEN_DEMO && (id === 'boutique' || id === 'discord' || id === 'workshop' || id === 'regles')) {this.bridge('link',id);return;}
    if (!KAVEN_SECTIONS.includes(id) && id !== 'profil') return;
    this.setState({section:id,sel:null,query:'',error:''});
    if (this.scrollRef.current) this.scrollRef.current.scrollTop = 0;
  }

  select(id) {
    this.cancelScroll();
    if (KAVEN_DEMO) {
      const index = kvNumber(id, -1);
      if (this.data()[index]) this.setState({sel:index});
      return;
    }
    
    const key = String(id);
    if (key.indexOf('fav:') === 0) {this.toggleFav(key.slice(4));return;}
    const row = this.data().find(item => item.id === kvCardId(key));
    if (row && (this.state.sel !== row.id || this.state.error)) this.setState({sel:row.id, selectedModel:row.model, error:''});
  }

  
  
  toggleFav(card) {
    const id = kvCardId(card), favs = this.state.favs.slice(), index = favs.indexOf(id);
    if (this.state.section !== 'metiers' || !/^job:/.test(id)) return;
    if (index !== -1) favs.splice(index, 1);
    else if (favs.length < KV_FAVORIS_MAX) favs.push(id);
    else return;
    this.cancelScroll();
    
    const scroller = this.scrollRef.current, element = this.cardElement(card);
    this._favAnchor = scroller && element && scroller.scrollTop > 0 ? {card:String(card), top:element.getBoundingClientRect().top} : null;
    this._favsLocal = true;
    this.setState({favs});
    this.bridge('favoris', JSON.stringify(favs));
  }

  cardElement(card) {
    const wrap = this.wrapRef.current;
    return wrap ? Array.from(wrap.querySelectorAll('[data-kaven-card]')).find(element => element.getAttribute('data-kaven-card') === String(card)) || null : null;
  }

  keepFavAnchor() {
    const anchor = this._favAnchor, scroller = this.scrollRef.current;
    this._favAnchor = null;
    const element = anchor && scroller ? this.cardElement(anchor.card) : null;
    if (!element) return;
    
    const scale = scroller.offsetHeight > 0 ? scroller.getBoundingClientRect().height / scroller.offsetHeight : 1;
    const shift = (element.getBoundingClientRect().top - anchor.top) / (scale || 1);
    if (Math.abs(shift) >= 1) scroller.scrollTop += shift;
  }

  scroll(delta) {
    const viewport = this.state.sel !== null ? this.detailRef.current : this.scrollRef.current;
    const amount = kvNumber(delta);
    if (!viewport || !amount || this._visible === false) return;
    if (KAVEN_DEMO) {viewport.scrollTop += amount;return;}
    const current = viewport.scrollTop;
    const maximum = Math.max(0,viewport.scrollHeight - viewport.clientHeight);
    let motion = this._scrollMotion && this._scrollMotion.viewport === viewport ? this._scrollMotion : null;
    const reversing = motion && Math.sign(amount) !== Math.sign(motion.target-current);
    const previous = motion && !reversing ? motion.target : current;
    
    
    
    const ahead = Math.max(144,Math.min(320,viewport.clientHeight*.55));
    const target = Math.min(maximum,Math.max(0,current + Math.max(-ahead,Math.min(ahead,previous + amount - current))));
    if (Math.abs(target-current) < .5) {this.cancelScroll();return;}
    if (!motion || reversing) motion = {viewport,target,velocity:0,lastTime:Date.now()};
    motion.target = target;
    this._scrollMotion = motion;
    this._scrollWrite = {viewport,top:current};
    
    
    
    this.advanceScroll(Date.now(),1/120);
    this.scheduleLayout();
  }

  cancelScroll() {this._scrollMotion = null;this._scrollWrite = null;}

  advanceScroll(now, immediateStep) {
    const motion = this._scrollMotion;
    if (!motion) return;
    const maximum = Math.max(0,motion.viewport.scrollHeight-motion.viewport.clientHeight);
    motion.target = Math.min(maximum,motion.target);
    const elapsed = immediateStep || Math.min(.064,Math.max(0,(now-motion.lastTime)/1000));
    motion.lastTime = now;
    if (!elapsed) return;
    const omega = 90, displacement = motion.viewport.scrollTop-motion.target;
    const correction = motion.velocity+omega*displacement, decay = Math.exp(-omega*elapsed);
    const position = motion.target+(displacement+correction*elapsed)*decay;
    motion.velocity = (motion.velocity-omega*correction*elapsed)*decay;
    motion.viewport.scrollTop = Math.min(maximum,Math.max(0,position));
    this._scrollWrite = {viewport:motion.viewport,top:motion.viewport.scrollTop};
    if (Math.abs(motion.target-motion.viewport.scrollTop) < .35) {
      motion.viewport.scrollTop = motion.target;
      this._scrollWrite.top = motion.viewport.scrollTop;
      this._scrollMotion = null;
    }
  }

  onViewportScroll(event) {
    const viewport = event.target;
    if (viewport !== this.scrollRef.current && viewport !== this.detailRef.current) return;
    if (this._scrollMotion && (!this._scrollWrite || viewport !== this._scrollWrite.viewport || Math.abs(viewport.scrollTop-this._scrollWrite.top) > 1)) this.cancelScroll();
    this.scheduleLayout();
  }

  closeDetail() {this.cancelScroll();this.setState({sel:null});}

  
  receiveThumbs(map) {
    if (!map || typeof map !== 'object') return;
    const next = {...this.state.thumbs};
    let changed = false;
    Object.keys(map).forEach(key => {
      const value = map[key];
      if (typeof value === 'string' && /^data:image\/(webp|png|jpeg);base64,/.test(value) && next[key] !== value) {next[key] = value;changed = true;}
    });
    if (changed) this.setState({thumbs:next});
  }

  openEntrepreneur() {
    const jobs = this.state.payload && this.state.payload.sections ? this.state.payload.sections.metiers || [] : [];
    const row = jobs.find(item => /entrepreneur/i.test(item.id) || /entrepreneur/i.test(item.n));
    this.setState({section:'metiers',sel:row ? row.id : null,selectedModel:row ? row.model : '',query:'',error:''});
    if (this.scrollRef.current) this.scrollRef.current.scrollTop = 0;
  }

  escape() {
    if (this.state.sel !== null) this.closeDetail();
    else this.bridge('close');
  }

  showError(message) {
    clearTimeout(this._errorTimer);
    this.setState({error:kvText(message)});
    this._errorTimer = setTimeout(() => this.setState({error:''}), 5500);
  }

  chooseModel(step) {
    const row = this.data().find(item => item.id === this.state.sel);
    if (!row || row.models.length < 2) return;
    const current = Math.max(0, row.models.indexOf(this.state.selectedModel));
    this.setState({selectedModel:row.models[(current + step + row.models.length) % row.models.length]});
  }

  scheduleLayout(duration = 0) {
    if (KAVEN_DEMO || this._visible === false) return;
    this._layoutUntil = Math.max(this._layoutUntil || 0, Date.now() + duration);
    if (this._layoutFrame) return;
    const tick = () => {
      this._layoutFrame = 0;
      this.advanceScroll(Date.now());
      this.reportLayout();
      if (this._scrollMotion || Date.now() < this._layoutUntil) this._layoutFrame = requestAnimationFrame(tick);
    };
    this._layoutFrame = requestAnimationFrame(tick);
  }

  reportLayout() {
    if (KAVEN_DEMO || this._visible === false || !this.wrapRef.current) return;
    const viewport = {w:window.innerWidth, h:window.innerHeight};
    const detailOpen = this.state.sel !== null;
    const rects = [], bounds = new Map(), clips = new Map();
    const hits = {nav:[],cards:[],scroll:null};
    const screen = {left:0, top:0, right:viewport.w, bottom:viewport.h};
    
    
    const boxOf = element => {
      let box = bounds.get(element);
      if (!box) {box = element.getBoundingClientRect();bounds.set(element,box);}
      return box;
    };
    const clipOf = element => {
      if (!element || element === document.body) return screen;
      const cached = clips.get(element);
      if (cached) return cached;
      const parent = clipOf(element.parentElement);
      const style = window.getComputedStyle(element);
      const clipX = /(auto|scroll|hidden|clip)/.test(style.overflowX || style.overflow);
      const clipY = /(auto|scroll|hidden|clip)/.test(style.overflowY || style.overflow);
      let clip = parent;
      if (clipX || clipY) {
        const box = boxOf(element);
        clip = {left:clipX ? Math.max(parent.left,box.left) : parent.left,
          top:clipY ? Math.max(parent.top,box.top) : parent.top,
          right:clipX ? Math.min(parent.right,box.right) : parent.right,
          bottom:clipY ? Math.min(parent.bottom,box.bottom) : parent.bottom};
      }
      clips.set(element,clip);
      return clip;
    };
    const scrollClip = this.scrollRef.current ? clipOf(this.scrollRef.current) : screen;
    
    
    const detailPanel = detailOpen && this.detailRef.current && this.detailRef.current.parentElement;
    const cardRight = detailOpen ? (detailPanel ? boxOf(detailPanel).left : 0) : screen.right;
    if (!this._modelElements) this._modelElements = Array.from(this.wrapRef.current.querySelectorAll('[data-kaven-model]')).map(element => ({
      element,model:element.getAttribute('data-kaven-model'),kind:element.getAttribute('data-kaven-kind'),id:element.getAttribute('data-kaven-id') || ''
    }));
    this._modelElements.forEach(({element,model,kind,id}) => {
      if (!model) return;
      const box = boxOf(element), earlyClip = kind === 'card' ? scrollClip : screen;
      if (box.width < 1 || box.height < 1 || box.right <= earlyClip.left || box.left >= earlyClip.right || box.bottom <= earlyClip.top || box.top >= earlyClip.bottom) return;
      const clip = clipOf(element.parentElement);
      const left = Math.max(box.left,clip.left), top = Math.max(box.top,clip.top);
      const right = Math.min(box.right,clip.right,kind === 'card' ? cardRight : screen.right), bottom = Math.min(box.bottom,clip.bottom);
      if (right - left < 1 || bottom - top < 1 || box.width < 1 || box.height < 1) return;
      rects.push({id, model, kind,
        x:box.left, y:box.top, w:box.width, h:box.height,
        clip:{x:left,y:top,w:right-left,h:bottom-top}});
    });
    if (!this._hitElements) this._hitElements = {
      nav:Array.from(this.wrapRef.current.querySelectorAll('[data-kaven-nav]')).map(element => ({element,id:element.getAttribute('data-kaven-nav')})),
      
      cards:Array.from(this.wrapRef.current.querySelectorAll('[data-kaven-fav]')).map(element => ({element,id:'fav:' + element.getAttribute('data-kaven-fav')}))
        .concat(Array.from(this.wrapRef.current.querySelectorAll('[data-kaven-card]')).map(element => ({element,id:element.getAttribute('data-kaven-card')})))
    };
    const visibleHit = (element,clip) => {
      const box = boxOf(element);
      const left = Math.max(box.left,clip.left), top = Math.max(box.top,clip.top);
      const right = Math.min(box.right,clip.right), bottom = Math.min(box.bottom,clip.bottom);
      return right-left >= 1 && bottom-top >= 1 ? {x:left,y:top,w:right-left,h:bottom-top} : null;
    };
    this._hitElements.nav.forEach(({element,id}) => {
      if (!KAVEN_SECTIONS.includes(id) && id !== 'discord' && id !== 'workshop' && id !== 'profil') return;
      const box = visibleHit(element,clipOf(element.parentElement));
      if (box) hits.nav.push({id,...box});
    });
    if (!detailOpen && ['metiers','entites','armement'].includes(this.state.section) && this.scrollRef.current) {
      const scroller = this.scrollRef.current;
      const scrollBox = boxOf(scroller);
      const width = scroller.offsetWidth > 0 ? scroller.clientWidth*scrollBox.width/scroller.offsetWidth : scrollBox.width;
      const interactiveClip = {...scrollClip,right:Math.min(scrollClip.right,scrollBox.left+width)};
      hits.scroll = visibleHit(scroller,interactiveClip);
      this._hitElements.cards.forEach(({element,id}) => {
        const box = boxOf(element);
        if (box.right <= interactiveClip.left || box.left >= interactiveClip.right || box.bottom <= interactiveClip.top || box.top >= interactiveClip.bottom) return;
        const parentClip = clipOf(element.parentElement);
        const clip = {left:Math.max(parentClip.left,interactiveClip.left),top:Math.max(parentClip.top,interactiveClip.top),right:Math.min(parentClip.right,interactiveClip.right),bottom:Math.min(parentClip.bottom,interactiveClip.bottom)};
        const hit = visibleHit(element,clip);
        if (hit) hits.cards.push({id,...hit});
      });
    }
    const result = JSON.stringify({rects,viewport,detailOpen,hits,section:this.state.section});
    if (result !== this._lastLayout) { this._lastLayout = result; this.bridge('layout', result); }
  }

  renderVals() {
    const common = {demo:KAVEN_DEMO, production:!KAVEN_DEMO,
      scrollRef:this.scrollRef, detailRef:this.detailRef,
      gameBackground:KAVEN_DEMO ? '#07141A' : 'transparent',
      screenVeil:KAVEN_DEMO ? 'radial-gradient(ellipse at 50% 48%,rgba(8,24,32,.18) 0%,rgba(8,24,32,.66) 100%)' : 'transparent',
      panelBackground:KAVEN_DEMO ? 'rgba(15,42,51,.82)' : '#0F2A33',
      detailBackground:KAVEN_DEMO ? 'rgba(15,42,51,.97)' : '#0F2A33',
      panelBackdrop:KAVEN_DEMO ? 'blur(22px)' : 'none',
      detailBackdrop:KAVEN_DEMO ? 'blur(26px)' : 'none',
      veilBackdrop:KAVEN_DEMO ? 'blur(2px)' : 'none',
      contentFilter:'none', catalogueSection:KAVEN_DEMO ? '' : this.state.section,
      error:this.state.error, hasError:!!this.state.error,
      previousModel:() => this.chooseModel(-1), nextModel:() => this.chooseModel(1)};
    if (KAVEN_DEMO) return {...ReferenceComponent.prototype.renderVals.call(this), ...common,
      playerName:'Jean-Michel', playerJob:'Dépanneur', playerLevel:'12', xpWidth:'68%',
      playerModel:'', serverPopulation:'42 / 64', hasModelChoices:false, empty:false};

    const state = this.state, sec = state.section;
    const isJobs = sec === 'metiers', isRules = sec === 'regles', isPoints = sec === 'boutique';
    const src = this.data(), player = state.payload ? state.payload.player : {};
    const query = state.query.trim().toLocaleLowerCase();
    const rows = src.filter(row => !query || (row.n + ' ' + row.g).toLocaleLowerCase().includes(query));
    
    const semInfo = isJobs && state.payload ? state.payload.semaine : null;
    const semRow = semInfo ? src.find(row => row.id === semInfo.id) : null;
    const order = [];
    rows.forEach(row => {if (order.indexOf(row.g) === -1) order.push(row.g);});
    if (isJobs) order.sort((a,b) => {
      const ai = GORDER.indexOf(a), bi = GORDER.indexOf(b);
      return (ai < 0 ? 999 : ai) - (bi < 0 ? 999 : bi);
    });
    const isCurrent = row => !!row.cur || (isJobs && (player.jobId !== undefined ? row.id === String(player.jobId) : row.n === player.job));
    const rowColor = row => /^#[\da-f]{6}$/i.test(row.color || '') ? row.color : isJobs ? GC[row.g] || TQ : TQ;
    const favs = isJobs ? state.favs : [];
    const card = (row, top) => {
      const on = row.id === state.sel, full = isJobs && kvLimited(row) && kvNumber(row.u) >= kvNumber(row.m);
      const sem = !!semRow && row.id === semRow.id, c = sem ? '#FFD166' : rowColor(row);
      const key = (top ? 'top:' : '') + row.id;
      return {id:row.id,card:key,model:row.model,name:row.n,color:c,tint:tint(c),semaine:sem,
        pay:isJobs ? fmt(kvNumber(row.s)) + ' $ / paie' : isRules ? kvText(row.o) : row.p === undefined ? kvText(row.o) : fmt(kvNumber(row.p)) + (isPoints ? ' pts' : ' $'),
        hasSlot:isJobs && kvLimited(row),slot:full ? 'complet' : kvNumber(row.u) + ' / ' + kvNumber(row.m),
        slotColor:full ? '#F8907F' : 'rgba(127,232,220,.75)',cur:isCurrent(row),
        dim:full && !on ? '.55' : '1',vip:!!row.vip,on,vipOff:!on && !!row.vip,off:!on && !row.vip,
        go:() => this.select(row.id),
        
        favOk:isJobs,favOn:favs.indexOf(row.id) !== -1 ? 'oui' : 'non',
        favGo:event => {if (event && event.stopPropagation) event.stopPropagation();this.toggleFav(key);}};
    };
    const groups = order.map(name => {
      const color = rowColor(rows.find(row => row.g === name));
      return {name,color,fade:faint(color),rows:rows.filter(row => row.g === name).map(row => card(row,false))};
    });
    
    const favRows = isJobs && !query && favs.length ? groups.reduce((list,group) => list.concat(rows.filter(row => row.g === group.name && favs.indexOf(row.id) !== -1)),[]) : [];
    if (favRows.length) groups.unshift({name:'Favoris',color:GD,fade:faint(GD),rows:favRows.map(row => card(row,true))});
    const cur = src.find(row => row.id === state.sel);
    let detail = {color:TQ,tint:tint(TQ),faint:faint(TQ),cat:'',name:'',desc:'',vip:false,stats:[],list:[],listLabel:'',
      id:'',model:'',cta:'',ctaBg:'linear-gradient(135deg,#7FE8DC,#22C9BE)',ctaText:'#0F2A33',ctaGlow:'rgba(34,201,190,.4)',
      deltaLabel:'',delta:'',deltaColor:'#7FE8DC',disabled:false};
    if (cur) {
      const color = isJobs ? rowColor(cur) : cur.vip ? GD : TQ;
      const mine = isCurrent(cur), full = isJobs && kvLimited(cur) && kvNumber(cur.u) >= kvNumber(cur.m);
      const levelLocked = isJobs && player.level !== undefined && player.level !== null && kvNumber(cur.l) > kvNumber(player.level);
      const vipLocked = !!cur.vip && (!!cur.vipLock || !player.vip) && (cur.locked || cur.canBuy === false);
      const locked = !!cur.locked || cur.canBuy === false || levelLocked || vipLocked || full || mine;
      detail = {...detail,id:cur.id,model:state.selectedModel || cur.model,color,tint:tint(color),faint:faint(color),
        cat:cur.g,name:cur.n,desc:cur.d,vip:!!cur.vip,list:cur.w.map(t => ({t})),disabled:locked && !isRules && !vipLocked,
        vipLocked,modelBottom:cur.models.length > 1 ? '65px' : '32px'};
      if (isJobs) {
        const delta = kvNumber(cur.s) - kvNumber(player.salary);
        detail.stats = [{k:'Salaire',v:fmt(kvNumber(cur.s)) + ' $',c:'#FFD166'},
          {k:'Places',v:kvLimited(cur) ? kvNumber(cur.u) + ' / ' + cur.m : '∞',c:'#F4F7F3'},
          {k:'Niveau',v:cur.l === undefined || cur.l === null ? '—' : cur.l,c:levelLocked ? '#F8907F' : '#7FE8DC'}];
        detail.listLabel = 'Équipement fourni';
        detail.deltaLabel = mine ? 'Salaire' : 'Écart avec ton métier';
        detail.delta = mine ? fmt(kvNumber(cur.s)) + ' $' : (delta >= 0 ? '+' : '−') + fmt(Math.abs(delta)) + ' $';
        detail.deltaColor = delta >= 0 || mine ? '#7FE8DC' : '#F8907F';
        detail.cta = mine ? 'TON MÉTIER ACTUEL' : vipLocked ? ('AVEC LA ' + kvText(cur.carte, 'Carte Gold')).toLocaleUpperCase() : levelLocked ? 'NIVEAU ' + cur.l + ' REQUIS' : full ? 'AUCUNE PLACE LIBRE' : locked ? kvText(cur.lockReason, 'INDISPONIBLE').toLocaleUpperCase() : cur.vote ? 'LANCER UN VOTE' : 'DEVENIR ' + cur.n.toLocaleUpperCase();
        if (mine) {detail.ctaBg='rgba(127,232,220,.14)';detail.ctaText='#7FE8DC';detail.ctaGlow='rgba(34,201,190,.2)';}
      } else if (isRules) {
        detail.stats = [{k:'Règle',v:String(src.indexOf(cur) + 1).padStart(2,'0'),c:'#7FE8DC'},
          {k:'Sanction',v:kvText(cur.w[0],'—'),c:'#F8907F'},
          {k:'Version',v:kvText(cur.version || (state.payload && state.payload.ruleVersion),'—'),c:'#F4F7F3'}];
        detail.listLabel = cur.w.length ? 'À retenir' : '';
        detail.deltaLabel = 'Règlement du serveur'; detail.delta = ''; detail.cta = "J'AI COMPRIS";
      } else {
        const rawBalance = isPoints ? player.points : player.money;
        const balanceKnown = rawBalance !== undefined && rawBalance !== null;
        const balance = kvNumber(rawBalance), price = kvNumber(cur.p);
        detail.stats = [{k:'Prix',v:cur.p === undefined ? '—' : fmt(price) + (isPoints ? ' pts' : ' $'),c:'#FFD166'},
          {k:'Limite',v:kvText(cur.o,'—'),c:'#F4F7F3'},
          {k:isPoints ? 'Tes points' : 'Ton argent',v:balanceKnown ? fmt(balance) + (isPoints ? '' : ' $') : '—',c:'#7FE8DC'}];
        detail.listLabel = 'Détails';detail.deltaLabel = isPoints ? 'Après échange' : 'Après achat';
        detail.delta = cur.p === undefined || !balanceKnown ? '—' : fmt(Math.max(0,balance-price)) + (isPoints ? ' pts' : ' $');
        detail.deltaColor = balanceKnown && balance-price < 0 ? '#F8907F' : '#7FE8DC';
        detail.cta = vipLocked ? ('AVEC LA ' + kvText(cur.carte, 'Carte Gold')).toLocaleUpperCase() : (kvText(cur.cta) || (locked ? kvText(cur.lockReason, 'INDISPONIBLE') : isPoints ? 'ÉCHANGER' : 'ACHETER')).toLocaleUpperCase();
      }
      if ((vipLocked || levelLocked) && !mine) {detail.ctaBg='linear-gradient(135deg,#FFE29A,#FFD166)';detail.ctaGlow='rgba(255,209,102,.4)';}
      else if (locked && !mine && !isRules) {detail.ctaBg='rgba(240,106,90,.2)';detail.ctaText='#F8907F';detail.ctaGlow='rgba(240,106,90,.25)';}
    }
    const titles = {profil:['Profil','Ce que la ville sait de toi'],metiers:['Métiers','Choisis ta vie à Kaven'],entites:['Entités','Limite par joueur indiquée'],
      armement:['Armement',"Cargaisons, armes à l'unité, munitions"],boutique:['Boutique','Payable en Kristaux'],
      regles:['Règlement','Lu en deux minutes, valable pour tous']}[sec];
    const nav = ['metiers','entites','armement','boutique'].map((id,index) => ({id,label:['Métiers','Entités','Armement','Boutique'][index],on:sec===id,off:sec!==id,go:() => this.navigate(id)}));
    const links = [{id:'discord',label:'Discord'},{id:'workshop',label:'Workshop'},{id:'regles',label:'Règlement'}].map(link => ({...link,on:sec===link.id,off:sec!==link.id,go:() => this.navigate(link.id)}));
    const modelIndex = cur ? Math.max(0,cur.models.indexOf(state.selectedModel || cur.model)) : 0;
    const isProfile = sec === 'profil';
    const profile = kvProfile(state.payload && state.payload.profile, state.thumbs, () => this.openEntrepreneur());
    return {...common,wrapRef:this.wrapRef,stageRef:this.stageRef,bgRef:this.bgRef,nav,links,groups,detail,open:!!cur,
      p:profile,profileActive:isProfile,profileDisplay:isProfile ? 'flex' : 'none',catalogueDisplay:isProfile ? 'none' : 'flex',
      goProfile:() => this.navigate('profil'),
      cardBackground:isProfile ? 'linear-gradient(135deg,rgba(34,201,190,.30),rgba(15,42,51,.70) 70%)' : 'rgba(15,42,51,.62)',
      cardBorder:isProfile ? '#7FE8DC' : 'rgba(127,232,220,.22)',
      cardShadow:isProfile ? '0 4px 0 #0F2A33,0 10px 24px rgba(34,201,190,.30)' : 'none',
      title:titles[0],subtitle:titles[1],query:state.query,onQuery:event => this.setState({query:event.target.value}),
      onCloseDetail:() => this.closeDetail(),onClose:() => {this.cancelScroll();this.bridge('close');},
      onConfirm:() => {if(!cur)return;if(isRules){this.closeDetail();return;}if(detail.vipLocked){this.bridge('link','boutique');return;}if(detail.disabled&&!cur.clic){if(cur.lockReason)this.showError(cur.lockReason);return;}this.bridge('action',cur.id,state.selectedModel || cur.model || '');},
      playerName:kvText(player.name,'Chargement…'),playerJob:kvText(player.job),playerLevel:player.level === undefined || player.level === null ? '—' : player.level,
      playerModel:kvText(player.model),xpWidth:Math.min(100,Math.max(0,kvNumber(player.xpNext) > 0 ? kvNumber(player.xp) / kvNumber(player.xpNext) * 100 : 0)) + '%',
      serverPopulation:state.payload ? kvNumber(state.payload.players) + ' / ' + kvNumber(state.payload.maxPlayers) : '… / …',
      hasModelChoices:!!cur && cur.models.length > 1,modelChoiceLabel:cur ? 'Apparence ' + (modelIndex + 1) + ' / ' + cur.models.length : '',
      empty:rows.length === 0,emptyText:!state.payload ? 'Chargement du serveur…' : query ? 'Aucun résultat pour cette recherche.' : 'Aucun élément disponible dans cette section.'};
  }
}

</script>
</body>
</html>
]=]

