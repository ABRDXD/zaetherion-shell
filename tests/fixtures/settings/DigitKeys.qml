import QtQuick
import Quickshell
import qs.adapters.fixture
import qs.core.client
import qs.view.shell
import qs.view.ui
// The Settings index's numbers are its keys (owner, 25 Nov): 1–8 open that section while Settings is open, and do
// nothing to Settings while it is closed. tests/test_settings_keys.py.
Scope {
    id: root
    CoreClient { id: core }
    FixtureAdapter { id: fixture }
    ShellContext { id: context; panelOpen: true; core: core }
    Component.onCompleted: { Host.adapter = fixture; Design.source = fixture.palette; }
    FloatingWindow {
        implicitWidth: 1360; implicitHeight: 860; visible: true
        Shell { id: dashboard; anchors.fill: parent; host: fixture; shell: context; core: core }
    }
    function key(text) { return dashboard.navigationKey({ key: 0, text: text }); }
    function check(name, ok) { console.log((ok ? "KEYS_PASS " : "KEYS_FAIL ") + name); }
    Timer {
        interval: 800; running: true
        onTriggered: {
            root.check("a digit does nothing to closed settings", !root.key("3") && dashboard.preferencesSection === "palette");
            dashboard.openSettings("palette");
            root.check("3 opens the third section", root.key("3") && dashboard.preferencesSection === "presets");
            root.check("8 opens the eighth section", root.key("8") && dashboard.preferencesSection === "bluetooth");
            root.check("9 is past the index", !root.key("9") && dashboard.preferencesSection === "bluetooth");
            root.check("0 is not a section", !root.key("0") && dashboard.preferencesSection === "bluetooth");
            Qt.quit();
        }
    }
}
