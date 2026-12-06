.pragma library

// Home's lead story (Z256, the spread's left page): the one thing set huge, chosen by what needs the owner now.
// `facts`: { timer: {state: "done"|"running"|"held"|"idle"|"", figure, note},
//            tasks: {open, late, firstLate, next}, inbox: {unread, summary, app}, clock: {hour, minute, day} }.
// Returns { room, figure, kicker, headline, alarm }; room "" means the clock leads (a tap goes nowhere).

const WORDS = ["No", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve"];

function words(n) { return n >= 0 && n < WORDS.length ? WORDS[n] : String(n); }
function two(n) { return String(n).padStart(2, "0"); }
// One full stop at the end, whatever the text brought.
function end(s) { return String(s).replace(/[.!?…]*$/, "."); }

function pick(facts) {
    const timer = facts.timer ?? {}, tasks = facts.tasks ?? {}, inbox = facts.inbox ?? {}, clock = facts.clock ?? {};
    if (timer.state === "done")
        return { room: "timers", figure: "00:00", kicker: "Timers", headline: end((timer.note || "Timer") + " done"), alarm: true };
    if (timer.state === "running")
        return { room: "timers", figure: timer.figure, kicker: "Timers", headline: (timer.note || "Timer") + ", running.", alarm: false };
    if (tasks.late > 0)
        return { room: "tasks", figure: two(tasks.open), kicker: "Tasks",
                 headline: words(tasks.open) + " open, " + words(tasks.late).toLowerCase() + " late" + (tasks.firstLate ? ": " + end(tasks.firstLate) : "."),
                 alarm: true };
    if (inbox.unread > 0)
        return { room: "notifications", figure: two(inbox.unread), kicker: "Inbox" + (inbox.app ? " · " + inbox.app : ""),
                 headline: inbox.summary ? end(inbox.summary) : words(inbox.unread) + " unread.", alarm: false };
    if (tasks.open > 0)
        return { room: "tasks", figure: two(tasks.open), kicker: "Tasks",
                 headline: words(tasks.open) + " open" + (tasks.next ? ". Next: " + end(tasks.next) : "."), alarm: false };
    return { room: "", figure: clock.hour ?? "", kicker: "Today", headline: (clock.day ? clock.day + ". " : "") + "Nothing waiting.", alarm: false };
}
