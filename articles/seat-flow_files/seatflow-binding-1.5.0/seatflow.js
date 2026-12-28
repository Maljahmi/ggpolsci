// The interactive seat flow of ggpolsci: seat_flow_widget() in R.
// One SVG, drawn again when the view changes. No other library is needed.
HTMLWidgets.widget({
  name: "seatflow",
  type: "output",
  factory: function (el, width, height) {
    var NS = "http://www.w3.org/2000/svg";
    var W = 900, H = 560, X0 = 190, X1 = 710, BW = 16, TOP = 50, BOTTOM = H - 10;
    var data = null, view = "all", focus = null;
    var wrap, title, buttons, svg, tip, caption;

    function esc(s) {
      return String(s).replace(/[&<>"']/g, function (c) {
        return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c];
      });
    }
    function make(tag, attrs, parent) {
      var e = document.createElementNS(NS, tag);
      for (var k in attrs) e.setAttribute(k, attrs[k]);
      (parent || svg).appendChild(e);
      return e;
    }
    function plural(n, one, many) { return n + " " + (n === 1 ? one : many); }
    function seatWord(n) { return plural(n, "seat", "seats"); }

    // spread labels apart: at least `gap` between neighbors, inside [lo, hi]
    function dodge(items, gap, lo, hi) {
      items.sort(function (a, b) { return a.y - b.y; });
      for (var i = 1; i < items.length; i++) {
        if (items[i].y - items[i - 1].y < gap) items[i].y = items[i - 1].y + gap;
      }
      var over = items.length ? items[items.length - 1].y - hi : 0;
      if (over > 0) {
        items[items.length - 1].y -= over;
        for (var j = items.length - 2; j >= 0; j--) {
          if (items[j + 1].y - items[j].y < gap) items[j].y = items[j + 1].y - gap;
        }
      }
      return items.length === 0 || items[0].y >= lo - 0.5;
    }

    function rows() {
      return data.rows.filter(function (r) { return view === "all" || r.kind === "changed"; });
    }
    function color(cat) { return data.colors[cat] || "#999999"; }

    function ribbonPath(xa, xb, y0, y1, h) {
      var mx = (xa + xb) / 2;
      return "M" + xa + "," + y0 + " C" + mx + "," + y0 + " " + mx + "," + y1 + " " + xb + "," + y1 +
        " L" + xb + "," + (y1 + h) + " C" + mx + "," + (y1 + h) + " " + mx + "," + (y0 + h) + " " +
        xa + "," + (y0 + h) + " Z";
    }

    function ribbonTip(r) {
      if (r.kind === "held") return "<b>" + esc(r.from) + "</b> kept " + seatWord(r.seats);
      if (r.kind === "new") return "<b>New seats</b> won by " + esc(r.to) + ": " + r.seats;
      if (r.kind === "abolished") return "<b>Abolished seats</b> held by " + esc(r.from) + ": " + r.seats;
      var t = "<b>" + esc(r.from) + " to " + esc(r.to) + "</b><br>" + seatWord(r.seats);
      if (data.redrawn_given && r.redrawn > 0) t += " (" + r.redrawn + " in redrawn districts)";
      return t;
    }
    function partyTip(p) {
      var all = data.rows;
      if (p === "New seat" || p === "Abolished") {
        var m = all.filter(function (r) { return r.kind === (p === "New seat" ? "new" : "abolished"); });
        var nn = m.reduce(function (s, r) { return s + r.seats; }, 0);
        return "<b>" + (p === "New seat" ? "New seats" : "Abolished seats") + "</b><br>" + seatWord(nn);
      }
      var sum = function (a) { return a.reduce(function (s, r) { return s + r.seats; }, 0); };
      var kept = sum(all.filter(function (r) { return r.kind === "held" && r.from === p; }));
      var won = all.filter(function (r) { return r.kind === "changed" && r.to === p; });
      var lost = all.filter(function (r) { return r.kind === "changed" && r.from === p; });
      var top = function (a, key, word) {
        return a.slice().sort(function (x, y) { return y.seats - x.seats; }).slice(0, 3)
          .map(function (r) { return r.seats + " " + word + " " + esc(r[key]); }).join(", ");
      };
      var w = sum(won), l = sum(lost), net = w - l;
      var t = "<b>" + esc(p) + "</b><br>Kept " + kept;
      if (w > 0) t += "<br>Won " + w + ": " + top(won, "from", "from");
      if (l > 0) t += "<br>Lost " + l + ": " + top(lost, "to", "to");
      t += "<br>Net " + (net > 0 ? "+" : "") + net;
      return t;
    }
    function show(e, html) {
      var b = el.getBoundingClientRect();
      tip.innerHTML = html;
      tip.style.opacity = 1;
      var x = e.clientX - b.left + 14, y = e.clientY - b.top + 12;
      if (x + tip.offsetWidth > b.width) x = e.clientX - b.left - tip.offsetWidth - 14;
      tip.style.left = x + "px";
      tip.style.top = y + "px";
    }
    function hide() { tip.style.opacity = 0; focus = null; restyle(); }
    function restyle() {
      var items = svg.querySelectorAll("[data-flow]");
      for (var i = 0; i < items.length; i++) {
        var r = items[i].__row;
        var on = !focus || focus === r || focus === r.from || focus === r.to;
        items[i].setAttribute("opacity", on ? 1 : 0.12);
      }
    }

    function draw() {
      while (svg.firstChild) svg.removeChild(svg.firstChild);
      var fl = rows();
      var orderL = view === "all" ? data.order_all : data.order_changed_left;
      var orderR = view === "all" ? data.order_all : data.order_changed_right;
      var rank = function (r) {
        return r.kind === "held" ? 0 : r.kind === "changed" ? (r.small ? 2 : 3) : 1;
      };
      var total = fl.reduce(function (s, r) { return s + r.seats; }, 0);
      var cats = function (side, order) {
        return order.filter(function (p) { return fl.some(function (r) { return r[side] === p; }); });
      };
      var nb = Math.max(cats("from", orderL).length, cats("to", orderR).length);
      var gap = 14, k = (BOTTOM - TOP - gap * (nb - 1)) / total;
      function stack(side, other, own, far) {
        var pos = new Map(), tops = {}, tots = {}, y = TOP;
        own.forEach(function (p) {
          var mine = fl.filter(function (r) { return r[side] === p; }).sort(function (a, b) {
            return far.indexOf(a[other]) - far.indexOf(b[other]);
          });
          var t = mine.reduce(function (s, r) { return s + r.seats; }, 0);
          if (!t) return;
          tops[p] = y; tots[p] = t;
          var yy = y;
          mine.forEach(function (r) { pos.set(r, yy); yy += r.seats * k; });
          y += t * k + gap;
        });
        return { pos: pos, tops: tops, tots: tots };
      }
      var L = stack("from", "to", orderL, orderR), R = stack("to", "from", orderR, orderL);
      var xa = X0 + BW, xb = X1, mx = (xa + xb) / 2;
      var ribbonLabels = [];
      fl.slice().sort(function (a, b) { return rank(a) - rank(b); }).forEach(function (r) {
        var y0 = L.pos.get(r), y1 = R.pos.get(r), h = r.seats * k;
        var c = r.kind === "held" ? color(r.from) : r.kind === "changed" ? color(r.to) :
          color(r.kind === "new" ? "New seat" : "Abolished");
        var op = r.kind === "held" ? 0.25 : r.kind === "changed" ? (r.small ? 0.45 : 0.9) : 0.5;
        var g = make("g", { "data-flow": "1" });
        g.__row = r;
        make("path", { d: ribbonPath(xa, xb, y0, y1, h), fill: c, "fill-opacity": op }, g);
        if (r.kind === "changed" && data.redrawn_given && r.redrawn > 0) {
          make("path", { d: ribbonPath(xa, xb, y0, y1, r.redrawn * k), fill: "none",
            stroke: data.ink, "stroke-width": 0.8 }, g);
        }
        g.addEventListener("mouseenter", function () { focus = r; restyle(); });
        g.addEventListener("mousemove", function (e) { show(e, ribbonTip(r)); });
        g.addEventListener("mouseleave", hide);
        var labelled = (r.kind === "changed" && !r.small) ||
          (r.kind === "held" && r.seats >= data.label_min);
        if (labelled) {
          var txt = r.kind === "held" ? r.from + " kept " + r.seats : r.from + " to " + r.to + " " + r.seats;
          if (r.kind === "changed" && data.redrawn_given && r.redrawn > 0) txt += " (" + r.redrawn + " redrawn)";
          ribbonLabels.push({ r: r, y: (y0 + y1) / 2 + h / 2, txt: txt, held: r.kind === "held" });
        }
      });
      // the ribbon labels: all if they fit, else the changes only, else none
      var fit = ribbonLabels.map(function (l) { return { r: l.r, y: l.y, txt: l.txt, held: l.held }; });
      if (!dodge(fit, 17, TOP, BOTTOM)) {
        fit = ribbonLabels.filter(function (l) { return !l.held; });
        if (!dodge(fit, 17, TOP, BOTTOM)) fit = [];
      }
      fit.forEach(function (l) {
        var g = make("g", { "data-flow": "1", "pointer-events": "none" });
        g.__row = l.r;
        var t = make("text", { x: mx, y: l.y + 4, "text-anchor": "middle", "font-size": 12,
          "font-weight": l.held ? 400 : 700, fill: data.ink }, g);
        t.textContent = l.txt;
        var bb;
        try { bb = t.getBBox(); } catch (e) { bb = null; }
        if (!bb || bb.width === 0) {
          var wd = l.txt.length * 6.8;
          bb = { x: mx - wd / 2, y: l.y - 8, width: wd, height: 15 };
        }
        var bg = make("rect", { x: bb.x - 5, y: bb.y - 2, width: bb.width + 10, height: bb.height + 4,
          rx: 3, fill: data.paper, "fill-opacity": 0.9 }, g);
        g.insertBefore(bg, t);
      });
      // the blocks and their labels
      [["from", L, X0, "end", X0 - 8], ["to", R, X1, "start", X1 + BW + 8]].forEach(function (s) {
        var S = s[1], labs = [];
        Object.keys(S.tops).forEach(function (p) {
          var y = S.tops[p], h = S.tots[p] * k;
          var b = make("rect", { x: s[2], y: y, width: BW, height: Math.max(h, 1.5), fill: color(p) });
          b.style.cursor = "pointer";
          labs.push({ p: p, y: y + h / 2, n: S.tots[p] });
          b.addEventListener("mouseenter", function () { focus = p; restyle(); });
          b.addEventListener("mousemove", function (e) { show(e, partyTip(p)); });
          b.addEventListener("mouseleave", hide);
        });
        dodge(labs, 16, TOP, BOTTOM);
        labs.forEach(function (l) {
          var t = make("text", { x: s[4], y: l.y + 5, "text-anchor": s[3], "font-size": 14,
            "font-weight": 700, fill: data.ink });
          t.textContent = l.p + "  " + l.n;
          t.style.cursor = "pointer";
          t.addEventListener("mouseenter", function () { focus = l.p; restyle(); });
          t.addEventListener("mousemove", function (e) { show(e, partyTip(l.p)); });
          t.addEventListener("mouseleave", hide);
        });
      });
      var sub = view === "all" ? ["", ""] : ["lost by", "won by"];
      [[X0 + BW / 2, data.periods[0], sub[0]], [X1 + BW / 2, data.periods[1], sub[1]]].forEach(function (h) {
        var t = make("text", { x: h[0], y: TOP - (h[2] ? 24 : 12), "text-anchor": "middle",
          "font-size": 16, "font-weight": 700, fill: data.ink });
        t.textContent = h[1];
        if (h[2]) {
          var u = make("text", { x: h[0], y: TOP - 8, "text-anchor": "middle", "font-size": 12,
            fill: data.ink, "fill-opacity": 0.65 });
          u.textContent = h[2];
        }
      });
      title.textContent = view === "all" ? data.title_all : data.title_changed;
      caption.textContent = view === "all" ? data.caption_all : data.caption_changed;
      var bs = buttons.querySelectorAll("button");
      for (var i = 0; i < bs.length; i++) {
        var on = bs[i].getAttribute("data-view") === view;
        bs[i].style.background = on ? data.ink : "transparent";
        bs[i].style.color = on ? data.paper : data.ink;
        bs[i].setAttribute("aria-pressed", on ? "true" : "false");
      }
    }

    function build() {
      el.innerHTML = "";
      el.style.position = "relative";
      el.style.fontFamily = "system-ui, -apple-system, \"Segoe UI\", Helvetica, Arial, sans-serif";
      wrap = document.createElement("div");
      wrap.style.background = data.paper;
      wrap.style.color = data.ink;
      wrap.style.padding = "12px 4px 8px";
      el.appendChild(wrap);
      title = document.createElement("div");
      title.style.cssText = "font-weight:700;font-size:1.2em;margin:0 0 8px";
      wrap.appendChild(title);
      buttons = document.createElement("div");
      buttons.style.cssText = "display:flex;gap:8px;flex-wrap:wrap;align-items:center;margin-bottom:4px";
      wrap.appendChild(buttons);
      if (data.changed > 0) {
        [["all", "All " + data.n + " seats"], ["changed", "Only seats that changed hands"]].forEach(function (b) {
          var x = document.createElement("button");
          x.type = "button";
          x.textContent = b[1];
          x.setAttribute("data-view", b[0]);
          x.style.cssText = "font:inherit;font-size:0.9em;border:1px solid;border-radius:16px;padding:4px 12px;cursor:pointer";
          x.style.borderColor = data.ink;
          x.addEventListener("click", function () { view = b[0]; draw(); });
          buttons.appendChild(x);
        });
      }
      var hint = document.createElement("span");
      hint.textContent = "Hover or tap a party or a ribbon.";
      hint.style.cssText = "font-size:0.85em;opacity:0.65;margin-left:4px";
      buttons.appendChild(hint);
      svg = document.createElementNS(NS, "svg");
      svg.setAttribute("viewBox", "0 0 " + W + " " + H);
      svg.setAttribute("role", "img");
      svg.setAttribute("aria-label", data.aria);
      svg.style.cssText = "width:100%;height:auto;display:block;font-family:inherit";
      wrap.appendChild(svg);
      caption = document.createElement("div");
      caption.style.cssText = "font-size:0.8em;opacity:0.7;margin-top:6px;line-height:1.4";
      wrap.appendChild(caption);
      tip = document.createElement("div");
      tip.style.cssText = "position:absolute;pointer-events:none;padding:6px 10px;border-radius:6px;" +
        "font-size:0.85em;line-height:1.35;opacity:0;transition:opacity .1s;z-index:10;max-width:320px";
      tip.style.background = data.ink;
      tip.style.color = data.paper;
      el.appendChild(tip);
    }

    return {
      renderValue: function (x) {
        data = x;
        data.rows = HTMLWidgets.dataframeToD3(x.rows);
        view = x.changed > 0 ? x.view : "all";
        focus = null;
        build();
        draw();
      },
      resize: function () {}
    };
  }
});
