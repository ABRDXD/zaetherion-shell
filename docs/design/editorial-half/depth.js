// Tilt (depth.html, C): wraps the room's parts in a 3D stage and turns it toward the pointer.
addEventListener("DOMContentLoaded", () => {
  for (const room of document.querySelectorAll(".d-tilt")) {
    const stage = document.createElement("div");
    stage.className = "room3d";
    for (const part of [...room.querySelectorAll(":scope > .d-obj")]) stage.appendChild(part);
    room.insertBefore(stage, room.querySelector(".grain"));
    const frame = room.closest(".frame");
    frame.addEventListener("mousemove", e => {
      const r = frame.getBoundingClientRect();
      stage.style.setProperty("--ry", `${((e.clientX - r.left) / r.width - 0.5) * 16}deg`);
      stage.style.setProperty("--rx", `${14 - ((e.clientY - r.top) / r.height - 0.5) * 10}deg`);
    });
    frame.addEventListener("mouseleave", () => { stage.style.removeProperty("--ry"); stage.style.removeProperty("--rx"); });
  }
});
