-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_f4_current/40-f4-web-008.lua

KAVEN = KAVEN or {}
KAVEN.F4WebParts = KAVEN.F4WebParts or {}
KAVEN.F4WebParts[8] = [=[
    };
  }

  
  var StreamableLogic = class {
    constructor(props) {
      __publicField(this, "props");
      __publicField(this, "state", {});
       
      __publicField(this, "__host");
      this.props = props || {};
    }
    setState(update, cb) {
      this.__host && this.__host.__setLogicState(update, cb);
    }
    forceUpdate() {
      this.__host && this.__host.forceUpdate();
    }
    componentDidMount() {
    }
    componentDidUpdate(_prevProps) {
    }
    componentWillUnmount() {
    }
     
    renderVals() {
      return {};
    }
  };
  function evalDcLogic(src) {
    
    const fn = new Function(
      "DCLogic",
      "StreamableLogic",
      "React",
      src + '\n;return (typeof Component!=="undefined"&&Component)||undefined;'
    );
    return fn(StreamableLogic, StreamableLogic, getReact());
  }

  
  function shallowEqual(a, b) {
    if (!b) return false;
    const ak = Object.keys(a).filter((k) => k !== "children");
    const bk = Object.keys(b).filter((k) => k !== "children");
    if (ak.length !== bk.length) return false;
    for (const k of ak) if (a[k] !== b[k]) return false;
    return true;
  }
  function Placeholder({
    name,
    hintSize,
    streaming,
    error
  }) {
    const [w, hgt] = (hintSize || "100%,60px").split(",");
    return h(
      "div",
      {
        className: "sc-placeholder" + (streaming ? " sc-streaming" : ""),
        style: { width: w.trim(), height: hgt && hgt.trim() },
        title: name
      },
      error ? h(
        "div",
        { className: "sc-placeholder-error" },
        (name ? name + ": " : "") + error
      ) : null
    );
  }
  function hintToMin(hint) {
    if (!hint) return void 0;
    const [w, hgt] = hint.split(",");
    return { minWidth: w.trim(), minHeight: hgt && hgt.trim() };
  }
  function createComponentFactory(registry, ensureFetched) {
    const React = getReact();
    const AncestorContext = React.createContext([]);
    class StreamableComponent extends React.Component {
      constructor(props) {
        super(props);
        __publicField(this, "__name");
        __publicField(this, "__sub");
        __publicField(this, "__needsDidMount", false);
        

        __publicField(this, "__streamingNow", false);
        __publicField(this, "__htmlStreamingNow", false);
        

        __publicField(this, "__failedLogic", null);
        __publicField(this, "__failedUserProps", null);
        __publicField(this, "__failedVer", -1);
        

        __publicField(this, "__ctorError", null);
        __publicField(this, "logic");
        this.__name = props.__name;
        this.state = { __v: 0, __err: null };
        this.__sub = () => {
          if (this.state.__err) this.setState({ __err: null });
          this.forceUpdate();
        };
        this.__makeLogic(registry.get(this.__name).Logic, null);
        ensureFetched(this.__name);
      }
      

      static getDerivedStateFromError(e) {
        return { __err: e instanceof Error && e.message ? e.message : String(e) };
      }
      componentDidCatch(e, info) {
        console.error(
          "[dc-runtime] render error in <" + this.__name + ">:",
          e,
          info?.componentStack || ""
        );
      }
      

      __makeLogic(Logic, prevState) {
        const L = Logic || StreamableLogic;
        try {
          this.logic = new L(this.__userProps());
          this.__failedLogic = null;
          this.__failedUserProps = null;
          this.__ctorError = null;
        } catch (e) {
          console.error(e);
          this.__failedLogic = Logic;
          this.__failedUserProps = this.__userProps();
          this.__failedVer = registry.get(this.__name).ver;
          this.__ctorError = this.__name + ": " + (e instanceof Error && e.message ? e.message : String(e));
          this.logic = new StreamableLogic(
            this.__userProps()
          );
        }
        this.logic.__host = this;
        if (prevState)
          this.logic.state = { ...this.logic.state || {}, ...prevState };
      }
      

      __userProps() {
        const { __name, __hintSize, __tplId, __hostStyle, ...rest } = this.props;
        return rest;
      }
      __setLogicState(update, cb) {
        const prev = this.logic.state;
        const patch = typeof update === "function" ? update(prev) : update;
        this.logic.state = { ...prev, ...patch };
        this.setState((s) => ({ __v: s.__v + 1 }), cb);
      }
      

      __reconcileLogic() {
        const r = registry.get(this.__name);
        const Next = r.Logic;
        const Cur = this.logic.constructor;
        if (Next === Cur || !Next && Cur === StreamableLogic || Next === this.__failedLogic && r.ver === this.__failedVer && shallowEqual(this.__userProps(), this.__failedUserProps)) {
          return;
        }
        if (!this.__needsDidMount) {
          try {
            this.logic.componentWillUnmount();
          } catch (e) {
            console.error(e);
          }
        }
        this.__makeLogic(Next, this.logic.state);
        this.__needsDidMount = true;
      }
      componentDidMount() {
        registry.get(this.__name).subs.add(this.__sub);
        try {
          this.logic.componentDidMount();
        } catch (e) {
          console.error(e);
        }
      }
      componentDidUpdate(prevProps) {
        this.logic.props = this.__userProps();
        if (this.__needsDidMount) {
          if (this.state.__err || !registry.get(this.__name).tpl) return;
          this.__needsDidMount = false;
          try {
            this.logic.componentDidMount();
          } catch (e) {
            console.error(e);
          }
        } else {
          try {
            this.logic.componentDidUpdate(prevProps);
          } catch (e) {
            console.error(e);
          }
        }
      }
      componentWillUnmount() {
        registry.get(this.__name).subs.delete(this.__sub);
        if (!this.__needsDidMount) {
          try {
            this.logic.componentWillUnmount();
          } catch (e) {
            console.error(e);
          }
        }
      }
      render() {
        const r = registry.get(this.__name);
        const cls = "sc-host" + (r.htmlStreaming ? " sc-streaming-html" : "") + (r.jsStreaming ? " sc-streaming-js" : "");
        const hintStyle = r.htmlStreaming ? hintToMin(this.props.__hintSize) : void 0;
        const hostStyle = this.props.__hostStyle || hintStyle ? { ...hintStyle || {}, ...this.props.__hostStyle || {} } : void 0;
        const hostBase = {
          className: cls,
          style: hostStyle,
          "data-sc-name": this.__name,
          "data-dc-tpl": this.props.__tplId
        };
        const chain = Array.isArray(this.context) ? this.context : [];
        if (chain.includes(this.__name)) {
          const cycle = [
            ...chain.slice(chain.indexOf(this.__name)),
            this.__name
          ].join(" \u2192 ");
          return h(
            "div",
            { ...hostBase, className: cls + " sc-has-error" },
            h(Placeholder, {
              name: this.__name,
              hintSize: this.props.__hintSize,
              error: "circular import: " + cycle
            })
          );
        }
        if (this.state.__err) {
          return h(
            "div",
            { ...hostBase, className: cls + " sc-has-error" },
            h(
              "div",
              { className: "sc-logic-error", "data-omelette-chrome": "" },
              this.__name + ": " + this.state.__err
            ),
            h(Placeholder, {
              name: this.__name,
              hintSize: this.props.__hintSize,
              error: this.state.__err
            })
          );
        }
        this.__reconcileLogic();
        if (!r.tpl) {
          return h(
            "div",
            hostBase,
            h(Placeholder, { name: this.__name, hintSize: this.props.__hintSize })
          );
        }
        const userProps = this.__userProps();
        this.logic.props = userProps;
        let vals = userProps;
        let renderErr = r.logicError || this.__ctorError;
        try {
          vals = { ...userProps, ...this.logic.renderVals() || {} };
        } catch (e) {
          console.error(e);
          renderErr = this.__name + ".renderVals(): " + (e instanceof Error && e.message ? e.message : String(e));
        }
        this.__streamingNow = !!(r.htmlStreaming || r.jsStreaming);
        this.__htmlStreamingNow = !!r.htmlStreaming;
        return h(
          "div",
          { ...hostBase, className: cls + (renderErr ? " sc-has-error" : "") },
          renderErr && h(
            "div",
            { className: "sc-logic-error", "data-omelette-chrome": "" },
            renderErr
          ),
          h(
            AncestorContext.Provider,
            { value: [...chain, this.__name] },
            r.tpl(vals, this)
          )
        );
      }
    }
    __publicField(StreamableComponent, "contextType", AncestorContext);
    const named =   new Map();
    function getDC(name) {
      const hit = named.get(name);
      if (hit) return hit;
      function Dispatcher(p) {
        const [, setTick] = React.useState(0);
        React.useEffect(() => {
          const sub = () => setTick((n) => n + 1);
          registry.get(name).subs.add(sub);
          return () => {
            registry.get(name).subs.delete(sub);
          };
        }, []);
        ensureFetched(name);
        return h(StreamableComponent, { ...p, __name: name });
      }
      Dispatcher.displayName = name;
      named.set(name, Dispatcher);
      return Dispatcher;
    }
    return {
      getDC,
      StreamableComponent
    };
  }

  
  function bundledBlob(url) {
    const blobs = window.__resourceBlobs;
    const b = blobs ? blobs[url.split("#")[0]] : void 0;
    return b instanceof Blob ? b : null;
  }

  
  var REACT_URL = "https://unpkg.com/react@18.3.1/umd/react.production.min.js";
  var REACT_SRI = "sha384-DGyLxAyjq0f9SPpVevD6IgztCFlnMF6oW/XQGmfe+IsZ8TqEiDrcHkMLKI6fiB/Z";
  var REACT_DOM_URL = "https://unpkg.com/react-dom@18.3.1/umd/react-dom.production.min.js";
  var REACT_DOM_SRI = "sha384-gTGxhz21lVGYNMcdJOyq01Edg0jhn/c22nsx0kyqP0TxaV5WVdsSH1fSDUf5YJj1";
  var BABEL_URL = "https://unpkg.com/@babel/standalone@7.29.0/babel.min.js";
  var BABEL_SRI = "sha384-m08KidiNqLdpJqLq95G/LEi8Qvjl/xUYll3QILypMoQ65QorJ9Lvtp2RXYGBFj1y";
  function cdnScriptFor(url, sri) {
    const res = window.__resources;
    const v = res ? res[url] : void 0;
    return typeof v === "string" && v ? { src: v } : { src: url, integrity: sri };
  }

  
  var isCustomElementName = (n) => !n.includes(".") && n.includes("-");
  function isRenderableType(g) {
    if (typeof g === "function") return !isElementClass(g);
    return typeof g === "object" && g !== null && typeof g.$$typeof === "symbol";
  }
  function resolveDottedPath(root, name) {
    let cur = root;
    for (const seg of name.split(".")) {
      if (cur == null) return void 0;
      cur = cur[seg];
    }
    return cur;
  }
  var GLOBAL_POLL_INTERVAL_MS = 50;
  var GLOBAL_POLL_TIMEOUT_MS = 3e4;
  function createExternalModules(onResolved) {
    const cache =   new Map();
    let babelLoading = null;
    const reportedMissing =   new Map();
    const polling =   new Set();
    function ensureBabel() {
      if (window.Babel) return Promise.resolve();
      if (babelLoading) return babelLoading;
      const babel = cdnScriptFor(BABEL_URL, BABEL_SRI);
      babelLoading = new Promise((res, rej) => {
        const s = document.createElement("script");
        s.src = babel.src;
        if (babel.integrity) {
          s.integrity = babel.integrity;
          s.crossOrigin = "anonymous";
        }
        s.onload = () => res();
        s.onerror = rej;
        document.head.appendChild(s);
      });
      return babelLoading;
    }
    const pending =   new Map();
    function load(kind, url, after) {
      const existing = pending.get(url);
      if (existing) return existing;
      cache.set(url, null);
      console.info("[dc-runtime] x-import: loading", url, "(" + kind + ")");
      const ready = Promise.all([
        kind === "jsx" ? ensureBabel() : Promise.resolve(),
        after ?? Promise.resolve()
      ]);
      const p = ready.then(() => {
        const pre = bundledBlob(url);
        if (pre) return pre.text();
        return fetch(url).then((r) => {
          if (!r.ok) throw new Error("HTTP " + r.status);
          return r.text();
        });
      }).then((src) => {
        const code = kind === "jsx" ? window.Babel.transform(src, {
          filename: url,
          presets: ["react", "typescript"]
        }).code : src;
        const module = { exports: {} };
        const before = new Set(Object.keys(window));
        
        new Function("React", "module", "exports", "require", code)(
          getReact(),
          module,
          module.exports,
          () => ({})
        );
        const globals = {};
        for (const k of Object.keys(window)) {
          if (!before.has(k) && typeof window[k] === "function") {
            globals[k] = window[k];
          }
        }
        cache.set(url, { mod: module.exports, globals });
        console.info(
          "[dc-runtime] x-import: loaded",
          url,
          "\u2014 exports:",
          Object.keys(module.exports),
          "window globals:",
          Object.keys(globals)
        );
        onResolved();
      }).catch((e) => {
        cache.set(url, {
          mod: {},
          globals: {},
          error: "failed to load: " + (e instanceof Error && e.message ? e.message : String(e))
        });
        console.error(
          "[dc-runtime] x-import: FAILED to load",
          url,
          "(" + kind + ")",
          e
        );
        onResolved();
      });
      pending.set(url, p);
      return p;
    }
    function resolve2(url, name) {
      const entry = cache.get(url);
      if (!entry) return null;
      const { mod, globals } = entry;
      const C = mod && mod[name] || globals && globals[name] || typeof window !== "undefined" && window[name] || mod && mod.default;
      if (typeof C === "function") return C;
      const key = url + "\0" + name;
      if (!reportedMissing.has(key)) {
        reportedMissing.set(
          key,
          entry.error || 'no export named "' + name + '" (has: ' + Object.keys(mod).join(", ") + ")"
        );
        console.error(
          "[dc-runtime] x-import: module",
          url,
          "loaded but has no component named",
          JSON.stringify(name),
          "\u2014 available exports:",
          Object.keys(mod),
          "window globals:",
          Object.keys(globals),
          ". The module must `module.exports = {" + name + "}` or set `window." + name + "`."
        );
      }
      return null;
    }
    function waitForGlobal(name) {
      if (polling.has(name)) return;
      polling.add(name);
      const started = Date.now();
      const isCE = isCustomElementName(name);
      const tick = () => {
        const found = isCE ? customElements.get(name) : isRenderableType(resolveDottedPath(window, name));
        if (found) {
          polling.delete(name);
          onResolved();
          return;
        }
        if (Date.now() - started >= GLOBAL_POLL_TIMEOUT_MS) {
          console.warn(
            "[dc-runtime] x-import: global",
            JSON.stringify(name),
            "never appeared on window after " + GLOBAL_POLL_TIMEOUT_MS + "ms"
          );
          return;
        }
        setTimeout(tick, GLOBAL_POLL_INTERVAL_MS);
      };
      setTimeout(tick, GLOBAL_POLL_INTERVAL_MS);
    }
    function resolveGlobal(url, name) {
      const isCE = isCustomElementName(name);
      if (!url) {
        if (isCE) {
          if (customElements.get(name)) return name;
          waitForGlobal(name);
          return null;
        }
        const g2 = resolveDottedPath(window, name);
        if (isRenderableType(g2)) return g2;
        waitForGlobal(name);
        return null;
      }
      const entry = cache.get(url);
      if (!entry) return null;
      if (isCE && customElements.get(name)) return name;
      const g = entry.globals[name] ?? resolveDottedPath(window, name);
      if (isRenderableType(g)) return g;
      if (name.includes(".")) return null;
      const key = url + "\0global\0" + name;
      if (!reportedMissing.has(key)) {
        reportedMissing.set(key, null);
        if (isCE && !customElements.get(name)) {
          console.warn(
            "[dc-runtime] x-import:",
            url,
            "loaded but no custom element",
            JSON.stringify(name),
            "is registered and window." + name + " is not a function \u2014 rendering <" + name + "> as an unknown element."
          );
        }
      }
      return name;
    }
    function getError(url, name) {
      const entry = cache.get(url);
      if (entry?.error) return entry.error;
      return reportedMissing.get(url + "\0" + name) || null;
    }
    return { load, resolve: resolve2, resolveGlobal, getError };
  }
  function isElementClass(g) {
    try {
      return typeof g === "function" && typeof HTMLElement !== "undefined" && g.prototype instanceof HTMLElement;
    } catch {
      return false;
    }
  }

  
  var ATOMIC_CSS = (
    
    ".fx{display:flex}.col{display:flex;flex-direction:column}.grid{display:grid}.ac{align-items:center}.jc{justify-content:center}.jb{justify-content:space-between}.f1{flex:1}.noshrink{flex-shrink:0}.wrap{flex-wrap:wrap}.fw5{font-weight:500}.fw6{font-weight:600}.fw7{font-weight:700}.fw8{font-weight:800}.fs11{font-size:11px}.fs12{font-size:12px}.fs13{font-size:13px}.fs14{font-size:14px}.fs15{font-size:15px}.fs16{font-size:16px}.fs20{font-size:20px}.fs22{font-size:22px}.upper{text-transform:uppercase}.tc{text-align:center}.nowrap{white-space:nowrap}.gap8{gap:8px}.gap10{gap:10px}.gap12{gap:12px}.gap16{gap:16px}.gap24{gap:24px}.m0{margin:0}.mt8{margin-top:8px}.mt12{margin-top:12px}.mt16{margin-top:16px}.mb8{margin-bottom:8px}.mb12{margin-bottom:12px}.mb16{margin-bottom:16px}.posrel{position:relative}.posabs{position:absolute}.round{border-radius:50%}.ohide{overflow:hidden}.bbox{box-sizing:border-box}.pointer{cursor:pointer}.w100{width:100%}.b0{border:none}"
  );

  
  var DESIGN_DOC_MODE_RE = /<meta\b[^>]*\bname\s*=\s*["']design_doc_mode["'][^>]*\b(?:content|value)\s*=\s*["'](\w+)["']/i;
  var CANVAS_BG_LIGHT = "#f0eee6";
  var CANVAS_BG_DARK = "#2e2c26";
  function createHelmetManager(doc, isStreaming) {
    const mounted =   new Set();
    const live =   new Map();
    let designDocMode = null;
    let canvasStyleEl = null;
    let appTheme = "light";
    try {
      const ds = doc.documentElement.dataset.theme;
      appTheme = ds === "dark" || ds === "light" ? ds : new URLSearchParams(doc.defaultView?.location.search ?? "").get(
        "theme"
      ) === "dark" ? "dark" : "light";
    } catch {
    }
    function applyCanvasBg() {
      if (!canvasStyleEl) return;
      const bg = appTheme === "dark" ? CANVAS_BG_DARK : CANVAS_BG_LIGHT;
      canvasStyleEl.textContent = `html,body{background:${bg}}#dc-root>.sc-host{position:relative}`;
    }
    function postDesignMode(mode) {
      if (window.parent === window) return;
      try {
        window.parent.postMessage({ type: "__dc_design_mode", mode }, "*");
      } catch {
      }
    }
    function setDesignDocMode(mode) {
      if (mode === designDocMode) return;
      designDocMode = mode;
      postDesignMode(mode);
      if (mode === "canvas") {
        doc.documentElement.setAttribute("data-dc-canvas", "");
        canvasStyleEl = doc.createElement("style");
        canvasStyleEl.setAttribute("data-dc-canvas", "");
        applyCanvasBg();
        doc.head.appendChild(canvasStyleEl);
      } else {
        doc.documentElement.removeAttribute("data-dc-canvas");
        canvasStyleEl?.remove();
        canvasStyleEl = null;
      }
    }
    window.addEventListener("message", (e) => {
      const type = e.data && e.data.type;
      if (type === "__dc_theme") {
        const t = e.data.theme;
        if (t === "light" || t === "dark") {
          appTheme = t;
          applyCanvasBg();
        }
        return;
      }
      if (!designDocMode || type !== "__dc_probe") return;
      postDesignMode(designDocMode);
    });
    function compile(node) {
      const raw = [...node.children];
      const helmetClosed = node.nextSibling != null || node.parentNode?.nextSibling != null;
      if (node.hasAttribute("data-dc-atomics") && !mounted.has("__dc-atomics")) {
        mounted.add("__dc-atomics");
        const el = doc.createElement("style");
        el.id = "__dc-atomics";
        el.textContent = ATOMIC_CSS;
        doc.head.appendChild(el);
      }
      return (_vals, ctx) => {
        const name = ctx && ctx.__name || "";
        const streaming = !!(name && isStreaming(name));
        for (let i = 0; i < raw.length; i++) {
          const child = raw[i];
          const tag = child.tagName;
          const mayBePartial = streaming && !helmetClosed && i === raw.length - 1;
          if (tag === "SCRIPT") {
            if (mayBePartial) continue;
            const key = "SCRIPT|" + (child.getAttribute("src") || child.textContent || "");
            if (mounted.has(key)) continue;
            mounted.add(key);
            const el = doc.createElement("script");
            for (const { name: an, value } of [...child.attributes])
              el.setAttribute(an, value);
            if (child.textContent) el.textContent = child.textContent;
            doc.head.appendChild(el);
          } else if (tag === "LINK" || tag === "META") {
            if (mayBePartial) continue;
            const key = tag + "|" + (child.getAttribute("href") || child.getAttribute("src") || child.outerHTML);
            if (mounted.has(key)) continue;
            mounted.add(key);
            if (tag === "LINK") {
              const rel = (child.getAttribute("rel") || "").toLowerCase().split(/\s+/);
              const href = (child.getAttribute("href") || "").trim();
              const res = window.__resources;
              const pre = res && rel.includes("stylesheet") && !rel.includes("alternate") ? res[href] : void 0;
              const blob = typeof pre === "string" && pre ? bundledBlob(pre) : null;
              if (blob) {
                const el = doc.createElement("style");
                if (child.hasAttribute("disabled")) {
                  el.setAttribute("media", "not all");
                } else if (child.getAttribute("media")) {
                  el.setAttribute("media", child.getAttribute("media"));
                }
                if (child.getAttribute("title"))
                  el.setAttribute("title", child.getAttribute("title"));
                void blob.text().then((css) => {
                  el.textContent = css;
                });
                doc.head.appendChild(el);
                continue;
              }
            }
            doc.head.appendChild(child.cloneNode(true));
          } else {
            const key = name + "|" + i;
            let el = live.get(key);
            if (!el || el.tagName !== tag) {
              if (el) el.remove();
              el = doc.createElement(tag.toLowerCase());
              live.set(key, el);
              doc.head.appendChild(el);
            }
            for (const { name: an, value } of [...child.attributes]) {
              if (el.getAttribute(an) !== value) el.setAttribute(an, value);
            }
            if (el.textContent !== child.textContent)
              el.textContent = child.textContent;
          }
        }
        return null;
      };
    }
    return { compile, setDesignDocMode };
  }

  
  function scanUnquotedUrl(css, i) {
    if (css[i] !== "u" && css[i] !== "U" || css.slice(i, i + 4).toLowerCase() !== "url(" || /[a-z0-9_-]/i.test(css[i - 1] ?? "")) {
      return -1;
    }
    let j = i + 4;
    while (j < css.length && /\s/.test(css[j])) j++;
    if (css[j] === '"' || css[j] === "'") return -1;
    while (j < css.length && css[j] !== ")") {
      if (css[j] === "\\") j++;
      j++;
    }
    return j < css.length ? j + 1 : css.length;
  }
  function stripComments(css) {
    let out = "";
    let quote = "";
    for (let i = 0; i < css.length; i++) {
      const c = css[i];
      if (quote) {
        if (c === "\\") {
          out += c + (css[i + 1] ?? "");
          i++;
          continue;
        }
        if (c === quote) quote = "";
        out += c;
      } else if (c === "'" || c === '"') {
        quote = c;
        out += c;
      } else if (c === "/" && css[i + 1] === "*") {
        const end = css.indexOf("*/", i + 2);
        i = end === -1 ? css.length : end + 1;
        out += " ";
      } else {
        const end = scanUnquotedUrl(css, i);
        if (end === -1) out += c;
        else {
          out += css.slice(i, end);
          i = end - 1;
        }
      }
    }
    return out;
  }
  function importantify(css) {
    css = stripComments(css);
    const decls = [];
    let start = 0;
    let depth = 0;
    let quote = "";
    for (let i = 0; i < css.length; i++) {
      const c = css[i];
      if (quote) {
        if (c === "\\") i++;
        else if (c === quote) quote = "";
      } else if (c === "'" || c === '"') quote = c;
      else if (c === "(") depth++;
      else if (c === ")") depth = Math.max(0, depth - 1);
      else if (c === ";" && depth === 0) {
        decls.push(css.slice(start, i));
        start = i + 1;
      } else {
        const end = scanUnquotedUrl(css, i);
        if (end !== -1) i = end - 1;
      }
    }
    decls.push(css.slice(start));
    return decls.map((d) => d.trim()).filter(Boolean).map((d) => /!\s*important$/i.test(d) ? d : d + " !important").join(";");
  }
  function createPseudoSheet(doc) {
    let el = null;
    const cache =   new Map();
    let n = 0;
    return (pseudo, css) => {
      const k = pseudo + "|" + css;
      const hit = cache.get(k);
      if (hit) return hit;
      if (!el) {
        el = doc.createElement("style");
        doc.head.appendChild(el);
      }
      const cls = "scp" + (n++).toString(36);
      const isPseudoElement = pseudo === "before" || pseudo === "after";
      const sel = isPseudoElement ? "." + cls + "::" + pseudo : "." + cls + ":" + pseudo;
      el.sheet.insertRule(
        sel + "{" + (isPseudoElement ? css : importantify(css)) + "}",
        el.sheet.cssRules.length
      );
      cache.set(k, cls);
      return cls;
    };
  }

  
  function createRegistry() {
    const entries =   Object.create(null);
    function get(name) {
      return entries[name] || (entries[name] = {
        html: "",
        tpl: null,
        Logic: null,
        jsStreaming: false,
        htmlStreaming: false,
        ver: 0,
        subs:   new Set(),
        fetched: false
      });
    }
    function bump(name) {
      const r = get(name);
      r.ver++;
      for (const fn of r.subs) fn();
    }
    return {
      entries,
      get,
      bump,
      bumpAll() {
        for (const n in entries) bump(n);
      }
    };
  }

  
  var COMPONENT_DIR = ".";
  function createRuntime(doc = document) {
    const registry = createRegistry();
    const pseudoClass = createPseudoSheet(doc);
    const helmet = createHelmetManager(
      doc,
      (name) => registry.get(name).htmlStreaming
    );
    const external = createExternalModules(() => registry.bumpAll());
    const factory = createComponentFactory(registry, ensureFetched);
    const host = {
      component: (name) => factory.getDC(name),
      placeholder: (props) => h(Placeholder, props),
      helmet: (node) => helmet.compile(node),
      loadExternal: (kind, url, after) => external.load(kind, url, after),
      resolveExternal: (url, name) => external.resolve(url, name),
      resolveExternalGlobal: (url, name) => external.resolveGlobal(url, name),
      resolveExternalError: (url, name) => external.getError(url, name),
      pseudoClass
    };
    function ensureFetched(name) {
      const r = registry.get(name);
      if (r.fetched) return;
      r.fetched = true;
      const url = COMPONENT_DIR + "/" + encodeURIComponent(name) + ".dc.html";
      const res = window.__resources;
      const pre = res ? res[url] : void 0;
      const target = typeof pre === "string" && pre ? pre : url;
      const blob = bundledBlob(target);
      (blob ? blob.text() : fetch(target).then((res2) => {
        if (!res2.ok) {
          console.error(
            '[dc-runtime] sibling fetch for "' + name + '" failed:',
            url,
            "returned",
            res2.status,
            "\u2014 the reference renders as an empty placeholder."
          );
          return "";
        }
        return res2.text();
      })).then((t) => {
        if (!t) return;
        const parsed = parseDcText(t);
        if (!parsed) {
          console.error(
            '[dc-runtime] sibling fetch for "' + name + '":',
            url,
            "has no <x-dc> block \u2014 not a Design Component."
          );
          return;
        }
        if (parsed.props) r.propsMeta = parsed.props;
        if (parsed.preview) r.preview = parsed.preview;
        if (parsed.template && !r.html) updateHtml(name, parsed.template);
        if (parsed.js && !r.Logic) updateJs(name, parsed.js);
      }).catch(
        (e) => console.error(
          '[dc-runtime] sibling fetch for "' + name + '" threw:',
          url,
          e
        )
      );
    }
    let rootName = null;
    function updateHtml(name, html) {
      const r = registry.get(name);
      r.html = html;
      if (name === rootName) {
        const mode = DESIGN_DOC_MODE_RE.exec(html)?.[1] ?? null;
        if (mode || !r.htmlStreaming) helmet.setDesignDocMode(mode);
      }
      try {
        r.tpl = compileTemplate(html, host);
      } catch (e) {
        console.error("[dc-runtime] template compile FAILED for", name, e);
      }
      registry.bump(name);
    }
    function updateJs(name, src) {
      const r = registry.get(name);
      const seq = r.jsSeq = (r.jsSeq || 0) + 1;
      try {
        const Cls = evalDcLogic(src);
        if (r.jsSeq !== seq) return;
        if (typeof Cls !== "function") {
          r.logicError = name + ".dc.html: <script data-dc-script> must define `class Component extends DCLogic`";
        } else {
          r.logicError = null;
          r.Logic = Cls;
        }
      } catch (e) {
        if (r.jsSeq !== seq) return;
        console.error(
          "[dc-runtime] logic class eval FAILED for",
          name,
          "\u2014 the template renders with props only.",
          e
        );
        r.logicError = name + ": " + (e instanceof Error && e.message ? e.message : String(e));
      }
      registry.bump(name);
    }
    function setStreaming(name, kind, on) {
      const r = registry.get(name);
      if (kind === "html") r.htmlStreaming = !!on;
      else r.jsStreaming = !!on;
      let any = false;
      for (const n in registry.entries) {
        const e = registry.entries[n];
        if (e && (e.htmlStreaming || e.jsStreaming)) {
          any = true;
          break;
        }
      }
      doc.documentElement.classList.toggle("sc-dc-streaming", any);
      registry.bump(name);
    }
    function dcUpdate(name, kind, content, streaming) {
      if (streaming) registry.get(name).fetched = true;
      if (kind === "html") {
        setStreaming(name, "html", !!streaming);
        updateHtml(name, content);
      } else if (kind === "js") {
        setStreaming(name, "js", !!streaming);
        if (!streaming) updateJs(name, content);
      } else if (kind === "props") {
        const { props, preview } = parseDataProps(content);
        const r = registry.get(name);
        r.propsMeta = props ?? void 0;
        r.preview = preview;
        registry.bump(name);
      }
    }
    function setProps(name, overrides) {
      registry.get(name).propOverrides = overrides && typeof overrides === "object" ? { ...overrides } : null;
      registry.bump(name);
    }
    function adoptParsed(name, parsed) {
      if (!parsed) return;
      const r = registry.get(name);
      if (parsed.props) r.propsMeta = parsed.props;
      if (parsed.preview) r.preview = parsed.preview;
      if (parsed.template) updateHtml(name, parsed.template);
      if (parsed.js) updateJs(name, parsed.js);
    }
    return {
      registry,
      getDC: factory.getDC,
      updateHtml,
      updateJs,
      dcUpdate,
      setProps,
      adoptParsed,
      setRootName: (name) => {
        rootName = name;
      },
      markFetched: (name) => {
        registry.get(name).fetched = true;
      },
      annotatedTemplate: (name) => {
        const r = registry.get(name);
        return r.tpl && r.tpl.__annotated || null;
      },
      templateSource: (name) => registry.get(name).html || null,
      StreamableLogic
    };
  }

  
  function createStreamTracker(staleMs = 6e4, now = Date.now) {
    const since =   new Map();
    const liveOne = (n) => {
      const t = since.get(n);
      if (t === void 0) return false;
      if (now() - t > staleMs) {
        since.delete(n);
        return false;
      }
      return true;
    };
    return {
      push(name, streaming, viewportKey) {
        if (viewportKey === "dc-model") return;
        if (streaming) since.set(name, now());
        else since.delete(name);
      },
      live(name) {
        if (name !== void 0) return liveOne(name);
        for (const n of [...since.keys()]) if (liveOne(n)) return true;
        return false;
      }
    };
  }

  
  function hideRawTemplate() {
    const s = document.createElement("style");
    s.textContent = "x-dc{display:none!important}";
    document.head.appendChild(s);
  }
  function loadScript(src, integrity) {
    return new Promise((resolve2, reject) => {
      
      const s = document.createElement("script");
      s.src = src;
      if (integrity) {
        s.integrity = integrity;
        s.crossOrigin = "anonymous";
      }
      s.async = false;
      s.onload = () => resolve2();
      s.onerror = () => reject(new Error(`failed to load ${src}`));
      document.head.appendChild(s);
    });
  }
  function loadReactUmd() {
    const w = window;
    if (w.React && w.ReactDOM) return Promise.resolve();
    const react = cdnScriptFor(REACT_URL, REACT_SRI);
    const reactDom = cdnScriptFor(REACT_DOM_URL, REACT_DOM_SRI);
    return Promise.all([
      loadScript(react.src, react.integrity),
      loadScript(reactDom.src, reactDom.integrity)
    ]).then(() => void 0);
  }
  function init() {
    const runtime = createRuntime(document);
    let rootName = "Root";
    const baseCss = document.createElement("style");
    baseCss.textContent = BASE_CSS;
    document.head.prepend(baseCss);
    const notifyHost = () => {
      if (window.parent === window) return;
      const r = runtime.registry.entries[rootName];
      try {
        window.parent.postMessage(
          {
            type: "__dc_booted",
            rootName,
            propsMeta: r && r.propsMeta || null,
            preview: r && r.preview || null
          },
          "*"
        );
      } catch {
      }
    };
    const streams = createStreamTracker();
    const api = {
      __dcUpdate: (name, kind, content, streaming, viewportKey) => {
        streams.push(name, streaming, viewportKey);
        runtime.dcUpdate(name, kind, content, streaming);
        if (name === rootName && !streaming && kind === "props") notifyHost();
      },
      __dcStreaming: (name) => streams.live(name),
      __dcSetProps: (name, overrides) => runtime.setProps(name, overrides),
      

      __dcRootName: () => rootName,
      

      __dcAnnotatedTemplate: (name) => runtime.annotatedTemplate(name),
       
      __dcTemplateSource: (name) => runtime.templateSource(name),
      __dcBoot: () => {
        rootName = boot(runtime, document) ?? rootName;
        notifyHost();
      },
      __dcRegistry: runtime.registry.entries,
      getDC: (name) => runtime.getDC(name),
      
      
      DCLogic: runtime.StreamableLogic,
      StreamableLogic: runtime.StreamableLogic
    };
    Object.assign(window, api);
    window.__dcContentKeyed = true;
    if (document.readyState !== "loading") api.__dcBoot();
    else document.addEventListener("DOMContentLoaded", () => api.__dcBoot());
  }
  hideRawTemplate();
  loadReactUmd().then(init).catch((err) => {
    console.error("[dc] failed to load React or boot:", err);
    throw err;
  });
})();

</script>
</head>
<body>
<x-dc></x-dc>
<script type="text/x-dc" data-dc-script data-props="{&quot;$preview&quot;:{&quot;width&quot;:1280,&quot;height&quot;:720},&quot;gameBlur&quot;:{&quot;editor&quot;:&quot;range&quot;,&quot;default&quot;:8,&quot;min&quot;:0,&quot;max&quot;:20,&quot;step&quot;:1,&quot;unit&quot;:&quot;px&quot;,&quot;tsType&quot;:&quot;number&quot;,&quot;section&quot;:&quot;Arrière-plan&quot;}}">
const TQ='#22C9BE', GD='#FFD166', RD='#F06A5A', BL='#4EA8F0', PU='#B78CF2', OR='#F8907F';
const tint = h => h + '2B', faint = h => h + '55';

const JOBS = [
  { g:'Légal', n:"Vendeur d'armes", s:70, u:2, m:3, l:7, d:"Le seul à pouvoir vendre légalement. Cargaisons de dix, licence obligatoire, aucune question posée.", w:['Cargaisons','P228','Licence'] },
  { g:'Légal', n:'Agent immobilier', s:65, u:1, m:2, l:6, d:"Tu vends les portes de la ville et tu prends ta commission. Le plus gros chiffre d'affaires du serveur.", w:['Mallette','Trousseau'] },
  { g:'Légal', n:'Gérant du casino', s:110, u:0, m:1, l:14, vip:true, d:"La banque gagne toujours. Tu ouvres les tables, tu fixes les mises, tu encaisses la marge de la maison.", w:['Jetons','Coffre','Clés VIP'] },
  { g:'Légal', n:'Barman', s:50, u:1, m:3, l:2, d:"Tu sers, tu écoutes, tu retiens. Le bar sait tout avant la police.", w:['Tireuse','Verres'] },
  { g:'Légal', n:'Dépanneur', s:55, u:1, m:3, l:2, d:"Tu remorques les épaves et tu redémarres les moteurs noyés. La moitié de la ville te doit un service.", w:['Clé à molette','Câbles','Dépanneuse'] },
  { g:'Légal', n:'Journaliste', s:50, u:0, m:2, l:4, d:"Tu filmes les braquages et tu vends l'info au plus offrant. Personne ne t'aime, tout le monde te lit.", w:['Caméra','Micro'] },

  { g:'Farm légal', n:'Mineur', s:55, u:3, m:6, l:1, d:"Pioche, filon, revente au poids. Le premier vrai métier de farm, celui qui apprend la patience.", w:['Pioche','Sac'] },
  { g:'Farm légal', n:'Foreur de pétrole', s:90, u:1, m:2, l:11, d:"Une plateforme, un baril, un acheteur. Le farm le plus rentable, et le plus bruyant de la carte.", w:['Foreuse','Barils'] },
  { g:'Farm légal', n:'Chercheur de trésor', s:70, u:0, m:3, l:5, d:"Détecteur en main, tu ratisses la carte. Neuf trous pour rien, le dixième paie la semaine.", w:['Détecteur','Pelle'] },
  { g:'Farm légal', n:"Fabricant d'alcool", s:60, u:2, m:4, l:3, d:"Cuve, fermentation, mise en bouteille. Trois étapes, beaucoup de patience, une bonne marge.", w:['Cuve','Bouteilles'] },
  { g:'Farm légal', n:'Mineur de bitcoin', s:85, u:1, m:3, l:9, d:"Des cartes graphiques qui chauffent dans une cave. Rentable, silencieux, et très convoité par les voleurs.", w:['Rig','Ventilateur'] },
  { g:'Farm légal', n:'Entrepreneur', s:75, u:1, m:2, l:8, d:"Tu montes les chantiers et tu emploies les autres. Le seul farm qui rapporte quand tu ne joues pas.", w:['Plans','Casque'] },

  { g:'Farm illégal', n:'Fabricant de weed', s:65, u:2, m:4, l:4, d:"Lampes, pots, six minutes de pousse. À l'abri des fenêtres, et loin des patrouilles.", w:['Pots','Lampes'] },
  { g:'Farm illégal', n:'Fabricant de meth', s:95, u:1, m:3, l:10, d:"Très rentable, très bruyant, très illégal. La police suit l'odeur jusqu'à ta porte.", w:['Paillasse','Masque'] },
  { g:'Criminels', n:'Hacker', s:10, u:0, m:2, l:1, vip:true, d:"Approche-toi d'une cible, force son code lettre par lettre avant que le VPN tombe. Raté, la police te suit à la trace.", w:['PC portable'] },

  { g:'Criminels', n:'Chef mafieux', s:130, u:0, m:1, l:18, vip:true, d:"Tu donnes les contrats et tu encaisses les parts. La famille bosse pour toi, qu'elle le veuille ou non.", w:['Deagle','Cigare','Contrats'] },
  { g:'Criminels', n:'Chef yakuza', s:130, u:0, m:1, l:18, vip:true, d:"L'oyabun. Tu fixes le code, tu tranches les litiges, et tu n'as jamais besoin d'élever la voix.", w:['Katana','Wakizashi','Contrats'] },
  { g:'Criminels', n:'Chef bloodz', s:125, u:0, m:1, l:16, vip:true, d:"Le quartier sud t'appartient. Tu distribues le stock, tu fixes les prix, tu décides des trêves.", w:['AK-47','Bandana rouge','Contrats'] },
  { g:'Criminels', n:'Mafieux', s:80, u:1, m:4, l:8, d:"Protection, racket, blanchiment. Tu ne voles pas les gens, tu les abonnes.", w:['Deagle','Costume'] },
  { g:'Criminels', n:'Yakuza', s:80, u:1, m:4, l:8, d:"Code d'honneur, lame courte, dette payée. On te respecte ou on te craint, jamais les deux.", w:['Katana','Tatouages'] },
  { g:'Criminels', n:'Le faussaire', s:105, u:0, m:1, l:15, vip:true, d:"Tu imprimes ce que la banque imprime, en moins bien. Assez bien pour passer, jamais deux fois au même endroit.", w:['Presse','Encre','Papier'] },
  { g:'Criminels', n:'Cripz', s:70, u:2, m:5, l:5, d:"Le bleu tient le quartier nord. Deal, territoire, embrouilles avec les Bloodz.", w:['MP5','Bandana bleu'] },
  { g:'Criminels', n:'Bloodz', s:70, u:2, m:5, l:5, d:"Le rouge tient le quartier sud. Deal, territoire, embrouilles avec les Cripz.", w:['MP5','Bandana rouge'] },

  { g:'Service public', n:'Pompier', s:60, u:1, m:4, l:3, d:"Tu éteins les imprimantes en feu et tu sors les gens des épaves. Le seul métier que personne n'insulte.", w:['Lance','Hache','Camion'] },
  { g:'Service public', n:'Médecin', s:65, u:1, m:3, l:5, d:"Tu soignes, tu factures. Les braqueurs aussi ont besoin de toi — et ils paient comptant.", w:['Medkit','Défibrillateur'] },
  { g:'Service public', n:'URSSAF', s:100, u:0, m:1, l:13, vip:true, d:"Tu contrôles les commerces et tu redresses les comptes. Personne ne t'ouvre la porte deux fois.", w:['Mallette','Amendes','Mandat'] },
  { g:'Service public', n:'Chauffeur de bus', s:55, u:0, m:2, l:2, d:"Six arrêts, une boucle, un salaire au passager. Le métier le plus reposant du serveur.", w:['Bus','Tickets'] },
  { g:'Service public', n:'Éboueur', s:50, u:2, m:4, l:1, d:"Tu ramasses ce que la ville laisse tomber. Et parfois ce qu'elle voulait cacher.", w:['Benne','Gants'] },

  { g:'Gouvernement', n:'Maire', s:140, u:1, m:1, l:20, d:"Tu écris les lois avec /law et tu peux déclencher un lockdown. Tout le monde te déteste. C'est le métier qui veut ça.", w:['Mallette','Accès /law'] },
  { g:'Gouvernement', n:'Garde du maire', s:85, u:0, m:2, l:10, d:"Tu protèges le maire. Ta vie vaut moins que la sienne, et il te le rappellera à chaque sortie.", w:['P228','Gilet lourd'] },

  { g:'Police', n:'Commissaire', s:105, u:0, m:1, l:17, d:"Tu commandes le commissariat et tu réponds au maire. Un abus, et ta carrière tient dans un /demote.", w:['MP5','Taser','Menottes'] },
  { g:'Police', n:'Policier', s:70, u:3, m:6, l:4, d:"Tu fais respecter les lois du maire. Fouille, menotte, embarque. Un tir de trop et c'est le rapport au commissaire.", w:['Matraque','Taser','Menottes','P228'] },
  { g:'Police', n:'Chasseur de primes', s:115, u:0, m:2, l:15, vip:true, d:"Tu prends les contrats de la police sur les joueurs recherchés. Payé à la capture, jamais au corps.", w:['Taser','Traceur','Menottes'] },
  { g:'Police', n:'Agent de sécurité', s:60, u:1, m:4, l:3, d:"Tu gardes les commerces qui te paient. Aucun pouvoir d'arrestation, beaucoup de présence.", w:['Matraque','Gilet'] },
  { g:'Police', n:'Brinks', s:90, u:1, m:2, l:12, d:"Tu convoies l'argent de la banque aux commerces. Le trajet le plus braqué de la carte.", w:['Fourgon','Pompe'] },
];

const GC = { 'Légal':TQ, 'Farm légal':GD, 'Farm illégal':OR, 'Criminels':RD, 'Service public':BL, 'Gouvernement':PU, 'Police':'#8CC8FF' };
const GORDER = ['Légal','Criminels','Police','Gouvernement','Farm légal','Farm illégal','Service public'];

const ENTS = [
  { g:'Production', n:'Imprimante Mk1', p:3500, o:'max 2', d:"Imprime 250 $ toutes les deux minutes. Chauffe, et finit par prendre feu si tu l'oublies dans un coin.", w:['Posable','Chauffe','Revendable'] },
  { g:'Production', n:'Imprimante Gold', p:12000, o:'max 1', vip:true, d:"800 $ toutes les deux minutes, refroidissement intégré. Réservée aux VIP.", w:['VIP','Posable'] },
  { g:'Production', n:'Rig de minage', p:9500, o:'max 2', d:"Mine en continu tant que le courant tient. Bruyant, chaud, très rentable.", w:['Posable','Électricité'] },
  { g:'Production', n:'Cuve à alcool', p:5200, o:'max 2', d:"Fermentation en huit minutes. Le rendement double avec un baril de qualité.", w:['Posable'] },
  { g:'Illégal', n:'Plant de weed', p:2200, o:'max 4', d:"Pousse en six minutes. À l'abri des fenêtres, de préférence.", w:['Illégal','Posable'] },
  { g:'Illégal', n:'Paillasse à meth', p:8500, o:'max 1', d:"Très rentable, très bruyant. La police suit l'odeur jusqu'à ta porte.", w:['Illégal','Bruyant'] },
  { g:'Sécurité', n:'Coffre-fort', p:4000, o:'max 1', d:"Range ton argent à l'abri. Crochetable en 90 secondes par un voleur qui sait ce qu'il fait.", w:['Posable','Crochetable'] },
  { g:'Sécurité', n:'Caméra de surveillance', p:1800, o:'max 3', d:"Reliée à un écran. Voir venir vaut mieux que réagir.", w:['Posable','Écran requis'] },
  { g:'Commerce', n:'Micro-ondes', p:900, o:'max 2', d:"Indispensable au cuisinier. Réchauffe tout, même ce qui ne devrait jamais l'être.", w:['Posable'] },
  { g:'Commerce', n:'Tireuse à bière', p:1500, o:'max 1', d:"Une pinte toutes les dix secondes. Le cœur de tout bar qui se respecte.", w:['Posable'] },
  { g:'Commerce', n:'Table de casino', p:14000, o:'max 2', vip:true, d:"Roulette et blackjack. La maison prend cinq pour cent sur chaque tour.", w:['VIP','Posable'] },
  { g:'Décoration', n:'Poste de radio', p:450, o:'max 2', d:"Diffuse ta playlist dans un rayon de quinze mètres. Tes voisins adorent.", w:['Posable'] },
];

const ARMS = [
  { g:'Cargaisons', n:'P228 ×10', p:4500, o:'revente 450 $', d:"Dix pistolets à revendre. La base du commerce d'armes à Kaven.", w:['Vendeur','Légal'] },
  { g:'Cargaisons', n:'Desert Eagle ×10', p:8200, o:'revente 900 $', d:"Lourd, bruyant, cher. Se revend très bien aux criminels pressés.", w:['Vendeur','Légal'] },
  { g:'Cargaisons', n:'Fusil à pompe ×10', p:9800, o:'revente 1 100 $', d:"À bout portant rien ne résiste. À dix mètres, tout résiste.", w:['Vendeur'] },
  { g:'Cargaisons', n:'MP5 ×10', p:12000, o:'illégale en ville', d:"L'arme préférée des braquages de banque, donc la plus surveillée.", w:['Illégale'] },
  { g:'Cargaisons', n:'AK-47 ×10', p:18500, o:'illégale en ville', d:"Posséder une AK sans licence est un aller simple pour la cellule.", w:['Illégale','Lourde'] },
  { g:"À l'unité", n:'Crochet', p:1200, o:'illégal', d:"Ouvre n'importe quelle porte en huit secondes.", w:['Illégal'] },
  { g:"À l'unité", n:'Pied-de-biche', p:350, o:'mêlée', d:"Force les coffres et les mâchoires. Outil polyvalent.", w:['Mêlée'] },
  { g:"À l'unité", n:'Gilet pare-balles', p:2400, o:'+45 armure', d:"Quarante-cinq points d'armure. Ne remplace pas la prudence.", w:['Protection'] },
  { g:"À l'unité", n:'Brouilleur', p:6500, o:'30 secondes', vip:true, d:"Coupe les caméras d'un bâtiment pendant trente secondes. Une seule charge.", w:['VIP','Illégal'] },
  { g:'Munitions', n:'9 mm ×30', p:120, o:'boîte', d:"Pour P228, MP5 et la plupart des armes de poing.", w:['Boîte'] },
  { g:'Munitions', n:'5.56 ×30', p:240, o:'boîte', d:"Pour AK-47 et M4A1. Vendue sous le manteau.", w:['Boîte'] },
  { g:'Munitions', n:'Calibre 12 ×20', p:180, o:'boîte', d:"Pour le fusil à pompe. Vingt cartouches, vingt occasions de rater.", w:['Boîte'] },
];

const SHOP = [
  { g:'Grades', n:'VIP · 30 jours', p:2500, o:'points', vip:true, d:"Métiers VIP, un slot d'entité en plus, file prioritaire quand le serveur affiche complet.", w:['30 jours','Cumulable'] },
  { g:'Grades', n:'VIP+ · 30 jours', p:4200, o:'points', vip:true, d:"Tout le VIP, plus la Sportive Lagon et deux caisses par semaine.", w:['30 jours'] },
  { g:'Caisses', n:'Caisse Kaven', p:350, o:'3 objets', d:"Trois objets au hasard : skins d'armes, emotes, et parfois un billet froissé de 5 000 $.", w:['Aléatoire'] },
  { g:'Caisses', n:'Caisse dorée', p:900, o:'5 objets', d:"Cinq objets, dont un garanti rare. La seule caisse qui peut sortir un skin de véhicule.", w:['Aléatoire','Rare garanti'] },
  { g:'Cosmétiques', n:'Skin « Lagon »', p:800, o:'permanent', d:"Ton arme passe en turquoise Kaven, liseré encre. Visible par tout le monde.", w:['Permanent'] },
  { g:'Cosmétiques', n:'Pseudo coloré', p:600, o:'30 jours', d:"Ton pseudo prend ta couleur dans le chat et le scoreboard.", w:['30 jours'] },
  { g:'Cosmétiques', n:'Emote « Salut Kaven »', p:400, o:'permanent', d:"Un geste de la main en jeu, touche B. Petit détail, grand plaisir.", w:['Permanent'] },
  { g:'Bonus', n:"+1 slot d'entité", p:1200, o:'cumulable ×2', d:"Une imprimante de plus posée au sol. Non remboursable.", w:['Permanent'] },
  { g:'Bonus', n:'Bonus salaire ×1,1', p:1800, o:'7 jours', d:"Dix pour cent de salaire en plus pendant une semaine complète.", w:['7 jours'] },
];

const RULES = [
  { g:'Fondamentaux', n:'RDM interdit', o:'sanction immédiate', d:"Tuer sans raison RP se sanctionne directement. Une menace, un vol, un contrat : il faut un motif que tu peux expliquer au staff.", w:['Kick','Ban 24 h'] },
  { g:'Fondamentaux', n:'NLR · 3 minutes', o:'après la mort', d:"Tu meurs, tu oublies. Trois minutes avant de revenir sur les lieux, et aucune vengeance liée à ta vie précédente.", w:['3 minutes'] },
  { g:'Fondamentaux', n:'Pas de metagame', o:'Discord ≠ jeu', d:"Ce qui se dit sur Discord ou en vocal privé n'existe pas en jeu. Ton personnage ne sait que ce qu'il a vu ou entendu.", w:['Avertissement'] },
  { g:'Fondamentaux', n:'Reste dans ton rôle', o:'FailRP', d:"Le FailRP casse la partie de tout le monde. Un éboueur n'achète pas d'AK. Un médecin ne braque pas la banque.", w:['Avertissement'] },
  { g:'Raids et braquages', n:'Raid · 10 minutes', o:'entre deux raids', d:"Dix minutes de pause entre deux raids, et aucun raid pendant un lockdown du maire. Un raid = un but annoncé.", w:['Cooldown'] },
  { g:'Raids et braquages', n:'Enlèvement · 10 min', o:'otages', d:"Un otage ne se garde pas plus de dix minutes, et jamais dans un endroit inaccessible. Le RP doit rester jouable.", w:['10 minutes'] },
  { g:'Construction', n:'Props', o:'kill · block · surf', d:"Pas de prop-kill, pas de prop-block, pas de prop-surf. Ta base doit rester traversable par un joueur accroupi.", w:['Ban 24 ]=]

