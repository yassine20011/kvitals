import QtQuick
import "../sensors"
import "./MetricDefinitions.js" as Defs

Item {
    id: root

    required property var config
    required property var sensors
    required property bool sensorsReady
    required property color baseTextColor
    property bool popupExpanded: false

    // Debounced metrics array: rebuilt once per flushTimer tick, not per sensor change.
    // Consumers should bind to this property, not to individual sensor values.
    property var metrics: []

    function _normalizeValue(val) {
        if (typeof val === "number" && isFinite(val) && !isNaN(val))
            return val;
        return NaN;
    }

    function _normalizeString(val, fallback) {
        if (typeof val === "string")
            return val;
        if (val !== undefined && val !== null)
            return String(val);
        return fallback !== undefined ? fallback : "";
    }

    function _rebuildMetrics() {
        if (!sensorsReady || !sensors || !config) {
            metrics = [];
            return;
        }
        metrics = _computeMetrics();
    }

    // Startup fast refresh: sensor values arrive asynchronously from
    // ksystemstats some time after the sensors are created. Rather than
    // waiting a full update interval to show them, rebuild at a short
    // interval until every pinned metric has a value, or until the
    // deadline passes (pinned hardware may not exist, e.g. a battery
    // metric on a desktop, so this must not wait forever).
    readonly property int _startupInterval: 250
    readonly property int _startupMaxMs: 5000
    property bool _startupDone: false
    property double _startupBegin: 0

    function _pinnedAllReady() {
        var pl = config ? config.pinnedList : [];
        if (!pl || pl.length === 0) return true;
        var ready = {};
        for (var i = 0; i < metrics.length; i++) {
            if (metrics[i].status === "ready") ready[metrics[i].id] = true;
        }
        for (var j = 0; j < pl.length; j++) {
            if (!ready[pl[j]]) return false;
        }
        return true;
    }

    // Single flush timer: fires once per update interval and rebuilds metrics.
    // This prevents N partial rebuilds when N sensors update in quick succession.
    Timer {
        id: flushTimer
        readonly property int _normalInterval: root.config ? root.config.updateInterval : 2000
        interval: root._startupDone ? _normalInterval : Math.min(root._startupInterval, _normalInterval)
        repeat: true
        running: root.sensorsReady
        triggeredOnStart: true
        onTriggered: {
            if (root._startupBegin === 0) root._startupBegin = Date.now();
            root._rebuildMetrics();
            if (!root._startupDone &&
                    (root._pinnedAllReady() || Date.now() - root._startupBegin >= root._startupMaxMs)) {
                root._startupDone = true;
            }
        }
    }

    onSensorsReadyChanged: {
        if (sensorsReady) root._rebuildMetrics();
    }

    onPopupExpandedChanged: {
        root._rebuildMetrics();
    }

    Connections {
        target: root.config
        function onPinnedListChanged() { root._rebuildMetrics(); }
        function onCpuLabelChanged() { root._rebuildMetrics(); }
        function onRamLabelChanged() { root._rebuildMetrics(); }
        function onSwapLabelChanged() { root._rebuildMetrics(); }
        function onTempLabelChanged() { root._rebuildMetrics(); }
        function onNetLabelChanged() { root._rebuildMetrics(); }
        function onDiskLabelChanged() { root._rebuildMetrics(); }
        function onFanLabelChanged() { root._rebuildMetrics(); }
        function onBatLabelChanged() { root._rebuildMetrics(); }
        function onGpuLabelsChanged() { root._rebuildMetrics(); }
        function onDiskLabelsChanged() { root._rebuildMetrics(); }
        function onFanLabelsChanged() { root._rebuildMetrics(); }
        function onCoolantLabelsChanged() { root._rebuildMetrics(); }
        function onTempLabelsChanged() { root._rebuildMetrics(); }
        function onTempSelectionChanged() { root._rebuildMetrics(); }
        function onGpuSelectionChanged() { root._rebuildMetrics(); }
        function onNetworkInterfaceChanged() { root._rebuildMetrics(); }
        function onBatteryDeviceChanged() { root._rebuildMetrics(); }
        function onEnableThresholdColorsChanged() { root._rebuildMetrics(); }
        function onWarningColorChanged() { root._rebuildMetrics(); }
        function onCriticalColorChanged() { root._rebuildMetrics(); }
    }

    function _resolveMetricColor(numVal, thresholdType, thresholdKey) {
        if (!root.config || !root.config.enableThresholdColors || thresholdType === "none" || typeof numVal !== "number" || isNaN(numVal) || !isFinite(numVal))
            return root.baseTextColor;

        var warn = root.config.getWarningThreshold(thresholdKey);
        var crit = root.config.getCriticalThreshold(thresholdKey);
        var inverted = (thresholdType === "inverted");

        return Utils.resolveColor(numVal, warn, crit, root.config.warningColor, root.config.criticalColor, root.baseTextColor, inverted);
    }

    function _createMetric(defId, overrides) {
        overrides = overrides || {};
        var def = Defs.DEFINITIONS[defId] || {};
        var cfg = root.config;
        var group = _normalizeString(overrides.group || def.group, "");
        var subKey = _normalizeString(overrides.subKey || def.subKey, "");
        var devId = _normalizeString(overrides.deviceId, "");
        var devName = _normalizeString(overrides.deviceName, "");
        var instanceId = _normalizeString(overrides.id, Defs.buildInstanceId(group, devId, subKey));

        var rawVal = _normalizeValue(overrides.value);
        var threshType = def.thresholdType || "none";
        var threshKey = def.thresholdKey || group;
        var clr = overrides.color !== undefined ? overrides.color : _resolveMetricColor(rawVal, threshType, threshKey);
        var defIcon = def.icon ? cfg.resolveIcon(def.icon) : (def.iconOverrideKey ? cfg[def.iconOverrideKey] : cfg.getGroupIcon(group));

        var displayVal = _normalizeString(overrides.displayValue, "");
        var popupDisplay = _normalizeString(overrides.popupDisplay, displayVal);
        var rawStr = _normalizeString(overrides.rawString, displayVal);
        var isPinned = cfg ? cfg.isPinned(instanceId) : false;

        return {
            id: instanceId,
            defId: defId,
            group: group,
            subKey: subKey,
            deviceId: devId,
            deviceName: devName,
            label: _normalizeString(overrides.label, (cfg ? cfg.getGroupLabel(group) : (def.label ? i18n(def.label) : group.toUpperCase()))),
            groupLabel: _normalizeString(overrides.groupLabel, cfg ? cfg.getGroupLabel(group) : (def.label ? i18n(def.label) : group.toUpperCase())),
            subLabel: _normalizeString(overrides.subLabel !== undefined ? overrides.subLabel : (def.label ? i18n(def.label) : ""), ""),
            prefix: _normalizeString(overrides.prefix !== undefined ? overrides.prefix : (def.prefix || ""), ""),
            groupIcon: overrides.groupIcon || (cfg ? cfg.getGroupIcon(group) : ""),
            icon: overrides.icon || defIcon,
            secondaryIcon: overrides.secondaryIcon !== undefined ? overrides.secondaryIcon : (def.secondaryIcon ? cfg.tempIcon : ""),
            value: rawVal,
            displayValue: displayVal,
            popupDisplay: popupDisplay,
            rawString: rawStr,
            color: clr,
            status: _normalizeString(overrides.status, "ready"),
            isPinned: isPinned
        };
    }

    function _computeMetrics() {
        if (!sensorsReady || !sensors || !config) return [];

        var list = [];
        var s = sensors;
        var cfg = config;

        var neededGroups = null;
        var hasPinnedCores = false;
        if (!root.popupExpanded && cfg && cfg.pinnedList) {
            neededGroups = {};
            var pl = cfg.pinnedList;
            for (var pi = 0; pi < pl.length; pi++) {
                var pId = pl[pi];
                if (!pId) continue;
                var colonIdx = pId.indexOf(":");
                var slashIdx = pId.indexOf("/");
                var sepIdx = colonIdx !== -1 ? colonIdx : slashIdx;
                var grp = sepIdx !== -1 ? pId.substring(0, sepIdx) : pId;
                neededGroups[grp] = true;
                if (pId.indexOf("/core") !== -1) {
                    hasPinnedCores = true;
                }
            }
        }

        // CPU
        if (s.cpu && (neededGroups === null || neededGroups["cpu"])) {
            list.push(_createMetric("cpu.usage", {
                value: s.cpu.cpuNumericValue,
                displayValue: s.cpu.cpuValue,
                label: cfg.cpuLabel,
                subLabel: i18n("Usage"),
                status: !isNaN(s.cpu.cpuNumericValue) ? "ready" : "loading"
            }));

            if (s.cpu.cpuFreqValue) {
                list.push(_createMetric("cpu.freq", {
                    displayValue: s.cpu.cpuFreqValue,
                    label: cfg.cpuLabel,
                    subLabel: i18n("Frequency"),
                    status: s.cpu.cpuFreqValue !== "..." ? "ready" : "loading"
                }));
            }

            if (s.cpu.cpuLoad1Value && s.cpu.cpuLoad1Value !== "...") {
                list.push(_createMetric("cpu.load1", {
                    value: s.cpu.cpuLoad1Raw,
                    displayValue: s.cpu.cpuLoad1Value,
                    status: !isNaN(s.cpu.cpuLoad1Raw) ? "ready" : "loading"
                }));
            }

            if (s.cpu.cpuLoad5Value && s.cpu.cpuLoad5Value !== "...") {
                list.push(_createMetric("cpu.load5", {
                    value: s.cpu.cpuLoad5Raw,
                    displayValue: s.cpu.cpuLoad5Value,
                    status: !isNaN(s.cpu.cpuLoad5Raw) ? "ready" : "loading"
                }));
            }

            if (s.cpu.cpuLoad15Value && s.cpu.cpuLoad15Value !== "...") {
                list.push(_createMetric("cpu.load15", {
                    value: s.cpu.cpuLoad15Raw,
                    displayValue: s.cpu.cpuLoad15Value,
                    status: !isNaN(s.cpu.cpuLoad15Raw) ? "ready" : "loading"
                }));
            }

            if (s.temp && s.temp.cpuTempValue && s.temp.cpuTempValue !== "--") {
                list.push(_createMetric("cpu.temp", {
                    value: s.temp.cpuTempNumericValue,
                    displayValue: s.temp.cpuTempValue,
                    label: i18n("CPU"),
                    subLabel: i18n("CPU"),
                    status: !isNaN(s.temp.cpuTempNumericValue) ? "ready" : "unavailable"
                }));
            }

            if (s.cpu.coreDataList && s.cpu.coreDataList.length > 0 && (neededGroups === null || hasPinnedCores)) {
                var cList = s.cpu.coreDataList;
                for (var ci = 0; ci < cList.length; ci++) {
                    var cd = cList[ci];
                    list.push(_createMetric("cpu.core", {
                        deviceId: cd.id,
                        deviceName: cd.name,
                        label: cd.name,
                        groupLabel: cfg.cpuLabel,
                        subLabel: cd.name,
                        value: cd.usageNumber,
                        displayValue: cd.usage,
                        status: !isNaN(cd.usageNumber) ? "ready" : "loading"
                    }));
                }
            }
        }

        // RAM
        if (s.memory && (neededGroups === null || neededGroups["ram"])) {
            list.push(_createMetric("ram.percentage", {
                value: s.memory.ramPercentage,
                displayValue: s.memory.ramPercentValue,
                label: cfg.ramLabel,
                subLabel: i18n("Percentage"),
                status: !isNaN(s.memory.ramPercentage) ? "ready" : "loading"
            }));

            list.push(_createMetric("ram.used", {
                displayValue: s.memory.ramValue,
                label: cfg.ramLabel,
                subLabel: i18n("Used / Total"),
                status: s.memory.ramValue !== "..." ? "ready" : "loading"
            }));

            if (s.temp && s.temp.ramTempExists) {
                var rNum = s.temp.ramTempNumericValue;
                var rDisp = s.temp.ramTempValue;
                list.push(_createMetric("ram.temp", {
                    value: rNum,
                    displayValue: (rDisp && rDisp !== "--") ? rDisp : "...",
                    label: i18n("RAM"),
                    subLabel: i18n("RAM"),
                    status: !isNaN(rNum) ? "ready" : "loading"
                }));
            }
        }

        // Swap
        if (s.swap && s.swap.swapAvailable && (neededGroups === null || neededGroups["swap"])) {
            list.push(_createMetric("swap.percent", {
                value: s.swap.swapPercentage,
                displayValue: s.swap.swapPercentValue,
                label: cfg.swapLabel,
                subLabel: i18n("Usage (%)"),
                status: !isNaN(s.swap.swapPercentage) ? "ready" : "loading"
            }));

            list.push(_createMetric("swap.used", {
                value: s.swap.swapUsedRaw,
                displayValue: s.swap.swapUsedValue,
                label: cfg.swapLabel,
                subLabel: i18n("Used"),
                status: !isNaN(s.swap.swapUsedRaw) ? "ready" : "loading"
            }));

            list.push(_createMetric("swap.free", {
                value: s.swap.swapFreeRaw,
                displayValue: s.swap.swapFreeValue,
                label: cfg.swapLabel,
                subLabel: i18n("Free"),
                status: !isNaN(s.swap.swapFreeRaw) ? "ready" : "loading"
            }));

            list.push(_createMetric("swap.total", {
                value: s.swap.swapTotalRaw,
                displayValue: s.swap.swapTotalValue,
                label: cfg.swapLabel,
                subLabel: i18n("Total"),
                status: !isNaN(s.swap.swapTotalRaw) ? "ready" : "loading"
            }));
        }

        // System Temperature
        if (s.temp && s.temp.tempValue && s.temp.tempValue !== "--" && (neededGroups === null || neededGroups["temp"])) {
            list.push(_createMetric("temp.system", {
                value: s.temp.tempNumericValue,
                displayValue: s.temp.tempValue,
                label: cfg.tempLabel,
                subLabel: i18n("System"),
                status: !isNaN(s.temp.tempNumericValue) ? "ready" : "unavailable"
            }));
        }

        // Additional temperature sensors
        if (s.temp && s.temp.tempDataList && s.temp.tempDataList.length > 0 && (neededGroups === null || neededGroups["temp"])) {
            var tList = s.temp.tempDataList;
            for (var ti = 0; ti < tList.length; ti++) {
                var td = tList[ti];
                list.push(_createMetric("temp.temp", {
                    deviceId: td.id,
                    deviceName: td.name,
                    label: td.name,
                    groupLabel: td.name,
                    subLabel: td.name,
                    value: td.valueNumber,
                    displayValue: td.displayValue,
                    status: !isNaN(td.valueNumber) ? "ready" : "unavailable"
                }));
            }
        }

        // Coolant instances (AIO / pump liquid temperature)
        if (s.coolant && s.coolant.hasCoolantData && (neededGroups === null || neededGroups["temp"])) {
            var clList = s.coolant.coolantDataList;
            for (var cli = 0; cli < clList.length; cli++) {
                var cl = clList[cli];
                list.push(_createMetric("temp.coolant", {
                    deviceId: cl.id, deviceName: cl.name,
                    label: cl.name, groupLabel: cl.name,
                    subLabel: cl.name,
                    value: cl.valueNumber,
                    displayValue: cl.value,
                    status: !isNaN(cl.valueNumber) ? "ready" : "loading"
                }));
            }
        }

        // GPU instances
        if (s.gpu && (neededGroups === null || neededGroups["gpu"])) {
            var gList = s.gpu.gpuDataList;
            if (gList && gList.length > 0) {
                for (var gi = 0; gi < gList.length; gi++) {
                    var gd = gList[gi];
                    var gpuName = gd.name || i18n("GPU %1", gi + 1);

                    if (gd.usage) {
                        list.push(_createMetric("gpu.usage", {
                            deviceId: gd.id, deviceName: gpuName,
                            label: gpuName, groupLabel: gpuName,
                            subLabel: i18n("Usage"),
                            value: gd.usageNumber, displayValue: gd.usage,
                            status: !isNaN(gd.usageNumber) ? "ready" : "loading"
                        }));
                    }
                    if (gd.vram) {
                        list.push(_createMetric("gpu.vram", {
                            deviceId: gd.id, deviceName: gpuName,
                            label: gpuName, groupLabel: gpuName,
                            subLabel: i18n("VRAM"),
                            value: gd.vramNumber,
                            displayValue: gd.vram,
                            status: "ready"
                        }));
                    }
                    if (gd.temp) {
                        list.push(_createMetric("gpu.temp", {
                            deviceId: gd.id, deviceName: gpuName,
                            label: gpuName, groupLabel: gpuName,
                            subLabel: gpuName,
                            value: gd.tempNumber, displayValue: gd.temp,
                            status: !isNaN(gd.tempNumber) ? "ready" : "unavailable"
                        }));
                    }
                    if (gd.freq) {
                        list.push(_createMetric("gpu.freq", {
                            deviceId: gd.id, deviceName: gpuName,
                            label: i18n("%1 Frequency", gpuName), groupLabel: gpuName,
                            subLabel: i18n("Frequency"),
                            value: gd.freqNumber, displayValue: gd.freq,
                            status: !isNaN(gd.freqNumber) ? "ready" : "loading"
                        }));
                    }
                    if (gd.power) {
                        list.push(_createMetric("gpu.power", {
                            deviceId: gd.id, deviceName: gpuName,
                            label: i18n("%1 Power", gpuName), groupLabel: gpuName,
                            subLabel: i18n("Power"),
                            value: gd.powerNumber, displayValue: gd.power,
                            status: !isNaN(gd.powerNumber) ? "ready" : "loading"
                        }));
                    }
                }
            }
        }

        // Battery
        if (s.battery && s.battery.hasBattery && (neededGroups === null || neededGroups["bat"])) {
            list.push(_createMetric("bat.percentage", {
                value: s.battery.batNumericValue,
                displayValue: s.battery.batValue || "...",
                label: cfg.batLabel || "BAT",
                subLabel: i18n("Percentage"),
                status: !isNaN(s.battery.batNumericValue) ? "ready" : "loading"
            }));
            if (s.battery.powerValue) {
                list.push(_createMetric("bat.power", {
                    displayValue: s.battery.powerValue,
                    label: cfg.batLabel || "BAT",
                    subLabel: i18n("Power"),
                    status: "ready"
                }));
            }
            if (s.battery.batHealthValue) {
                list.push(_createMetric("bat.health", {
                    value: s.battery.batHealthNumericValue,
                    displayValue: s.battery.batHealthValue,
                    label: i18n("%1 Health", cfg.batLabel || "BAT"),
                    subLabel: i18n("Health"),
                    status: !isNaN(s.battery.batHealthNumericValue) ? "ready" : "loading"
                }));
            }
        }

        // Network
        if (s.network && (neededGroups === null || neededGroups["net"])) {
            list.push(_createMetric("net.down", {
                value: s.network.netDownRaw,
                displayValue: s.network.netDownValue,
                label: cfg.netLabel,
                subLabel: i18n("Download"),
                icon: cfg.resolveIcon("network-download-symbolic"),
                status: !isNaN(s.network.netDownRaw) ? "ready" : "loading"
            }));
            list.push(_createMetric("net.up", {
                value: s.network.netUpRaw,
                displayValue: s.network.netUpValue,
                label: cfg.netLabel,
                subLabel: i18n("Upload"),
                icon: cfg.resolveIcon("network-upload-symbolic"),
                status: !isNaN(s.network.netUpRaw) ? "ready" : "loading"
            }));
            if (s.network.netTotalDownValue && s.network.netTotalDownValue !== "..." && !isNaN(s.network.netTotalDownRaw)) {
                list.push(_createMetric("net.totalDown", {
                    value: s.network.netTotalDownRaw,
                    displayValue: s.network.netTotalDownValue,
                    label: i18n("%1 Total ↓", cfg.netLabel),
                    subLabel: i18n("Total Downloaded"),
                    icon: cfg.resolveIcon("network-download-symbolic"),
                    status: "ready"
                }));
            }
            if (s.network.netTotalUpValue && s.network.netTotalUpValue !== "..." && !isNaN(s.network.netTotalUpRaw)) {
                list.push(_createMetric("net.totalUp", {
                    value: s.network.netTotalUpRaw,
                    displayValue: s.network.netTotalUpValue,
                    label: i18n("%1 Total ↑", cfg.netLabel),
                    subLabel: i18n("Total Uploaded"),
                    icon: cfg.resolveIcon("network-upload-symbolic"),
                    status: "ready"
                }));
            }
            if (s.network.hasWifiSignal && !isNaN(s.network.netSignalRaw)) {
                list.push(_createMetric("net.signal", {
                    value: s.network.netSignalRaw,
                    displayValue: s.network.netSignalValue,
                    label: i18n("%1 Signal", cfg.netLabel),
                    subLabel: i18n("Wi-Fi Signal"),
                    icon: cfg.resolveIcon("network-wireless-symbolic"),
                    status: "ready"
                }));
            }
            if (s.network.netIpValue && s.network.netIpValue !== "..." && s.network.netIpValue !== "") {
                list.push(_createMetric("net.ip", {
                    displayValue: s.network.netIpValue,
                    label: cfg.netLabel,
                    subLabel: i18n("IP address"),
                    icon: cfg.resolveIcon("network-symbolic"),
                    status: "ready"
                }));
            }
        }

        // Disk instances
        if (s.disk && (neededGroups === null || neededGroups["disk"])) {
            var dList = s.disk.diskDataList;
            if (dList && dList.length > 0) {
                for (var di = 0; di < dList.length; di++) {
                    var dd = dList[di];
                    var dName = dd.name || dd.id;
                    list.push(_createMetric("disk.read", {
                        deviceId: dd.id, deviceName: dName,
                        label: dName, groupLabel: dName,
                        subLabel: i18n("Read"),
                        icon: cfg.resolveIcon("network-download-symbolic"),
                        displayValue: dd.read,
                        status: dd.read === "..." ? "loading" : "ready"
                    }));
                    list.push(_createMetric("disk.write", {
                        deviceId: dd.id, deviceName: dName,
                        label: dName, groupLabel: dName,
                        subLabel: i18n("Write"),
                        icon: cfg.resolveIcon("network-upload-symbolic"),
                        displayValue: dd.write,
                        status: dd.write === "..." ? "loading" : "ready"
                    }));
                    if (dd.temp) {
                        list.push(_createMetric("disk.temp", {
                            deviceId: dd.id, deviceName: dName,
                            label: dName, groupLabel: dName,
                            subLabel: dName,
                            value: dd.tempNumber,
                            displayValue: dd.temp,
                            status: !isNaN(dd.tempNumber) ? "ready" : "unavailable"
                        }));
                    }
                }
            }

            if (s.disk.diskUsedPercentValue) {
                list.push(_createMetric("disk.usage", {
                    value: s.disk.diskUsedPercentRaw,
                    displayValue: s.disk.diskUsedPercentValue,
                    label: i18n("%1 Usage", cfg.diskLabel),
                    status: !isNaN(s.disk.diskUsedPercentRaw) ? "ready" : "loading"
                }));
            }

            if (s.disk.diskSpaceValue) {
                list.push(_createMetric("disk.space", {
                    value: s.disk.diskUsedRaw,
                    displayValue: s.disk.diskSpaceValue,
                    label: i18n("%1 Space", cfg.diskLabel),
                    status: !isNaN(s.disk.diskUsedRaw) ? "ready" : "loading"
                }));
            }
        }

        // Fan instances
        if (s.fans && s.fans.hasFanData && (neededGroups === null || neededGroups["fan"])) {
            var fList = s.fans.fanDataList;
            for (var fi = 0; fi < fList.length; fi++) {
                var fd = fList[fi];
                var fName = fd.name || i18n("Fan %1", fd.number);
                list.push(_createMetric("fan.speed", {
                    deviceId: fd.id, deviceName: fName,
                    label: fName,
                    groupLabel: cfg.fanLabel,
                    subLabel: fName,
                    value: fd.valueNumber,
                    displayValue: (fd.isEstimated ? "~" : "") + fd.value,
                    popupDisplay: fd.rpmValue,
                    status: !isNaN(fd.valueNumber) ? "ready" : "loading"
                }));
            }
        }

        // Uptime
        if (s.uptime && s.uptime.uptimeValue && (neededGroups === null || neededGroups["uptime"])) {
            list.push(_createMetric("uptime.uptime", {
                label: i18n("Uptime"),
                groupLabel: i18n("Uptime"),
                subLabel: i18n("Uptime"),
                displayValue: s.uptime.uptimeValue,
                status: s.uptime.uptimeValue === "..." ? "loading" : "ready"
            }));
        }

        return list;
    }
}
