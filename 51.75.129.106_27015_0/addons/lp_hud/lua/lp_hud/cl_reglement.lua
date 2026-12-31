-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/cl_reglement.lua
-- Lecture seule de la page officielle dans le F4. Conserver la page d’origine
-- si le site ne fournit plus la structure attendue. Aucune passerelle JS vers Lua.
local css = [==[
html,body{margin:0!important;padding:0!important;height:100%!important;overflow:hidden!important;background:#0b1428!important}
body>*:not(#lpReader){display:none!important}
#lpReader{position:fixed;inset:0;top:0;bottom:0;left:0;right:0;color:#f3efe3;background:#0b1428;font:16px/1.5 "LP Manrope Medium","Segoe UI",Arial,sans-serif;text-align:left}
#lpReader *{box-sizing:border-box}
#lpReader ::-webkit-scrollbar{width:7px;height:7px}
#lpReader ::-webkit-scrollbar-thumb{background:#324362;border-radius:8px}
#lpReader button,#lpReader input{font:inherit;color:inherit;text-align:left;outline:none}
#lpReader button{cursor:pointer;background:none;border:0}
#lpReader button:focus-visible,#lpReader a:focus-visible{outline:2px solid #dcb771;outline-offset:-2px}
#lpReader .side,#lpReader .view{position:absolute;top:0;bottom:0;overflow:auto}
#lpReader .side{width:24%;background:#101d35;border:1px solid #263755;border-radius:17px;padding:1.15em}
#lpReader .view{left:24%;right:0;padding:0.6em 1.65em 2em 2.2em}
#lpReader h1,#lpReader h2,#lpReader h3,#lpReader h4,#lpReader p{margin:0}
#lpReader h1{font-size:1.48em;letter-spacing:-.02em;margin:0 0 .58em .14em}
#lpReader .search{position:relative;margin:0 0 1em}
#lpReader .search svg{position:absolute;left:1em;top:.94em;width:1em;height:1em;stroke:#9faec4;fill:none;stroke-width:2}
#lpReader input{width:100%;font-size:.95em;border:1px solid #304464;border-radius:10px;padding:.65em .5em .65em 2.65em;background:#09152a;height:3em}
#lpReader input:focus{border-color:#cfaa68}
#lpReader input::placeholder{color:#9eabc2}
#lpReader .navitem{width:100%;display:block;border-radius:9px;padding:.74em .7em .74em 3.2em;color:#c6d1e4;font-size:.94em;line-height:1.28;position:relative;margin:2px 0}
#lpReader .navitem b{position:absolute;left:.7em;color:#9aabc5;text-align:center;width:1.8em;font-size:.91em}
#lpReader .navitem:hover{background:#1b2c48;color:white}
#lpReader .navitem.selected{color:#f3d9a6;background:#353238;font-weight:700}
#lpReader .selected b{color:#edc47a}
#lpReader .eyebrow{color:#dcb771;font-size:.76em;letter-spacing:.13em;font-weight:700;text-transform:uppercase}
#lpReader .side .eyebrow{margin:1.2em .8em .65em;border-top:1px solid #293958;padding-top:1.25em}
#lpReader h2{font-size:2em;line-height:1.2;letter-spacing:-.025em;margin:.22em 0}
#lpReader .intro,#lpReader .desc{color:#b4c1d7;max-width:65em}
#lpReader .intro{margin-bottom:1.1em}
#lpReader .cards{display:flex;flex-wrap:wrap;margin:0 -.4em}
#lpReader .tile{display:block;width:calc(50% - .8em);margin:.4em;position:relative;background:#131f37;border:1px solid #283955;border-radius:14px;padding:1em 2.15em 1em 4.65em;color:#f3efe3;text-decoration:none}
#lpReader .tile:after{content:"›";position:absolute;right:.78em;top:50%;margin-top:-.85em;font-size:1.5em;color:#8796b3}
#lpReader .tile:hover{background:#1a2a46;border-color:#bc995e}
#lpReader .tile:hover:after{color:#edc47a}
#lpReader .tile strong{display:block;font-size:1.04em;margin-bottom:.3em}
#lpReader .tile .desc{display:block;font-size:.94em;line-height:1.45}
#lpReader .emblem{position:absolute;top:1.1em;left:1em;width:2.65em;height:2.65em;background:#342f2b;border-radius:11px;text-align:center;color:#e3be7b}
#lpReader .emblem svg{width:1.5em;height:1.5em;margin-top:.56em;fill:none;stroke:currentColor;stroke-width:1.65;stroke-linecap:round;stroke-linejoin:round}
#lpReader .warning{background:#211f25;border-left:3px solid #d1ab66;border-radius:0 12px 12px 0;color:#d4ced0;padding:.85em 1.2em;margin-top:1em;font-size:.93em}
#lpReader .warning strong{display:block;color:#eac98d;margin-bottom:.24em}
#lpReader h3{margin:1.2em 0 .55em;font-size:1.26em}
#lpReader .n{color:#dbb980;margin-right:.6em}
#lpReader .question{padding-left:1.15em}
#lpReader .go,#lpReader .jump{display:block;color:#e5c084;font-size:.9em;margin-top:.5em}
#lpReader article{border:1px solid #263854;border-radius:13px;margin:0 0 .85em;padding:1.1em 1.45em;background:#121f37;color:#c6d1e4;overflow-wrap:break-word}
#lpReader article.focus{border-color:#d6b170;background:#1a2b47}
#lpReader h4{color:#f3efe3;font-size:1.13em;margin-bottom:.5em}
#lpReader h4 a{color:#e6c382;margin-right:.7em;text-decoration:none}
#lpReader article p+p{margin-top:.65em}
#lpReader ul{margin:.45em 0 0;padding-left:1.2em}
#lpReader li{margin:.28em 0}
#lpReader .tbl{overflow:auto}
#lpReader table{border-collapse:collapse;width:100%;font-size:.94em}
#lpReader th,#lpReader td{border:1px solid #354566;padding:.65em}
#lpReader th{background:#1d304d;color:#f3efe3}
#lpReader .pill{color:#f2c784}
#lpReader .ok{color:#96e1b5}
#lpReader .props{display:flex;margin-top:.6em}
#lpReader .props>div{margin-right:2em}
#lpReader .props strong{display:block;color:#edc47a;font-size:1.5em}
#lpReader .jump{padding:0 0 .6em;margin-top:0;font-weight:600}
#lpReader .jump:hover{text-decoration:underline}
@media(min-width:1900px){#lpReader{font-size:19px}}
@media(max-width:1350px){#lpReader{font-size:14px}#lpReader .side{width:26%}#lpReader .view{left:26%;padding:0 1.2em}}
@media(max-width:980px){#lpReader .tile{width:100%}#lpReader .side{width:30%;padding:.7em}#lpReader .view{left:30%}#lpReader .navitem{font-size:.88em}}
@media(max-width:650px){#lpReader .side,#lpReader .view{left:0;width:100%}#lpReader .side{bottom:65%}#lpReader .view{top:37%}#lpReader .side h1{display:none}}
]==]

local lecteur = [==[
(function () {
    if (location.protocol !== "https:" || location.hostname !== "libertyparis-rp.fr" ||
        location.pathname.replace(/\/$/, "") !== "/reglement" || document.getElementById("lpReader")) return;
    var source = document.querySelector("main .lp");
    if (!source || !source.querySelector(".gold a") || !source.querySelector(".part article")) return;
    function each(parent, selector, fn) {
        Array.prototype.forEach.call(parent.querySelectorAll(selector), fn);
    }
    function text(el, key) {
        var item = el.querySelector(key);
        return item ? item.textContent.trim() : "";
    }
    function plain(str) { return str.replace(/^[^A-Za-zÀ-ÿ0-9]+/, ""); }
    function node(parent, tag, cls, value) {
        var el = document.createElement(tag);
        el.className = cls;
        if (value) el.textContent = value;
        parent.appendChild(el);
        return el;
    }
    function normalize(str) {
        str = str.toLowerCase().replace(/[’']/g," ");
        return str.normalize ? str.normalize("NFD").replace(/[\u0300-\u036f]/g,"") : str;
    }

    var chapters = [], rules = [], index = {};
    each(source, ".part", function (part, i) {
        var chapter = {name:text(part, "summary strong"), subtitle:text(part, ".sg"),
            label:text(part, ".sn"), id:i+2, body:part.querySelector(".body")};
        chapters.push(chapter);
        var group = "";
        each(chapter.body, "h3,article", function (el) {
            if (el.tagName === "H3") { group = el.textContent; return; }
            var item = {id:el.id, el:el, chapter:chapter, terms:normalize(chapter.name+" "+group+" "+el.textContent)};
            index[el.id] = item;
            rules.push(item);
        });
    });

    var root = document.createElement("div");
    root.id = "lpReader";
    var side = node(root, "div", "side");
    node(side, "h1", "", "Règlement");
    var search = node(side, "div", "search");
    search.innerHTML = '<svg viewBox="0 0 24 24"><circle cx="10" cy="10" r="7"/><path d="M15 15L22 22"/></svg>';
    var input = node(search, "input", "");
    input.type = "search";
    input.placeholder = "Rechercher une règle";
    input.setAttribute("aria-label", input.placeholder);
    var view = node(root, "div", "view");
    var buttons = [], previous, page = 0;
    function nav(title, mark) {
        var id = buttons.length, btn = node(side, "button", "navitem");
        node(btn, "b", "", mark);
        node(btn, "span", "", title);
        btn.onclick = function () { input.value = ""; show(id); };
        buttons.push(btn);
    }
    nav("L’essentiel", "★");
    nav("Questions fréquentes", "?");
    node(side, "div", "eyebrow", "Chapitres");
    chapters.forEach(function (ch, i) { nav(ch.name, ("0"+(i+1)).slice(-2)); });

    function header(tag, title, below) {
        node(view, "div", "eyebrow", tag);
        node(view, "h2", "", title);
        node(view, "p", "intro", below);
    }
    function focusRule(article) {
        each(view,"article.focus",function (el) { el.className = ""; });
        article.className = "focus";
        view.scrollTop = Math.max(0, article.offsetTop - 12);
    }
    function openRule(item) {
        previous = {id:page, query:input.value, y:view.scrollTop};
        input.value = "";
        show(item.chapter.id, item.id);
    }
    function addRule(el, destination, results) {
        var copy = el.cloneNode(true);
        copy.removeAttribute("id");
        var link = copy.querySelector("h4 a");
        if (link) link.onclick = function (e) {
            e.preventDefault();
            if (results) openRule(index[el.id]); else focusRule(copy);
        };
        if (results) {
            var jump = node(copy, "button", "jump", "Voir le chapitre →");
            jump.onclick = function () { openRule(index[el.id]); };
        }
        destination.appendChild(copy);
        return copy;
    }
    var symbols = [
        "M12 21S2 15 2 8a5 5 0 0 1 10-1A5 5 0 0 1 22 8c0 7-10 13-10 13Z",
        "M16 8a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21a8 7 0 0 1 16 0",
        "M20 12a8 8 0 1 1-16 0 8 8 0 1 1 16 0M2 12h5m10 0h5M12 2v5m0 10v5M5 5l14 14",
        "M3 11a9 9 0 1 1 3 8M3 5v6h6M12 7v5l3 2",
        "M2 12Q12 -3 22 12Q12 27 2 12ZM15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0M3 3l18 18",
        "M12 2l8 3v6q0 7-8 11Q4 18 4 11V5ZM8 12l3 3 5-6",
        "M21 12a9 9 0 1 1-18 0 9 9 0 1 1 18 0M6 6l12 12",
        "M3 13v-2a9 9 0 0 1 18 0v5q0 5-7 5M3 11h4v6H3ZM17 11h4v6h-4Z"
    ];
    function card(grid, a, i, faq) {
        var btn = node(grid, "button", faq ? "tile question" : "tile");
        if (!faq) {
            var icon = node(btn, "span", "emblem");
            if (symbols[i]) icon.innerHTML = '<svg viewBox="0 0 24 24"><path d="'+symbols[i]+'"/></svg>';
            else icon.textContent = i+1;
        }
        node(btn, "strong", "", text(a, "strong"));
        node(btn, "span", "desc", text(a, faq ? ".ans" : "small"));
        if (faq) node(btn, "span", "go", text(a, ".go"));
        var item = index[a.getAttribute("href").slice(1)];
        btn.onclick = function () { if (item) openRule(item); };
    }
    function show(id, focus) {
        page = id;
        view.textContent = "";
        buttons.forEach(function(btn,i) { btn.className = "navitem"+(i===id ? " selected" : ""); });
        var target, grid;
        if (focus && previous) {
            var back = previous;
            node(view,"button","jump","← Retour").onclick = function () {
                input.value = back.query; show(back.id); view.scrollTop = back.y;
            };
        }
        if (id === 0) {
            header("Liberty Paris  /  Semi-Serious RP", plain(text(source, "h2.t")), text(source, ".sub2"));
            grid = node(view, "div", "cards");
            each(source, ".gold a", function(a,i) { card(grid,a,i,false); });
            var warning = source.querySelector(".warn");
            if (warning) {
                var note = warning.cloneNode(true);
                note.className = "warning";
                var title = note.querySelector("strong");
                if (title) title.textContent = plain(title.textContent);
                view.appendChild(note);
            }
        } else if (id === 1) {
            header("Liberty Paris", "Questions fréquentes", "Sélectionne une question pour lire la règle complète.");
            each(source, ".fg,.faq", function (el) {
                if (el.classList.contains("fg")) node(view,"h3","",plain(el.textContent));
                else {
                    grid = node(view, "div", "cards");
                    each(el, "a", function (a,i) { card(grid,a,i,true); });
                }
            });
        } else if (id === -1) {
            var words = normalize(input.value.trim()).split(/\s+/);
            var matches = rules.filter(function (r) {
                return words.every(function (w) { return r.terms.indexOf(w) !== -1; });
            });
            header("Recherche", matches.length+" résultat"+(matches.length>1 ? "s" : ""),
                matches.length ? "" : "Essaie un autre mot ou un numéro de règle.");
            matches.forEach(function (r) { addRule(r.el,view,true); });
        } else {
            var chapter = chapters[id-2];
            header(chapter.label, chapter.name, chapter.subtitle);
            each(chapter.body, "h3,article", function (el) {
                if (el.tagName === "H3") view.appendChild(el.cloneNode(true));
                else {
                    var article = addRule(el,view,false);
                    if (el.id === focus) target = article;
                }
            });
        }
        view.scrollTop = 0;
        if (target) focusRule(target);
    }
    input.oninput = function () { show(input.value.trim() ? -1 : 0); };
    document.addEventListener("keydown", function(e) {
        if ((e.ctrlKey || e.metaKey) && e.keyCode === 70) {
            e.preventDefault(); input.focus(); input.select();
        }
    });
    show(0);
    var style = document.createElement("style");
    style.textContent = __CSS__;
    document.head.appendChild(style);
    document.body.appendChild(root);
    window.scrollTo(0,0);
})();
]==]

-- Généré une seule fois au chargement du HUD.
LPHud.ReglementJS = lecteur:gsub("__CSS__", function()
    return string.format("%q", (css:gsub("[\r\n]", " ")))
end)

