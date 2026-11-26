pragma Singleton
import QtQuick
import Quickshell

// FART's own commands. M2 moves these behind the core socket.
Singleton {
    // The FART-native repository has no upstream to merge; this reports its Git state.
    function updateReport() {
        Quickshell.execDetached(["kitty", "--hold", Quickshell.shellPath("tools/fart_next.py"), "update"]);
        Host.close();
    }
    // Hand the desktop to DMS's own frontend (Z240). Detached: the restart it makes stops this view.
    function switchFrontend(target) {
        Quickshell.execDetached([Quickshell.shellPath("tools/frontend"), target]);
    }
}
