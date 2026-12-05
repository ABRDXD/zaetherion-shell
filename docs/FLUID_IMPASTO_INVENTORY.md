# Fluid surface map · 311b808

Paths below start at `home/.config/quickshell` in [the pinned shell](https://github.com/andreumassanet/impasto/tree/311b808afaef4f5eb729fbbd4df8ed7e1db77bdb/home/.config/quickshell). The October 26 desktop is an owner configuration. Upstream defaults alone do not reproduce its bar modules, wallpaper, widget family selection or positions.

| Surface and source | States and interaction to carry | Data and receiving ZÆTHERION surface |
|---|---|---|
| Session, `shell.qml`, `Commands.qml`, `ScreenCorners.qml` | Per-output windows, active-output transfer, IPC toggles, empty workspace, fullscreen and lock suppression | ShellContext, PresentationHost, IslandWindow, DesktopWidgets, keybinds and workspaces domains |
| Bar, `bar/Bar{,Reserve}.qml`, `bar/widgets/{BarChip,BarZone,WorkspacesWidget,TrayWidget,BatteryWidget,TimerWidget}.qml` | Spread, unified, bezel, zen, notched or floating, crowded sides retract. Workspace step, tray hover/menu, reserved edge and input mask follow visible geometry | IslandWindow and IslandSurface, WorkspacesDomain, TrayDomain, PowerDomain |
| Morph, `bar/widgets/DynamicIsland.qml`, `bar/island/Island{State,Rest,Summary}.qml` | Rest, active activity, hover glance, OSD, notice and held panel. 80 ms dwell, 260 ms leave grace, return suppresses a glance during landing. 110 ms rest fade, independent axis retarget, field takes focus on mount | IslandQueue, IslandEvents, IslandTiming, LauncherRoutes |
| Launcher, `bar/island/LauncherPanel.qml` | Empty query, matches, empty result, list wrap, pointer selects the same row as keyboard, Enter, Escape; sigils, emoji grid, clipboard and window results. Fixed 560 × 520 or fit to count | LauncherFace query/merge, CoreClient, AppsDomain, ClipboardDomain, DMS LauncherDomain. Additional Impasto modes need capability mapping |
| Controls, `bar/island/ControlsPanel.qml`, `controls/*`, `bar/modules/*` | Clock, calendar, media, weather, toggles, top row, dashboard. Open detail, rearrange and inspect blocks, resize and pick modules | IslandExpansion, PreferencesPane, rooms, Design and control domains |
| Notifications and levels, `NotificationLayer.qml`, `OsdLayer.qml` under `bar/island` | New, grouped, expanded/actions, hover hold, timeout, critical, dismiss; level icon and changing fill | IslandEvents, IslandQueue, Inbox, NotificationsDomain, OsdDomain |
| Overview, `bar/island/OverviewPanel.qml` | Workspace rows, client selection, empty workspace, drag clients, scratchpads | WorkspacesDomain, OrbitSystem, WorkspaceTransit, existing compositor adapter |
| Desktop, `desktop/{Desktop,Widget,Face}.qml`, `faces/{WidgetFace,Squares,Wides,Larges,Bands}.qml`, `faces/{analogue,sticker}/*` | Modern, analogue and sticker in 2×2, 4×2, 4×4 and 8×2 families. Idle/unavailable, progress, playback, transport and art fallback | DesktopWidgets, DesktopStage, media, lyrics, power, system and network domains. Usage history and Codex quota have no equivalent contract |
| Spectrum and editor, `desktop/{EdgeSpectrum,SpectrumBars,Picker,Inspector,ThemeSwatch,Tray}.qml`, `desktop/spectrum.frag`, `deck/Deck.qml` | Live/quiet bands, edge anchoring, show/hide, pick, drag, snap, occupied-cell fallback, resize, tint and ink; edge note stack | MediaDomain.spectrum, DesktopEditor, DesktopGrid, notes/vault and widgets snapshot. Edge notes and skins pending |
| Dock, `dock/{Dock,DockItem,DockMenu}.qml` | Hidden/revealed, pinned, running/focused group, menu, reorder or launch | AppsDomain and WorkspacesDomain; new Fluid dock surface needed |
| Capture, `capture/{CaptureBar,CaptureOverlay}.qml` | Select screen/window/region, drag, cancel, countdown, recording | CaptureDomain and capture picker; fixture actions only for visual review |
| Lock, `lock/{LockScreen,LockSurface,LockIsland,LockAccount,LockClock,LockMedia,LockPower,FaceRing,Padlock,FlipCard}.qml` | Per-screen locked, authenticate, reject/retry, account, media, power confirmation | Existing lock view and authentication adapter; later real verification with owner |
| Keyboard, `osk/{Osk,OskKey}.qml` | Hidden/raised, language/layout, modifiers, press and release | OskService and KeyboardService upstream. A virtual keyboard domain is still needed here |
| Settings, `settings/{SettingsWindow,SettingsPanel,*Section}.qml`, `LayoutEditor,LayoutPicker,MonitorCanvas,ProfilesPart,ModulesPart,FontPicker,WorkspaceStyles` | Sections for appearance, modules, controls, island/bar, launcher, dock, keys/input, widgets, session, monitors, windows, scratchpads and system. Pick, edit, preview, apply | PreferencesPane and existing settings domains. Map each write before porting display or session configuration |
| Theme/materials, `theme/{Theme,Motion,Palettes,Board,Tr}.qml`, `components/{GlassSheen,LitEdge,NotchFillet,NotchOutline,BezelShape,BezelOutline,ScreenCorner,Card}.qml` | Solid, translucent, glass, ink contrast, shadow caster, notch fillets, wallpaper/palette transitions; scale, reduced motion and easing | Design, FluidTokens, Motion, palette and wallpaper domains. Theme.Motion describes compositor presets; Theme.qml owns shell timing |

## Island detail routes

Every route enters the same held-panel layer. Dependencies below are service reads or actions in the named file. Nested control delegates may add dependencies.

| Files under `bar/island` | Interaction and states | Direct upstream dependency | Destination |
|---|---|---|---|
| `AppearancePanel.qml` | Wallpaper and palette strips, browse and apply | ThemeService, WallpaperService | PalettePicker, WallpaperPicker |
| `AuthPanel.qml` | Challenge, masked entry, reject/retry, dismiss | AccountService, PolkitService | Polkit adapter |
| `BluetoothDetail.qml`, `NetworkDetail.qml`, `SoundDetail.qml`, `ConnectivityTabs.qml` | Select tab, scan/connect, select route, volume/mute | AudioService, BluetoothService, NetworkService | BluetoothDomain, NetworkDomain, AudioDomain |
| `BrightnessDetail.qml`, `MicrophoneDetail.qml`, `NightLightDetail.qml`, `PowerDetail.qml`, `RecordDetail.qml` | Slider or toggle, device/profile choice and availability | AudioService, BrightnessService, RecorderService, StatsService, SunsetService, SystemService | PowerDomain, AudioDomain, CaptureDomain |
| `MediaPanel.qml`, `LyricsDetail.qml` | Player selection, playing/paused, scrub, synced and missing lyrics | LyricsService, MediaService | MediaDomain, LyricsDomain |
| `BoardPanel.qml`, `NotesPanel.qml` | List, open/edit/check tasks or note, return | DesktopService, NotesService, TasksService | Tasks and vault |
| `CameraPanel.qml`, `MachinesPanel.qml`, `ServersPanel.qml` | Camera preview or unavailable, VM/server list and detail | CameraService, OsdService, ServersService, SettingsService, VmService | No matching management domain; camera privacy indication is separate |
| `GamesPanel.qml`, `PetPanel.qml` | Shelf, playing/paused, game-specific input; pet family, egg and active pet | GamesService, PetService | No matching game or pet domain |
| `KeysPanel.qml`, `KeysWindow.qml` | Shortcut search and per-group key sheet | HyprlandService, ShortcutService | KeybindsDomain, discovery |
| `PackagesPanel.qml` | Package list, updates and details | PackagesService, UpdatesService | No package management domain |
| `ScreenTimePanel.qml`, `StatsPanel.qml` | History ranges, tabs, empty history and current samples | ScreenTimeService, StatsService | PerformanceSession, SystemDomain; usage history pending |
| `SessionPanel.qml`, `TrayMenuPanel.qml` | Session actions, confirm, cancel; tray menu row activation | SessionService, TrayService | PowerDomain and TrayDomain |
| `DetailFace.qml`, `DetailChoice.qml`, `DetailHeading.qml`, `DetailSection.qml`, `LevelRow.qml` | Module detail, choose option or change level | LyricsService, ModuleService | Per-module domains and shared controls |

## Helpers and redistribution

`services/*Service.qml` scopes the state feeding these surfaces. `scripts/` contains the applications index, agenda, stats, usage, lyrics, capture/recording, camera, network, compositor, monitor, package, theme and wallpaper helpers. IPC, shortcuts, session launch, PAM, polkit and login configuration sit outside the presentation. Reuse the existing ZÆTHERION adapters for those capabilities.

The code is GPL-3.0. Check the OFL notices before bundling Inter or JetBrains Mono, the individual Bibata/Papirus distributions and each palette before importing them. The paintings, video wallpapers, cover art and October wallpaper need individual redistribution terms. Fixture comparison captures stay local when they contain the owner’s picture.
