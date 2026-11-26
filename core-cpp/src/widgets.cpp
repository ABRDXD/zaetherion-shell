#include "widgets.h"

#include "log.h"
#include "pystr.h"
#include "store.h"

#include <stdexcept>

namespace fart {

namespace {

constexpr int COLUMNS = 12;
constexpr int MIN_SPAN = 3;  // WIDGETS["clock"]["minSpan"]: the only widget
constexpr const char* WIDGET = "clock";
constexpr int VERSION = 2;
constexpr const char* DEFAULT_LAYOUT = "Default";
constexpr size_t MAX_LAYOUTS = 12;
constexpr size_t MAX_MONITORS = 16;

json::Value default_pose() { return json::Object{{"column", 2}, {"span", 8}, {"y", 0.42}, {"angle", 0}}; }

// The ink is "auto" (owner, 25 Nov; Z234): the palette's ink or background, whichever reads on the wallpaper.
json::Value face_defaults() { return json::Object{{"spacing", "original"}, {"date", "full"}, {"hours", 24}, {"ink", "auto"}}; }

json::Array face_choices(std::string_view key) {
    if (key == "spacing") return {"close", "original", "wide"};
    if (key == "date") return {"full", "short"};
    if (key == "hours") return {12, 24};
    return {"original", "copper", "tide", "auto"};  // ink
}

const json::Value& get(const json::Value& object, std::string_view key) {  // dict.get(key)
    static const json::Value none;
    if (!object.is_object()) return none;
    const json::Value* found = object.find(key);
    return found ? *found : none;
}

// NAME = r"[^\x00-\x1f]{1,32}", fullmatch: 1-32 code points, none of them a C0 control.
bool good_name(std::string_view s) {
    size_t i = 0, count = 0;
    while (i < s.size()) {
        if (py::next_code_point(s, i) < 0x20) return false;
        ++count;
    }
    return count >= 1 && count <= 32;
}

// MONITOR = r"[A-Za-z0-9_.:-]{1,64}", fullmatch: ASCII only, so bytes are characters.
bool good_monitor(const json::Value& v) {
    if (!v.is_string()) return false;
    const std::string& s = v.as_string();
    if (s.empty() || s.size() > 64) return false;
    for (unsigned char c : s)
        if (!((c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || (c >= '0' && c <= '9') || c == '_' || c == '.' ||
              c == ':' || c == '-'))
            return false;
    return true;
}

// isinstance(v, int), bools excluded by clean_pose itself: an Int in range for the comparisons; a BigInt is an int
// too, but never inside the grid, so it fails the range checks as it does in Python.
bool is_bool(const json::Value& v) { return v.is_bool(); }
bool python_int(const json::Value& v) { return v.is_int() || v.type() == json::Value::Type::BigInt || v.is_bool(); }

bool in_choices(const json::Value& v, const json::Array& choices) {  // `v in (a, b, …)`: membership by ==
    for (const json::Value& c : choices)
        if (v.py_equals(c)) return true;
    return false;
}

}  // namespace

std::optional<json::Value> clean_pose(const json::Value& pose) {
    if (!pose.is_object()) return std::nullopt;
    const json::Value &column = get(pose, "column"), &span = get(pose, "span"), &y = get(pose, "y"),
                      &angle = get(pose, "angle");
    if (!(python_int(column) && python_int(span) && python_int(angle))) return std::nullopt;
    if (is_bool(column) || is_bool(span) || is_bool(angle) || is_bool(y)) return std::nullopt;
    if (!(python_int(y) || y.is_float())) return std::nullopt;
    // Past here column, span and angle are Int or BigInt, y is Int, BigInt or Float. A BigInt is outside every range.
    if (!column.is_int() || !span.is_int() || !angle.is_int()) return std::nullopt;
    const int64_t c = column.as_int(), s = span.as_int(), a = angle.as_int();
    if (!(MIN_SPAN <= s && s <= COLUMNS && 0 <= c && c <= COLUMNS - s)) return std::nullopt;
    if (!(y.is_int() || y.is_float())) return std::nullopt;
    const double yy = y.is_int() ? static_cast<double>(y.as_int()) : y.as_float();
    if (!(0.0 <= yy && yy <= 1.0 && -180 <= a && a <= 180)) return std::nullopt;  // nan fails, as in Python
    return json::Value(json::Object{{"column", c}, {"span", s}, {"y", json::py_round(yy, 4)}, {"angle", a}});
}

Widgets::Widgets(const std::filesystem::path& state_dir) : path_(state_dir / "widgets.json") {
    json::Value saved = json::Object{};
    try {
        std::optional<json::Value> read = store::read_json(path_);
        if (read && py::truthy(*read) && read->is_object()) saved = *read;  // read_json(path, {}) or {}, then a dict
    } catch (const store::ValueError& error) {
        log::warning("fart.widgets", std::string(error.what()) + "; using defaults");
    }

    json::Value layouts = json::Object{};
    const json::Value& saved_layouts = get(saved, "layouts");
    if (saved_layouts.is_object()) {
        for (const json::Member& entry : saved_layouts.as_object()) {
            const json::Value& monitors = entry.value;
            if (!good_name(entry.key) || !monitors.is_object() || layouts.as_object().size() >= MAX_LAYOUTS) continue;
            json::Value kept = json::Object{};
            for (const json::Member& m : monitors.as_object()) {
                if (!good_monitor(json::Value(m.key)) || !m.value.is_object()) continue;
                json::Value good = json::Object{};
                for (const json::Member& p : m.value.as_object()) {
                    if (p.key != WIDGET) continue;
                    if (std::optional<json::Value> pose = clean_pose(p.value)) good.set(p.key, std::move(*pose));
                }
                if (!good.as_object().empty() && kept.as_object().size() < MAX_MONITORS) kept.set(m.key, std::move(good));
            }
            layouts.set(entry.key, std::move(kept));
        }
    }
    if (!layouts.find(DEFAULT_LAYOUT)) layouts.set(DEFAULT_LAYOUT, json::Object{});  // setdefault

    const json::Value& layout = get(saved, "layout");
    json::Value face = get(saved, "face").is_object() ? get(saved, "face") : json::Value(json::Object{});
    // Version 1 files hold "original" as the old default ink: no control ever offered another, so it moves to the
    // new default ("auto"). Copper and tide, set by hand, stay. `saved.get("version", 1) == 1`: 1.0 and true count.
    const json::Value* version = saved.find("version");
    const bool version_one = !version || version->py_equals(json::Value(1));
    if (version_one && get(face, "ink").py_equals(json::Value("original"))) face.set("ink", "auto");  // {**face, "ink": …}
    const json::Value& shown = get(saved, "shown");

    json::Value kept_face = json::Object{};
    const json::Value defaults = face_defaults();  // held: a range-for over a temporary's member dangles in C++20
    for (const json::Member& d : defaults.as_object()) {
        const json::Value& had = get(face, d.key);
        kept_face.set(d.key, in_choices(had, face_choices(d.key)) ? had : d.value);
    }
    const bool layout_ok = layout.is_string() && layouts.find(layout.as_string());
    state_ = json::Object{{"version", VERSION},
                          {"shown", shown.is_bool() ? shown : json::Value(true)},
                          {"layout", layout_ok ? layout : json::Value(DEFAULT_LAYOUT)},
                          {"layouts", std::move(layouts)},
                          {"face", std::move(kept_face)}};
}

json::Value& Widgets::current_layout() { return state_["layouts"][state_["layout"].as_string()]; }
const json::Value& Widgets::current_layout() const {
    return *state_.find("layouts")->find(state_.find("layout")->as_string());
}

json::Value Widgets::snapshot() const {
    json::Array names;
    for (const json::Member& l : state_.find("layouts")->as_object()) names.emplace_back(l.key);
    return json::Object{{"shown", *state_.find("shown")},
                        {"layout", *state_.find("layout")},
                        {"layouts", std::move(names)},
                        {"monitors", current_layout()},
                        {"defaults", json::Object{{WIDGET, default_pose()}}},
                        {"columns", COLUMNS},
                        {"minSpan", json::Object{{WIDGET, MIN_SPAN}}},
                        {"face", *state_.find("face")}};
}

void Widgets::commit() {
    store::write_json(path_, state_);
    on_change();
}

json::Value Widgets::place(const json::Value& monitor, const json::Value& widget, const json::Value& column,
                           const json::Value& span, const json::Value& y, const json::Value& angle) {
    // `widget not in WIDGETS`: a list or dict isn't hashable, a TypeError, which the protocol reports as internal.
    if (widget.is_array() || widget.is_object()) throw std::runtime_error("widgets.place: unhashable widget");
    if (!(widget.is_string() && widget.as_string() == WIDGET))
        throw bad_args("widget: " + py::repr_of(widget) + " is not one of " + WIDGET);
    if (!good_monitor(monitor)) throw bad_args("monitor must be a connector name");
    std::optional<json::Value> pose =
        clean_pose(json::Object{{"column", column}, {"span", span}, {"y", y}, {"angle", angle}});
    if (!pose)
        throw bad_args("a clock pose is column 0-" + std::to_string(COLUMNS - 1) + ", span " + std::to_string(MIN_SPAN) +
                       "-" + std::to_string(COLUMNS) + " within the grid, y 0-1 and angle -180 to 180");
    json::Value& layout = current_layout();
    const std::string& name = monitor.as_string();
    json::Value* poses = layout.find(name);
    if (!poses && layout.as_object().size() >= MAX_MONITORS)
        throw bad_args("at most " + std::to_string(MAX_MONITORS) + " monitors in a layout");
    const json::Value* was = poses ? poses->find(WIDGET) : nullptr;
    if (!was || !was->py_equals(*pose)) {
        if (poses)
            poses->set(WIDGET, std::move(*pose));
        else
            layout.set(name, json::Object{{WIDGET, std::move(*pose)}});
        commit();
    }
    return snapshot();
}

json::Value Widgets::show(const json::Value& on) {
    // Widgets on or off on every screen (owner, 24 Nov: from the desktop menu and the editor). Poses are kept.
    if (!on.is_bool()) throw bad_args("on must be true or false");
    if (on.as_bool() != state_.find("shown")->as_bool()) {
        state_.set("shown", on);
        commit();
    }
    return snapshot();
}

json::Value Widgets::use_layout(const json::Value& name) {
    // Switch to a layout preset; a new name starts as a copy of the current one.
    if (!name.is_string() || !good_name(py::strip(name.as_string()))) throw bad_args("a layout name is 1-32 characters");
    const std::string clean = py::strip(name.as_string());
    json::Value& layouts = state_["layouts"];
    if (!layouts.find(clean)) {
        if (layouts.as_object().size() >= MAX_LAYOUTS)
            throw bad_args("at most " + std::to_string(MAX_LAYOUTS) + " layouts");
        json::Value copy = current_layout();
        layouts.set(clean, std::move(copy));
    } else if (clean == state_.find("layout")->as_string()) {
        return snapshot();
    }
    state_.set("layout", clean);
    commit();
    return snapshot();
}

json::Value Widgets::reset_face() {
    // The face's defaults; every pose stays as it is.
    if (!state_.find("face")->py_equals(face_defaults())) {
        state_.set("face", face_defaults());
        commit();
    }
    return snapshot();
}

void Widgets::attach(Server& server) {
    server.topic("widgets", [this] { return snapshot(); });
    on_change = [&server] { server.publish("widgets"); };
    server.op("widgets.place", [this](Client&, const Args& a) {
        return place(a["monitor"], a["widget"], a["column"], a["span"], a["y"], a["angle"]);
    });
    server.op("widgets.layout", [this](Client&, const Args& a) { return use_layout(a["name"]); });
    server.op("widgets.reset", [this](Client&, const Args&) { return reset_face(); });
    server.op("widgets.show", [this](Client&, const Args& a) { return show(a["on"]); });
}

}  // namespace fart
