-- oink.industries
-- lua source: addons/kvn_interface/lua/kaven_hud_current/cl_money_r10_html.lua

KAVEN=KAVEN or {}
KAVEN.MoneyHTML10=[====[<!DOCTYPE html><html><head><meta charset="utf-8"><style>@font-face{font-family:'Titan One';font-style:normal;font-weight:400;src:url(data:font/woff2;base64,@@KVN_POLICE_titan_one_df14cf8959@@) format('woff2');}html,body{margin:0;width:100%;height:100%;overflow:hidden;background:transparent;pointer-events:none}#money-root{position:absolute;right:0;top:0;width:600px;height:200px;transform-origin:right top;visibility:hidden}#pop::after{content:attr(data-text);position:absolute;left:0;top:0;color:#FFD166;-webkit-text-stroke:0;text-shadow:none}</style></head><body><div id="money-root"><div id="money" style="position:absolute;right:44px;top:32px;display:flex;align-items:center">
            <span id="pop" style="position:absolute;right:58px;top:100%;margin-top:12px;white-space:nowrap;font-family:'Titan One';font-size:22px;color:#FFD166;-webkit-text-stroke:5px #0F2A33;paint-order:stroke fill;text-shadow:2px 2px 0 #0F2A33;opacity:0;transform:translateY(0px)"></span>
            <div id="pill" style="position:relative;height:54px;box-sizing:border-box;margin-right:-30px;display:flex;align-items:center;padding:0 48px 0 20px;background:#F4F7F3;border:3.5px solid #0F2A33;border-radius:999px;box-shadow:3px 3px 0 #0F2A33;transform:scale(1);transform-origin:right center">
              <div id="digits" style="display:flex;height:40px;overflow:hidden">
                
              </div>
              <span style="font-family:'Titan One';font-size:28px;line-height:1;color:#0F2A33;margin-left:7px">$</span>
            </div>
            <div style="position:relative;width:70px;height:78px;flex:none;z-index:2">
              <div id="stack" style="position:absolute;top:0;right:0;bottom:0;left:0;transform:rotate(9deg);transform-origin:50% 100%;filter:drop-shadow(3px 3px 0 #0F2A33)">
                <div style="position:absolute;left:50%;width:58px;height:26px;margin-left:-29px;top:52px;">
                  <div style="position:absolute;left:0;right:0;top:6px;bottom:0;box-sizing:border-box;border-radius:50%;background:linear-gradient(90deg,#B7801F,#E3A93C 45%,#B7801F);border:3px solid #0F2A33"></div>
                  <div style="position:absolute;left:0;right:0;top:0;height:20px;box-sizing:border-box;border-radius:50%;background:radial-gradient(ellipse at 38% 35%,#FFEDB8 0%,#FFD166 55%,#E3A93C 100%);border:3px solid #0F2A33;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 0 0 3px rgba(227,169,60,.8)"><span style="font-family:'Titan One';font-size:11px;line-height:1;color:#B7801F">$</span></div>
                </div>
                <div style="position:absolute;left:50%;width:58px;height:26px;margin-left:-29px;top:41px;">
                  <div style="position:absolute;left:0;right:0;top:6px;bottom:0;box-sizing:border-box;border-radius:50%;background:linear-gradient(90deg,#B7801F,#E3A93C 45%,#B7801F);border:3px solid #0F2A33"></div>
                  <div style="position:absolute;left:0;right:0;top:0;height:20px;box-sizing:border-box;border-radius:50%;background:radial-gradient(ellipse at 38% 35%,#FFEDB8 0%,#FFD166 55%,#E3A93C 100%);border:3px solid #0F2A33;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 0 0 3px rgba(227,169,60,.8)"><span style="font-family:'Titan One';font-size:11px;line-height:1;color:#B7801F">$</span></div>
                </div>
                <div style="position:absolute;left:50%;width:58px;height:26px;margin-left:-29px;top:30px;">
                  <div style="position:absolute;left:0;right:0;top:6px;bottom:0;box-sizing:border-box;border-radius:50%;background:linear-gradient(90deg,#B7801F,#E3A93C 45%,#B7801F);border:3px solid #0F2A33"></div>
                  <div style="position:absolute;left:0;right:0;top:0;height:20px;box-sizing:border-box;border-radius:50%;background:radial-gradient(ellipse at 38% 35%,#FFEDB8 0%,#FFD166 55%,#E3A93C 100%);border:3px solid #0F2A33;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 0 0 3px rgba(227,169,60,.8)"><span style="font-family:'Titan One';font-size:11px;line-height:1;color:#B7801F">$</span></div>
                </div>
                <div id="drop" style="position:absolute;left:50%;width:58px;height:26px;margin-left:-29px;top:19px;opacity:1;transform:none;transform-origin:50% 50%;">
                  <div style="position:absolute;left:0;right:0;top:6px;bottom:0;box-sizing:border-box;border-radius:50%;background:linear-gradient(90deg,#B7801F,#E3A93C 45%,#B7801F);border:3px solid #0F2A33"></div>
                  <div style="position:absolute;left:0;right:0;top:0;height:20px;box-sizing:border-box;border-radius:50%;background:radial-gradient(ellipse at 38% 35%,#FFEDB8 0%,#FFD166 55%,#E3A93C 100%);border:3px solid #0F2A33;display:flex;align-items:center;justify-content:center;box-shadow:inset 0 0 0 3px rgba(227,169,60,.8)"><span style="font-family:'Titan One';font-size:11px;line-height:1;color:#B7801F">$</span></div>
                </div>
              </div>
            </div>
          </div></div><script>(function () {
  'use strict';
  var root = document.getElementById('money-root');
  var digits = document.getElementById('digits');
  var pill = document.getElementById('pill');
  var stack = document.getElementById('stack');
  var drop = document.getElementById('drop');
  var pop = document.getElementById('pop');
  var strips = [], count = 0, raf = 0, previous = 0;
  var state = { target: null, value: 0, gainTime: -99, gain: 0, frames: 0 };
  function now() { return performance.now() / 1000; }
  function bridge(name, value) {
    if (window.kavenmoney && typeof window.kavenmoney[name] === 'function') window.kavenmoney[name](value);
  }
  function spring(dt, a, w, d) { return dt < 0 || dt > 2.5 ? 0 : a * Math.exp(-dt * d) * Math.sin(dt * w); }
  function decay(dt, d) { return dt < 0 || dt > 2 ? 0 : Math.exp(-dt * d); }
  function grouped(n) { return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '\u202f'); }
  function odometer(value, n) {
    var result = [];
    for (var p = n - 1; p >= 0; p--) {
      var power = Math.pow(10, p), d = Math.floor(value / power) % 10, rem = value % power;
      result.push(p === 0 ? value % 10 : d + (rem > power - 1 ? rem - (power - 1) : 0));
    }
    return result;
  }
  function buildDigits(n) {
    digits.textContent = ''; strips = []; count = n;
    for (var i = 0; i < n; i++) {
      if (i > 0 && (n - i) % 3 === 0) {
        var space = document.createElement('div'); space.style.cssText = 'width:7px;flex:none'; digits.appendChild(space);
      }
      var cell = document.createElement('div'); cell.style.cssText = 'width:20px;height:40px;overflow:hidden;flex:none';
      var strip = document.createElement('div'); strip.style.cssText = 'display:flex;flex-direction:column';
      for (var j = 0; j <= 10; j++) {
        var number = document.createElement('span');
        number.style.cssText = "height:40px;line-height:40px;text-align:center;font-family:'Titan One';font-size:28px;color:#0F2A33;flex:none";
        number.textContent = j % 10; strip.appendChild(number);
      }
      cell.appendChild(strip); digits.appendChild(cell); strips.push(strip);
    }
  }
  // Geometry, colors and motion equations are retained from the supplied 12c HTML.
  function paint(t) {
    var n = String(Math.round(Math.max(state.target || 0, state.value))).length;
    if (n !== count) buildDigits(n);
    var od = odometer(Math.max(0, state.value), n);
    for (var i = 0; i < n; i++) strips[i].style.transform = 'translateY(' + (-od[i] * 40).toFixed(2) + 'px)';
    var age = Math.max(0, t - state.gainTime), glow = decay(age, 4);
    pill.style.transform = 'scale(' + (1 + spring(age, .13, 22, 6)).toFixed(3) + ')';
    pill.style.boxShadow = '3px 3px 0 #0F2A33, 0 0 ' + (glow * 22).toFixed(1) + 'px ' + (glow * 4).toFixed(1) + 'px rgba(255,209,102,' + (glow * .7).toFixed(2) + ')';
    var p = Math.min(1, age / .36), land = age - .36;
    var y = -74 * (1 - p * p) - (land > 0 && land < 1.5 ? 9 * Math.exp(-land * 6) * Math.abs(Math.sin(land * 14)) : 0);
    var flip = p < 1 ? Math.max(.12, Math.abs(Math.cos(p * Math.PI * 3))) : 1;
    var squash = spring(land, .12, 22, 6);
    drop.style.transform = 'translateY(' + y.toFixed(1) + 'px) rotate(' + (p < 1 ? (1 - p) * -25 : 0).toFixed(1) + 'deg) scaleY(' + flip.toFixed(3) + ')';
    drop.style.opacity = age < .02 ? '0' : '1';
    stack.style.transform = 'rotate(9deg) scale(' + (1 + squash).toFixed(3) + ',' + (1 - squash).toFixed(3) + ')';
    var life = state.gain > 0 ? Math.max(0, 1 - age * .007 * 60) : 0;
    pop.style.opacity = life > .2 ? '1' : String(life / .2);
    pop.style.transform = 'translateY(' + ((1 - life) * 30) + 'px)';
  }
  function frame(ms) {
    raf = 0; var t = ms / 1000, dt = Math.max(0, t - previous); previous = t; state.frames++;
    // Same .07 at 60 Hz; equal duration when game/browser frame rates differ.
    if (Math.abs(state.target - state.value) < 1) state.value = state.target;
    else state.value += (state.target - state.value) * (1 - Math.pow(.93, dt * 60));
    paint(t);
    if (state.value !== state.target || t - state.gainTime < 2.87) raf = requestAnimationFrame(frame);
    else bridge('idle', state.value);
  }
  function wake() {
    if (!raf) { previous = now(); bridge('active', true); raf = requestAnimationFrame(frame); }
  }
  window.KavenMoney = {
    version: '20260923-10',
    receive: function (amount, initial) {
      if (typeof amount !== 'number' || !isFinite(amount)) return false;
      amount = Math.max(0, Math.min(9007199254740991, Math.floor(amount)));
      if (state.target === null || initial) {
        if (raf) cancelAnimationFrame(raf); raf = 0;
        state.target = state.value = amount; state.gainTime = -99; state.gain = 0;
        root.style.visibility = 'visible'; paint(now()); bridge('idle', amount); return true;
      }
      if (amount === state.target) return false;
      if (amount > state.target) {
        state.gain = amount - state.target; state.gainTime = now();
        pop.textContent = '+' + grouped(state.gain) + ' $';
        pop.setAttribute('data-text', pop.textContent);
      }
      state.target = amount; wake(); return true;
    },
    resize: function (scale) { root.style.transform = 'scale(' + scale + ')'; },
    ready: function () {
      var fonts = document.fonts ? document.fonts.load('28px "Titan One"', '0123456789$+') : Promise.resolve();
      fonts.then(function () { bridge('ready', '20260923-10'); });
    },
    snapshot: function () {
      return { version: this.version, target: state.target, displayed: state.value, gain: state.gain,
        gainAge: now() - state.gainTime, animating: !!raf, frames: state.frames,
        font: document.fonts ? document.fonts.check('28px "Titan One"', '0123456789$') : null,
        digits: count, width: root.getBoundingClientRect().width };
    },
    odometer: odometer
  };
})();
</script></body></html>]====]

