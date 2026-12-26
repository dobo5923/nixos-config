import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

ShellRoot {
    id: root

    // ------------------------------------------------------------------ fonts
    readonly property string fontMain: "Google Sans Flex"
    readonly property string fontMono: "JetBrains Mono"
    readonly property string iconFont: materialFont.name
    readonly property string home: Quickshell.env("HOME")
    readonly property string wallpaperUrl: "file://" + home + "/.config/rice-caelestia/wallpaper.png"
    FontLoader { id: materialFont; source: Qt.resolvedUrl("fonts/MaterialSymbolsRounded.ttf") }

    // ------------------------------------------------------------------ clock
    property date now: new Date()
    Timer {
        interval: 1000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // ------------------------------------------------------------------ driftwm state
    property var drift: ({ windows: [], zoom: 1.0, layout: "", layout_short: "", fullscreen: false })
    readonly property bool fullscreenActive: drift.fullscreen === true
    readonly property var focusedWindow: {
        const ws = drift.windows || [];
        for (let i = 0; i < ws.length; i++) if (ws[i].is_focused) return ws[i];
        return null;
    }
    function parseDrift(text) {
        try {
            const s = JSON.parse(text).Ok.State;
            drift = {
                windows: s.windows || [],
                zoom: s.zoom || 1,
                layout: s.layout || "",
                layout_short: s.layout_short || "",
                fullscreen: (s.fullscreen || []).length > 0
            };
        } catch (e) {}
    }
    Process {
        id: stateProc
        command: ["driftwm", "msg", "state", "--json"]
        stdout: StdioCollector { onStreamFinished: root.parseDrift(text) }
    }
    Timer {
        interval: 800; repeat: true; running: true; triggeredOnStart: true
        onTriggered: if (!stateProc.running) stateProc.running = true
    }

    // ------------------------------------------------------------------ pointer (for snow brushing)
    property real pointerX: -1000
    property real pointerY: -1000
    property real pointerT: 0
    Process {
        id: cursorProc
        command: ["driftwm", "msg", "cursor", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const c = JSON.parse(text).Ok.Cursor;
                    root.pointerX = c.x;
                    root.pointerY = c.y;
                    root.pointerT = Date.now();
                } catch (e) {}
            }
        }
    }
    Timer {
        interval: 120; repeat: true; running: !root.fullscreenActive
        onTriggered: if (!cursorProc.running) cursorProc.running = true
    }

    // ------------------------------------------------------------------ tray / live system status
    // System tray menu popup state (TrayMenu.qml)
    property bool trayMenuOpen: false
    property var trayMenuHandle: null
    property var trayMenuStack: []
    function openTrayMenu(item) {
        if (!item || !item.hasMenu) return;
        trayMenuStack = [];
        trayMenuHandle = item.menu;
        trayMenuOpen = true;
    }
    function closeTrayMenu() {
        trayMenuOpen = false;
        trayMenuHandle = null;
        trayMenuStack = [];
    }

    // Volume (wpctl / PipeWire)
    property real volume: 0.0
    property bool muted: false
    function parseVolume(t) {
        const m = t.match(/Volume:\s*([0-9.]+)/);
        if (m) {
            volume = parseFloat(m[1]);
            muted = /MUTED/.test(t);
        }
    }
    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: StdioCollector { onStreamFinished: root.parseVolume(text) }
    }
    Timer {
        interval: 1500; repeat: true; running: true; triggeredOnStart: true
        onTriggered: if (!volProc.running) volProc.running = true
    }
    Timer { id: volKick; interval: 200; onTriggered: if (!volProc.running) volProc.running = true }
    function volumeStep(dir) {
        Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", dir > 0 ? "5%+" : "5%-"]);
        volKick.restart();
    }
    function volumeToggleMute() {
        Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]);
        volKick.restart();
    }

    // Network (nmcli)
    property var net: ({ connected: false, type: "none", ssid: "" })
    function parseNet(t) {
        let wifi = null, eth = null;
        const lines = (t || "").split("\n");
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i].trim();
            if (!line) continue;
            const p = line.split(":");
            if (p.length < 3) continue;
            const type = p[1], state = p[2], conn = p.slice(3).join(":");
            if (type === "wifi" && !wifi) wifi = { connected: state === "connected", ssid: conn };
            if (type === "ethernet" && !eth) eth = { connected: state === "connected", ssid: conn };
        }
        if (wifi && wifi.connected) net = { connected: true, type: "wifi", ssid: wifi.ssid };
        else if (eth && eth.connected) net = { connected: true, type: "ethernet", ssid: eth.ssid };
        else net = { connected: false, type: wifi ? "wifi" : "none", ssid: "" };
    }
    Process {
        id: netProc
        command: ["nmcli", "-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device", "status"]
        stdout: StdioCollector { onStreamFinished: root.parseNet(text) }
    }
    Timer {
        interval: 5000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: if (!netProc.running) netProc.running = true
    }
    Timer { id: netKick; interval: 700; onTriggered: if (!netProc.running) netProc.running = true }

    // Bluetooth (bluetoothctl)
    property bool btPowered: false
    function parseBt(t) {
        btPowered = /yes/i.test((t || "").trim());
    }
    Process {
        id: btProc
        command: ["sh", "-c", "bluetoothctl show 2>/dev/null | sed -n 's/^[[:space:]]*Powered: //p' | head -1"]
        stdout: StdioCollector { onStreamFinished: root.parseBt(text) }
    }
    Timer {
        interval: 6000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: if (!btProc.running) btProc.running = true
    }
    Timer { id: btKick; interval: 900; onTriggered: if (!btProc.running) btProc.running = true }
    function btToggle() {
        Quickshell.execDetached(["bluetoothctl", "power", "toggle"]);
        btKick.restart();
    }

    // ------------------------------------------------------------------ weather (Open-Meteo, Tver)
    property var weatherData: ({
        city: "Тверь", temp: 1, desc: "Пасмурно", icon: "cloudy",
        humidity: 90, wind: 8,
        days: [
            { label: "Сегодня", icon: "cloudy", hi: 1, lo: -2 },
            { label: "Пн", icon: "cloudy", hi: 0, lo: -3 },
            { label: "Вт", icon: "snowing", hi: -1, lo: -4 },
            { label: "Ср", icon: "snowing", hi: -2, lo: -5 },
            { label: "Чт", icon: "cloudy", hi: -1, lo: -4 }
        ]
    })

    function wmoInfo(code) {
        if (code === 0) return { desc: "Ясно", icon: "sunny" };
        if (code === 1) return { desc: "Малооблачно", icon: "partly_cloudy_day" };
        if (code === 2) return { desc: "Переменная облачность", icon: "partly_cloudy_day" };
        if (code === 3) return { desc: "Пасмурно", icon: "cloudy" };
        if (code === 45 || code === 48) return { desc: "Туман", icon: "foggy" };
        if (code >= 51 && code <= 57) return { desc: "Морось", icon: "rainy" };
        if (code >= 61 && code <= 67) return { desc: "Дождь", icon: "rainy" };
        if (code >= 71 && code <= 77) return { desc: "Снег", icon: "snowing" };
        if (code >= 80 && code <= 82) return { desc: "Ливень", icon: "rainy" };
        if (code === 85 || code === 86) return { desc: "Снегопад", icon: "snowing" };
        if (code >= 95) return { desc: "Гроза", icon: "thunderstorm" };
        return { desc: "Облачно", icon: "cloudy" };
    }
    function parseWeather(text) {
        try {
            const d = JSON.parse(text);
            const cur = d.current;
            const info = wmoInfo(cur.weather_code);
            const dayNames = ["Вс", "Пн", "Вт", "Ср", "Чт", "Пт", "Сб"];
            const days = [];
            for (let i = 0; i < d.daily.time.length && i < 5; i++) {
                const dt = new Date(d.daily.time[i] + "T12:00:00");
                const di = wmoInfo(d.daily.weather_code[i]);
                days.push({
                    label: i === 0 ? "Сегодня" : dayNames[dt.getDay()],
                    icon: di.icon,
                    hi: d.daily.temperature_2m_max[i],
                    lo: d.daily.temperature_2m_min[i]
                });
            }
            weatherData = {
                city: "Тверь",
                temp: cur.temperature_2m,
                desc: info.desc,
                icon: info.icon,
                humidity: Math.round(cur.relative_humidity_2m),
                wind: Math.round(cur.wind_speed_10m),
                days: days
            };
        } catch (e) {}
    }
    Process {
        id: weatherProc
        command: ["curl", "-s", "--max-time", "12",
            "https://api.open-meteo.com/v1/forecast?latitude=56.8587&longitude=35.9176&current=temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m&daily=weather_code,temperature_2m_max,temperature_2m_min&forecast_days=5&timezone=auto"]
        stdout: StdioCollector { onStreamFinished: root.parseWeather(text) }
    }
    Timer {
        interval: 1800000; repeat: true; running: true; triggeredOnStart: true
        onTriggered: if (!weatherProc.running) weatherProc.running = true
    }

    // ------------------------------------------------------------------ widget ledge layout (for snow piles)
    function ledgesFor(w) {
        const colW = 262, gap = 10, rm = 16;
        const lx = w - rm - colW * 2 - gap;
        const rx = w - rm - colW;
        return [
            { key: "calendar",  x: lx, y: 24,  w: colW },
            { key: "battery",   x: rx, y: 24,  w: colW },
            { key: "weather",   x: rx, y: 154, w: colW },
            { key: "newyear",   x: rx, y: 334, w: colW }
        ];
    }

    DesktopLayer { shell: root }
    FestiveLayer { shell: root }
    DockTop { shell: root }
    DockBot { shell: root }
    TrayMenu { shell: root }
}
