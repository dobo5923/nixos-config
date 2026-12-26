import QtQuick

// Festive snow adapted from cykler-caelestia/shell (modules/festive/Snow.qml, GPL-3.0).
// Trimmed for driftwm: flakes settle on the desktop widget cards and pile along the bottom,
// and the cursor brushes the piles off. No window tracking / Hyprland dependencies.
Item {
    id: root

    property var ledgeSource: null
    property var ledgeKeys: []
    property real ledgeRadius: 18
    property bool settle: true
    property bool ground: true
    property int amount: 110
    property real speed: 1.0
    property real wind: 0.10
    property real floorInset: 0
    property bool running: true
    property bool pointerActive: false
    property point pointer: Qt.point(-1000, -1000)

    // Pile geometry, in pixels
    readonly property real cell: 3
    readonly property real capMax: 10
    readonly property real groundMax: 16
    readonly property real lip: 3
    readonly property real repose: cell * 1.1
    readonly property real capGain: 1.5
    readonly property real groundGain: 0.55
    readonly property real meltTime: 180
    readonly property real sinkRate: 0.04

    readonly property real gravity: 1500
    readonly property int clumpCount: 160
    readonly property real grip: 220
    readonly property real floorY: height - floorInset

    property var caps: ({})
    property var activeCaps: []
    property var groundMap: null
    property var lastWidgetSource: []

    property var flakes: []
    property var dots: []
    property var clumps: []
    property var clumpDots: []
    property int clumpCursor: 0
    property real time: 0
    property real paintClock: 0
    property real meltClock: 0
    property real meltClockLast: 0
    property point lastPointer
    property bool hadPointer: false

    // ---------- Piles ----------

    function makeMap(x, y, w, maxH, inset, taper) {
        const span = Math.max(0, w - inset * 2);
        const n = Math.max(2, Math.floor(span / cell) + 1);
        const len = (n - 1) * cell;
        const hills = [];
        const count = 1 + Math.round(len / 140 + Math.random());
        for (let k = 0; k < count; k++)
            hills.push({ c: Math.random() * len, w: 16 + Math.random() * 22, a: 0.55 + Math.random() * 0.45 });
        const profile = new Array(n);
        const max = new Array(n);
        for (let i = 0; i < n; i++) {
            const x = i * cell;
            let p = 0.08;
            for (const hill of hills) {
                const t = (x - hill.c) / hill.w;
                p += hill.a * Math.exp(-t * t);
            }
            p = Math.min(1, p) * (0.92 + Math.random() * 0.08);
            profile[i] = p;
            const d = Math.min(i, n - 1 - i) * cell;
            const k = taper > 0 ? Math.min(1, d / taper) : 1;
            max[i] = maxH * k * k * (3 - 2 * k) * p;
        }
        return {
            lx: x, w: w, x0: x + inset, x1: x + inset + (n - 1) * cell, y: y,
            n: n, h: new Array(n).fill(0), max: max, profile: profile,
            blocked: [], blockedSig: "", mask: new Array(n).fill(false),
            dirty: false, canvas: null, kind: "widget"
        };
    }

    function surfaceAt(map, x) {
        const i = Math.round((x - map.x0) / cell);
        if (i < 0 || i >= map.n || map.mask[i]) return NaN;
        return map.y - map.h[i];
    }

    function deposit(map, x, amt) {
        const h = map.h;
        const max = map.max;
        const n = map.n;
        const i = Math.round((x - map.x0) / cell);
        for (let k = -6; k <= 6; k++) {
            const j = i + k;
            if (j >= 0 && j < n)
                h[j] = Math.min(max[j], h[j] + amt * (0.35 + map.profile[j]) * Math.exp(-(k * k) / 10));
        }
        for (let pass = 0; pass < 2; pass++) {
            const from = Math.max(0, i - 10);
            const to = Math.min(n - 2, i + 10);
            for (let j = from; j <= to; j++) {
                const d = h[j] - h[j + 1];
                if (Math.abs(d) <= repose) continue;
                const hi = d > 0 ? j : j + 1;
                const lo = d > 0 ? j + 1 : j;
                const move = Math.min((Math.abs(d) - repose) / 2, max[lo] - h[lo]);
                if (move > 0) { h[hi] -= move; h[lo] += move; }
            }
        }
        map.dirty = true;
    }

    function syncCanvas(map) {
        const c = map.canvas;
        if (!c) return;
        c.x = map.lx;
        c.y = map.y - capMax - 4;
        c.width = map.w;
    }

    // ---------- Clumps ----------

    function throwClump(x, y, vx, vy, size, from, grace) {
        const i = clumpCursor % clumpCount;
        clumpCursor++;
        const c = clumps[i];
        const dot = clumpDots[i];
        if (!c || !dot) return;
        c.on = true;
        c.x = x - size / 2 + (Math.random() - 0.5) * cell * 2;
        c.y = y - size - Math.random() * 4;
        c.vx = Math.max(-650, Math.min(650, vx * 0.6)) * (0.7 + Math.random() * 0.6) + (Math.random() - 0.5) * 160;
        c.vy = Math.max(-700, Math.min(400, vy * 0.6)) * (0.7 + Math.random() * 0.6) - 40 - Math.random() * 180;
        c.size = size;
        c.from = from;
        c.grace = grace === undefined ? 0.15 : grace;
        dot.width = size;
        dot.height = size;
        dot.x = c.x;
        dot.y = c.y;
        dot.visible = true;
    }

    function updateWidgets() {
        // Wait until the surface has its real size: ledges are computed from it.
        if (width <= 0) return;
        const keys = [];
        let moved = false;
        for (const l of lastWidgetSource) {
            let map = caps[l.key];
            if (map && (Math.abs(map.lx - l.x) > 0.5 || map.y !== l.y || Math.abs(map.w - l.w) > 0.5)) {
                // Layout resolution changed: drop the old pile, rebuild at the new spot.
                caps[l.key] = null;
                map = null;
                moved = true;
            }
            if (!map) {
                map = makeMap(l.x, l.y, l.w, capMax, ledgeRadius * 0.8, ledgeRadius * 0.9);
                map.kind = "widget";
                caps[l.key] = map;
            }
            keys.push(l.key);
        }
        for (const key in caps) {
            if (caps[key] && caps[key].kind === "widget" && !keys.includes(key))
                delete caps[key];
        }
        if (moved) {
            ledgeKeys = [];
            Qt.callLater(() => root.updateWidgets());
            return;
        }
        if (JSON.stringify(keys) !== JSON.stringify(ledgeKeys))
            ledgeKeys = keys;
        activeCaps = ledgeKeys.map(k => caps[k]).filter(m => !!m);
    }

    function resetGround() {
        groundMap = width > 0 ? makeMap(0, floorY, width, groundMax, 0, 24) : null;
    }

    // ---------- Drawing ----------

    function paintPile(ctx, map, base, offsetX, lip, canvasH) {
        ctx.reset();
        const dust = 0.4;
        const n = map.n;
        const h = new Array(n);
        for (let i = 0; i < n; i++)
            h[i] = map.mask[i] ? 0 : Math.max(0, map.h[i] - dust);
        const px = i => map.x0 - offsetX + i * cell;
        const runs = [];
        for (let i = 0; i < n; i++) {
            if (h[i] <= 0) continue;
            let e = i;
            while (e + 1 < n && h[e + 1] > 0) e++;
            runs.push([Math.max(0, i - 1), Math.min(n - 1, e + 1)]);
            i = e;
        }
        if (runs.length === 0) return;

        const topPath = (a, b) => {
            for (let i = a + 1; i <= b; i++) {
                const mx = (px(i - 1) + px(i)) / 2;
                const my = base - (h[i - 1] + h[i]) / 2;
                ctx.quadraticCurveTo(px(i - 1), base - h[i - 1], mx, my);
            }
            ctx.lineTo(px(b), base - h[b]);
        };

        const grad = ctx.createLinearGradient(0, base - capMax, 0, base + lip);
        grad.addColorStop(0, "#ffffff");
        grad.addColorStop(0.55, "#eef3fa");
        grad.addColorStop(1, "#c9d6ea");

        ctx.beginPath();
        for (const [a, b] of runs) {
            ctx.moveTo(px(a), base);
            ctx.lineTo(px(a), base - h[a]);
            topPath(a, b);
            ctx.lineTo(px(b), base);
            if (lip > 0) {
                for (let i = b; i >= a; i--)
                    ctx.lineTo(px(i), base + Math.min(lip, h[i] * 0.35));
            }
            ctx.closePath();
        }
        ctx.shadowColor = Qt.rgba(0, 0, 0, 0.28);
        ctx.shadowBlur = 5;
        ctx.shadowOffsetY = 1;
        ctx.fillStyle = grad;
        ctx.fill();

        ctx.shadowColor = "transparent";
        ctx.beginPath();
        for (const [a, b] of runs) {
            ctx.moveTo(px(a), base - h[a]);
            topPath(a, b);
        }
        ctx.lineWidth = 1.2;
        ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.95);
        ctx.stroke();

        for (const r of map.blocked)
            ctx.clearRect(r[0] - offsetX - 2, 0, r[1] - r[0] + 4, canvasH);
    }

    // ---------- Flakes ----------

    function spawn(f, anywhere) {
        const w = width;
        f.depth = Math.random();
        f.size = 2.2 + f.depth * 4.5 + Math.random() * 0.8;
        f.vy = (35 + f.depth * 75) * (0.85 + Math.random() * 0.3);
        f.phase = Math.random() * Math.PI * 2;
        f.freq = 0.4 + Math.random() * 1.1;
        f.sway = (6 + Math.random() * 18) * (0.5 + f.depth);
        f.x = -w * 0.15 + Math.random() * w * 1.3 - wind * w * 0.15;
        f.y = anywhere ? (Math.random() * height * 1.25 - height * 0.25) : -f.size - Math.random() * 60;
        f.pick = Math.random();
    }

    readonly property url flakeSprite: Qt.resolvedUrl("assets/snowflake.png")
    readonly property url softSprite: Qt.resolvedUrl("assets/snowflake_soft.png")
    function applyLook(dot, f) {
        const big = f.depth > 0.80;
        dot.source = big ? softSprite : flakeSprite;
        const s = f.size * (big ? 3.2 : 2.4);
        dot.width = s;
        dot.height = s;
        dot.opacity = 0.38 + f.depth * 0.55;
    }

    function syncFlakes() {
        if (width <= 0 || height <= 0) return;
        const next = flakes.slice(0, amount);
        for (let i = next.length; i < amount; i++) {
            const f = {};
            spawn(f, true);
            next.push(f);
        }
        flakes = next;
        for (let i = 0; i < amount; i++) {
            if (dots[i]) applyLook(dots[i], flakes[i]);
        }
    }

    function landing(cx, prevBottom, bottom, skip, widgetsOk, pick) {
        const maps = activeCaps;
        if (pick !== undefined) {
            // Distribute flakes over every card of a column, so lower cards gather snow too.
            const matches = [];
            for (let m = 0; m < maps.length; m++) {
                const map = maps[m];
                if (map === skip || cx < map.x0 || cx > map.x1) continue;
                if (map.kind === "widget" && !widgetsOk) continue;
                matches.push(map);
            }
            if (matches.length === 0) return null;
            const map = matches[Math.min(matches.length - 1, Math.floor(pick * matches.length))];
            const s = surfaceAt(map, cx);
            if (!isNaN(s) && prevBottom <= s + 1 && bottom >= s) return map;
            return null;
        }
        for (let m = 0; m < maps.length; m++) {
            const map = maps[m];
            if (map === skip || cx < map.x0 || cx > map.x1) continue;
            if (map.kind === "widget" && !widgetsOk) continue;
            const s = surfaceAt(map, cx);
            if (!isNaN(s) && prevBottom <= s + 1 && bottom >= s) return map;
        }
        return null;
    }

    function brush(dt) {
        if (!pointerActive) { hadPointer = false; return; }
        const px = pointer.x;
        const py = pointer.y;
        if (!hadPointer) {
            hadPointer = true;
            lastPointer = Qt.point(px, py);
            return;
        }
        const dx = px - lastPointer.x;
        const dy = py - lastPointer.y;
        lastPointer = Qt.point(px, py);
        const moved = Math.hypot(dx, dy);
        if (moved < 0.5) return;

        const pvx = dx / Math.max(0.008, dt);
        const pvy = dy / Math.max(0.008, dt);
        const radius = 16;
        const widgetsOk = settle;

        const maps = [...activeCaps];
        if (ground && groundMap) maps.push(groundMap);
        for (const map of maps) {
            if (map.kind === "widget" && !widgetsOk) continue;
            if (px < map.x0 - radius || px > map.x1 + radius) continue;
            const top = map.y - map.max.reduce((a, b) => Math.max(a, b), 0) - 8;
            const reach = map.kind === "widget" ? 32 : 6;
            if (py < top || py > map.y + reach) continue;

            const from = Math.floor((Math.min(px, px - dx) - radius - map.x0) / cell);
            const to = Math.ceil((Math.max(px, px - dx) + radius - map.x0) / cell);
            const dir = dx >= 0 ? 1 : -1;
            const throwX = dir * Math.max(160, Math.min(500, Math.abs(pvx) * 0.5));
            const throwY = Math.min(-120, Math.max(-500, pvy * 0.4 - 160));
            const stride = 2;
            let changed = false;
            for (let i = Math.max(0, from); i <= Math.min(map.n - 1, to); i++) {
                const take = map.h[i];
                if (take <= 0.05 || map.mask[i]) continue;
                map.h[i] = 0;
                changed = true;
                if (i % stride === 0 && take > 0.15)
                    throwClump(map.x0 + i * cell, map.y - take, throwX, throwY, Math.min(8, 2.5 + take * 0.7 + Math.random()), map, 2);
            }
            if (changed) map.dirty = true;
        }

        const reach = 60;
        for (let i = 0; i < flakes.length; i++) {
            const f = flakes[i];
            const fx = f.x + f.size / 2 - px;
            const fy = f.y + f.size / 2 - py;
            const d2 = fx * fx + fy * fy;
            if (d2 > reach * reach) continue;
            const d = Math.max(4, Math.sqrt(d2));
            const push = (1 - d / reach) * Math.min(1, moved / 6);
            f.x += (fx / d) * push * 14 + dx * push * 0.6;
            f.y += (fy / d) * push * 6 + dy * push * 0.3;
        }
    }

    function step(dt) {
        time += dt;
        const w = width;
        const h = height;
        const gust = (Math.sin(time * 0.11) * 0.6 + Math.sin(time * 0.29 + 1.3) * 0.4) * 18;
        const windV = wind * 90 + gust;
        const widgetsOk = settle;
        const landGround = ground && groundMap;

        brush(dt);

        for (let i = 0; i < flakes.length; i++) {
            const f = flakes[i];
            const dot = dots[i];
            if (!dot) continue;

            const prevBottom = f.y + f.size;
            f.x += (windV * (0.4 + 0.6 * f.depth) + Math.sin(f.phase + time * f.freq) * f.sway) * dt;
            f.y += f.vy * speed * dt;

            const bottom = f.y + f.size;
            const cx = f.x + f.size / 2;
            let done = false;

            if (f.depth > 0.45) {
                const map = landing(cx, prevBottom, bottom, null, widgetsOk, f.pick);
                if (map) {
                    deposit(map, cx, f.size * capGain * (0.6 + Math.random() * 0.8));
                    done = true;
                }
            }
            if (!done && landGround) {
                const s = surfaceAt(groundMap, cx);
                if (!isNaN(s) && bottom >= s) {
                    deposit(groundMap, cx, f.size * groundGain * (0.6 + Math.random() * 0.8));
                    done = true;
                }
            }
            if (!done && f.y > h) done = true;

            if (done) {
                spawn(f, false);
                applyLook(dot, f);
            } else if (f.x < -w * 0.2) {
                f.x += w * 1.4;
            } else if (f.x > w * 1.2) {
                f.x -= w * 1.4;
            }
            dot.x = f.x - f.size * 0.7;
            dot.y = f.y - f.size * 0.7;
        }

        for (let i = 0; i < clumps.length; i++) {
            const c = clumps[i];
            if (!c.on) continue;
            const dot = clumpDots[i];
            const prevBottom = c.y + c.size;
            c.vy = Math.min(900, c.vy + gravity * dt);
            c.vx *= Math.exp(-dt * 1.2);
            c.x += (c.vx + windV * 0.3) * dt;
            c.y += c.vy * dt;
            c.grace -= dt;

            const bottom = c.y + c.size;
            const cx = c.x + c.size / 2;
            let done = false;

            if (c.vy > 0) {
                const map = landing(cx, prevBottom, bottom, c.grace > 0 ? c.from : null, widgetsOk);
                if (map) {
                    deposit(map, cx, c.size * 0.45);
                    done = true;
                } else if (landGround) {
                    const s = surfaceAt(groundMap, cx);
                    if (!isNaN(s) && bottom >= s) {
                        deposit(groundMap, cx, c.size * 0.25);
                        done = true;
                    }
                }
            }
            if (done || c.y > h + 20 || c.x < -50 || c.x > w + 50) {
                c.on = false;
                if (dot) dot.visible = false;
            } else if (dot) {
                dot.x = c.x;
                dot.y = c.y;
            }
        }

        meltClock += dt;
        if (meltClock >= 1) {
            const keep = Math.exp(-meltClock / meltTime);
            meltClockLast = meltClock;
            meltClock = 0;
            for (const map of [...activeCaps, groundMap]) {
                if (!map) continue;
                let any = false;
                const prof = map.profile;
                for (let j = 0; j < map.n; j++) {
                    if (map.h[j] > 0.05) {
                        const sink = sinkRate * meltClockLast * (prof ? 0.05 + 2.2 * Math.pow(1 - Math.min(1, prof[j]), 1.5) : 1);
                        map.h[j] = Math.max(0, map.h[j] * keep - sink);
                        any = true;
                    }
                }
                if (any) map.dirty = true;
            }
        }

        paintClock += dt;
        if (paintClock >= 0.05) {
            paintClock = 0;
            for (const map of activeCaps) {
                if (map.dirty && map.canvas) {
                    map.dirty = false;
                    map.canvas.requestPaint();
                }
            }
            if (groundMap && groundMap.dirty && groundCanvas.visible) {
                groundMap.dirty = false;
                groundCanvas.requestPaint();
            }
        }
    }

    onLedgeSourceChanged: {
        if (ledgeSource) {
            lastWidgetSource = ledgeSource;
            updateWidgets();
        }
    }
    onWidthChanged: {
        resetGround();
        if (flakes.length === 0) syncFlakes();
    }
    onHeightChanged: {
        if (flakes.length === 0) syncFlakes();
    }
    onFloorYChanged: {
        if (groundMap) groundMap.y = floorY;
    }

    Component.onCompleted: {
        if (ledgeSource) lastWidgetSource = ledgeSource;
        const cl = [];
        for (let i = 0; i < clumpCount; i++) cl.push({ on: false });
        clumps = cl;
        resetGround();
        syncFlakes();
        updateWidgets();
    }

    Timer {
        property real last: 0
        interval: 33
        repeat: true
        running: root.running && root.visible
        onRunningChanged: last = Date.now()
        onTriggered: {
            const now = Date.now();
            const dt = Math.min(0.05, (now - last) / 1000);
            last = now;
            if (dt > 0) root.step(dt);
        }
    }

    // The flakes
    Item {
        anchors.fill: parent
        z: 1
        Repeater {
            model: root.amount
            onItemAdded: (index, item) => {
                root.dots[index] = item;
                if (root.flakes[index]) root.applyLook(item, root.flakes[index]);
            }
            onItemRemoved: (index, item) => {
                if (root.dots[index] === item) root.dots[index] = null;
            }
            Image {
                x: -40; y: -40
                width: 10; height: 10
                fillMode: Image.Stretch
                smooth: true
                source: root.flakeSprite
            }
        }
    }

    // Ground pile
    Canvas {
        id: groundCanvas
        visible: root.ground
        z: 0
        x: 0
        y: root.floorY - height
        width: root.width
        height: root.groundMax + 4

        onPaint: {
            if (root.groundMap)
                root.paintPile(getContext("2d"), root.groundMap, height, root.groundMap.lx, 0, height);
        }
    }

    // Snow resting on the widget cards
    Item {
        anchors.fill: parent
        z: 2
        visible: root.settle
        Repeater {
            model: root.ledgeKeys
            Pile {}
        }
        Repeater {
            model: root.clumpCount
            onItemAdded: (index, item) => root.clumpDots[index] = item
            onItemRemoved: (index, item) => {
                if (root.clumpDots[index] === item) root.clumpDots[index] = null;
            }
            Rectangle {
                visible: false
                radius: width / 2
                color: "#f6f9ff"
                border.width: 0.5
                border.color: "#d7e1ee"
            }
        }
    }

    component Pile: Canvas {
        id: pile
        required property string modelData
        property var map: null
        height: root.capMax + 4 + root.lip + 2
        Component.onCompleted: {
            map = root.caps[modelData] ?? null;
            if (map) {
                map.canvas = pile;
                root.syncCanvas(map);
                requestPaint();
            }
        }
        Component.onDestruction: {
            if (map && map.canvas === pile) map.canvas = null;
        }
        onPaint: {
            if (map)
                root.paintPile(getContext("2d"), map, root.capMax + 4, map.lx, root.lip, height);
        }
    }
}
