#!/usr/bin/env python3
"""Screenshot the island in its states against the fixture adapter, offscreen, in a Serpantinum preset's palette.

    python3 tools/island_shots.py OUT_DIR [--preset Mocha] [--steps rest,hover,launcher,session,clips,notice]

Writes OUT_DIR/island-<step>.png at 1920 x 1080, the island at the top centre, motion off. Nothing is actuated; the
fixture has sample data only. For visual review (the editorial audit, Z256), never for measurement.
"""
import argparse
import json
from pathlib import Path
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
from smoke import ROOT, prepare, run_view  # noqa: E402
from shots import preset_colors  # noqa: E402

STEPS = ['rest', 'hover', 'launcher', 'session', 'clips', 'notice']
HARNESS = '''import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.shell
import qs.view.ui as Fart
Scope {
    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    property var steps: %(steps)s
    property int cursor: -1
    Component.onCompleted: { fixture.palette.colors = %(colors)s; Host.adapter = fixture; Fart.Design.source = fixture.palette; }
    FloatingWindow {
        implicitWidth: 1920; implicitHeight: 1080; visible: true
        Item { id: frame; anchors.fill: parent
            Rectangle { anchors.fill: parent; color: "#40464d" } // a neutral stand-in for the wallpaper
            IslandSurface { id: island; host: fixture; core: core; motionLevel: "off"; workspaceIds: ["1", "2", "3", "4"]
                pointerInside: false; anchors.horizontalCenter: parent.horizontalCenter }
        }
    }
    Timer { id: tick; interval: 900; running: true
        onTriggered: {
            if (cursor >= 0) {
                const n = steps[cursor];
                frame.grabToImage(r => { console.log("FART_SHOT", n, r.saveToFile(%(out)s + "/island-" + n + ".png")); next(); });
                return;
            }
            next();
        }
    }
    function next() {
        island.closeLauncher(); island.closeSession(); island.closeClips(); island.pointerInside = false; island.hoverOpen = false;
        cursor++;
        if (cursor >= steps.length) { Qt.quit(); return; }
        const s = steps[cursor];
        if (s === "hover") { island.pointerInside = true; island.hoverOpen = true; }
        else if (s === "launcher") island.openLauncher();
        else if (s === "session") island.openSession();
        else if (s === "clips") island.openClips();
        else if (s === "notice") {
            fixture.notifications.items = [{id: "a1", appName: "Mail", summary: "A message from Guest",
                body: "The draft is ready to read.", urgency: "normal", actions: []}];
            fixture.notifications.unread = 1;
        }
        tick.restart();
    }
}
'''


def main():
    parser = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    parser.add_argument('out', type=Path)
    parser.add_argument('--preset', default='Mocha')
    parser.add_argument('--steps', default=','.join(STEPS))
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    steps = [s for s in args.steps.split(',') if s]
    with tempfile.TemporaryDirectory(prefix='fart-island-shots-') as tmp:
        text = HARNESS % {'steps': json.dumps(steps), 'out': json.dumps(str(out)), 'colors': json.dumps(preset_colors(args.preset))}
        env, state, log = prepare(Path(tmp), text)
        core = subprocess.Popen([sys.executable, '-I', str(ROOT / 'core/fartd.py')], env=env, stdin=subprocess.DEVNULL,
                                stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        try:
            exited = run_view(Path(env['FART_RUNTIME_DIR']) / 'core.sock', timeout=60)
        finally:
            core.terminate()
            core.wait(5)
        output = log.read_text() if log.exists() else ''
    saved = [line for line in output.splitlines() if 'FART_SHOT' in line and line.endswith('true')]
    for line in output.splitlines():
        if any(s in line for s in ('ReferenceError', 'TypeError', 'Binding loop', 'Unable to assign')):
            print(line)
    print(f'{len(saved)}/{len(steps)} island states saved to {out}')
    return 0 if exited and len(saved) == len(steps) else 1


if __name__ == '__main__':
    raise SystemExit(main())
