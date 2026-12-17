// Pure state logic. All arguments and values are percentages (0-100).
function percent(value) {
    if (value === null || value === undefined || value === "")
        return -1
    var n = Number(value)
    return isFinite(n) && n >= 0 ? Math.min(100, n) : -1
}

function stageFor(load, previous) {
    if (load < 0) return 0
    var thresholds = [60, 80, 90]
    var stage = Math.max(0, Math.min(3, previous))
    while (stage < 3 && load >= thresholds[stage]) ++stage
    // 5 percentage points of hysteresis for recovery.
    while (stage > 0 && load < thresholds[stage - 1] - 5) --stage
    return stage
}

function step(cpu, ram, oldLoad, oldStage) {
    var peak = Math.max(cpu, ram)
    if (peak < 0) return { load: -1, stage: 0 }
    var load = oldLoad < 0 ? peak : 0.55 * oldLoad + 0.45 * peak
    return { load: load, stage: stageFor(load, oldStage) }
}
