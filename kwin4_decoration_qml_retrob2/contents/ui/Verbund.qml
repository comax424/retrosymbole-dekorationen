// SPDX-License-Identifier: GPL-2.0-or-later
// Reiterverbund: merkt sich, welche Fenster zusammengehören, und hält sie deckungsgleich.
// Nutzt KWins Skriptschnittstelle (org.kde.kwin), die auch in der Dekoration erreichbar ist.
pragma Singleton
import QtQuick
import org.kde.kwin as KWin

Item {
    id: verbund
    property int stand: 0               // zählt hoch, damit Bindungen neu auswerten
    property var gruppen: []            // [{ members: [Window], current: Window }]
    property var angemeldet: []         // [{ win: Window, deco: Dekoration }]
    property bool busy: false

    function eigenesFenster(client) {
        const a = KWin.Workspace.activeWindow;
        if (client.active)
            return a && a.caption === client.caption ? a : null;
        // Inaktiv: nur wenn Titel und Größe eindeutig sind, sonst bis zur Aktivierung warten
        const hits = KWin.Workspace.stackingOrder.filter(w => w !== a && w.caption === client.caption
            && Math.abs(w.clientGeometry.width - client.width) < 1 && Math.abs(w.clientGeometry.height - client.height) < 1);
        return hits.length === 1 ? hits[0] : null;
    }
    function anmelden(win, deco) { abmelden(deco); angemeldet.push({win: win, deco: deco}); }
    function abmelden(deco) { angemeldet = angemeldet.filter(e => e.deco !== deco); }
    function gruppeVon(win) { return gruppen.find(g => g.members.includes(win)) ?? null; }

    function aktivieren(win) { KWin.Workspace.activeWindow = win; }
    function nachVorn(win) {
        const g = gruppeVon(win);
        if (g && g.current !== win) { g.current = win; stand++; angleichen(win); }
    }
    // Erst nach dem laufenden Ereignis abgleichen: KWin meldet die Größe vor dem Zustand "maximiert".
    function nachziehen() { gruppen.forEach(g => angleichen(g.current)); }
    // Das vordere Fenster gibt Lage und Zustand vor, die anderen folgen.
    function angleichen(win) {
        const g = gruppeVon(win);
        if (!g || g.current !== win || busy)
            return;
        busy = true;
        const full = win.maximizeMode === 3, f = win.frameGeometry;
        for (const w of g.members) {
            if (w === win)
                continue;
            if ((w.maximizeMode === 3) !== full)
                w.setMaximize(full, full);
            if (!full && (w.x !== f.x || w.y !== f.y || w.width !== f.width || w.height !== f.height))
                w.frameGeometry = {x: f.x, y: f.y, width: f.width, height: f.height};
            if (!w.onAllDesktops && String(w.desktops) !== String(win.desktops))
                w.desktops = win.desktops;
        }
        busy = false;
    }
    function minimiert(win) {
        const g = gruppeVon(win);
        if (!g || busy)
            return;
        busy = true;
        for (const w of g.members)
            w.minimized = win.minimized;
        busy = false;
    }
    function verbinden(win, target) {
        const a = gruppeVon(win) ?? {members: [win]};
        const b = gruppeVon(target) ?? {members: [target]};
        if (a === b)
            return;
        gruppen = gruppen.filter(g => g !== a && g !== b);
        gruppen.push({members: b.members.concat(a.members), current: target});
        angleichen(target);
        gruppeVon(win).current = win;
        stand++;
        aktivieren(win);
    }
    function loesen(win) {
        austragen(win);
        const f = win.frameGeometry;
        if (win.maximizeMode === 0)
            win.frameGeometry = {x: f.x + 40, y: f.y + 40, width: f.width, height: f.height};
        aktivieren(win);
    }
    function austragen(win) {
        const g = gruppeVon(win);
        if (!g)
            return null;
        const i = g.members.indexOf(win);
        g.members = g.members.filter(w => w !== win);
        const next = g.members[Math.min(i, g.members.length - 1)];
        if (g.current === win)
            g.current = next;
        if (g.members.length < 2)
            gruppen = gruppen.filter(x => x !== g);
        stand++;
        return next;
    }
    // Reiter wurde losgelassen: liegt der Mauszeiger auf dem Reiter eines anderen Fensters?
    function abgelegt(win) {
        const p = KWin.Workspace.cursorPos, own = gruppeVon(win)?.members ?? [win];
        const order = KWin.Workspace.stackingOrder;
        for (let i = order.length - 1; i >= 0; i--) {
            const w = order[i], f = w.frameGeometry;
            if (own.includes(w) || w.minimized || w.hidden || p.x < f.x || p.y < f.y || p.x >= f.x + f.width || p.y >= f.y + f.height)
                continue;
            if (!w.desktops.includes(KWin.Workspace.currentDesktop) && !w.onAllDesktops)
                continue;
            const e = angemeldet.find(e => e.win === w);
            if (e && w.normalWindow && win.normalWindow && p.y < f.y + e.deco.barHeight && p.x < f.x + e.deco.titleItem.width)
                verbinden(win, w);
            return;
        }
    }
    Connections {
        target: KWin.Workspace
        function onWindowRemoved(win) {
            const front = verbund.gruppeVon(win)?.current === win;
            const next = verbund.austragen(win);
            if (front && next)
                verbund.aktivieren(next);
        }
    }
}
