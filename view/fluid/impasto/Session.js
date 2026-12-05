// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   S E S S I O N
// │   session actions as data · the controls' top row and the log-out card
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯
// Adapted for ZÆTHERION, 2026-12-02: SessionService.actions; each id is the PowerDomain method that runs it (and the
// old island's runSession action), so "shutdown" is "powerOff".

.pragma library

// `destructive` ones arm on the first press and run on the second.
var ACTIONS = [
    { id: "lock",     icon: "󰌾", label: "Lock",      destructive: false },
    { id: "suspend",  icon: "󰤄", label: "Suspend",   destructive: false },
    { id: "logout",   icon: "󰗽", label: "Log out",   destructive: true },
    { id: "reboot",   icon: "󰜉", label: "Restart",   destructive: true },
    { id: "powerOff", icon: "󰐥", label: "Shut down", destructive: true }
];
// How long an armed action waits for its second press, ms.
var ARM_MS = 3000;
