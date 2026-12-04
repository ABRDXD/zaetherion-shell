import QtQuick
import Quickshell.Services.UPower

// Battery and power profile from UPower. A DMS-backed PowerDomain composes it (DMS_ADAPTER.md §5).
QtObject {
    id: root
    readonly property var profileNames: ({ [PowerProfile.PowerSaver]: "power-saver", [PowerProfile.Balanced]: "balanced", [PowerProfile.Performance]: "performance" })
    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool charging: device.state === UPowerDeviceState.Charging
    readonly property var battery: ({
        available: device.ready && device.isLaptopBattery,
        level: device.percentage,
        charging: charging,
        pluggedIn: !UPower.onBattery,
        full: device.state === UPowerDeviceState.FullyCharged,
        watts: Math.abs(device.changeRate),
        energy: device.energy,
        capacity: device.energyCapacity,
        health: device.healthSupported ? device.healthPercentage : -1,
        secondsLeft: charging ? device.timeToFull : device.timeToEmpty
    })
    readonly property string profile: profileNames[PowerProfiles.profile] ?? ""
    readonly property var profiles: PowerProfiles.hasPerformanceProfile ? ["power-saver", "balanced", "performance"] : ["power-saver", "balanced"]

    function setProfile(name: string) {
        const value = Object.keys(profileNames).find(k => profileNames[k] === name);
        if (value !== undefined && profiles.includes(name)) PowerProfiles.profile = Number(value);
    }
}
