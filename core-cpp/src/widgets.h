// Desktop widgets' layout (core/widgets.py; Z46, Z85, Z86, Z228, Z229, Z234): where each widget sits on each monitor,
// per layout preset, whether they show, and the face's settings. Stored as widgets.json in the state directory.
//
// A pose is on the display's 12-column grid: the first column, the span in columns, the centre's height as a share
// of the screen's height (rounded to 4 places), and the angle in degrees. Values are compared and kept with Python's
// semantics (1 == 1.0 == True where the Python core uses ==), so a file round-trips byte for byte.
#pragma once

#include "json.h"
#include "protocol.h"

#include <filesystem>
#include <functional>
#include <optional>
#include <string>

namespace fart {

class Widgets {
public:
    explicit Widgets(const std::filesystem::path& state_dir);

    std::function<void()> on_change = [] {};

    json::Value snapshot() const;
    json::Value place(const json::Value& monitor, const json::Value& widget, const json::Value& column,
                      const json::Value& span, const json::Value& y, const json::Value& angle);
    json::Value show(const json::Value& on);
    json::Value use_layout(const json::Value& name);
    json::Value reset_face();

    void attach(Server& server);  // the widgets.* ops and the widgets topic

private:
    std::filesystem::path path_;
    json::Value state_;  // {version, shown, layout, layouts, face}, in that order, as the Python core writes it

    void commit();
    json::Value& current_layout();
    const json::Value& current_layout() const;
};

// core/widgets.py clean_pose: the pose, checked; nullopt when it isn't one.
std::optional<json::Value> clean_pose(const json::Value& pose);

}  // namespace fart
