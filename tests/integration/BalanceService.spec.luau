--!strict
-- P26 A1/A2/A5. Two independent servers share only the injected persistent record.
type API = typeof(require(game:GetService("ServerScriptService").Server.BalanceService))
type RecordAPI = typeof(require(game:GetService("ServerScriptService").Server.BalanceRecord))
local loadModule = (require :: unknown) :: (string) -> unknown
local Record = if script
    then require(game:GetService("ServerScriptService").Server.BalanceRecord)
    else loadModule("../../src/server/BalanceRecord") :: RecordAPI
local AircraftHealth = (
    if script
        then require(game:GetService("ServerScriptService").Server.AircraftHealth)
        else loadModule("../../src/server/AircraftHealth")
) :: typeof(require(game:GetService("ServerScriptService").Server.AircraftHealth))
local MatchService = (
    if script
        then require(game:GetService("ServerScriptService").Server.MatchService)
        else loadModule("../../src/server/MatchService")
) :: typeof(require(game:GetService("ServerScriptService").Server.MatchService))
return function(test: (string, () -> ()) -> (), raw: unknown)
    local api = raw :: API
    local function online(): boolean
        return true
    end
    local function waitingForStartup(read: () -> unknown)
        local balance = api.new({
            read = read,
            update = function()
                error("read-only startup fixture")
            end,
        })
        local seconds = 100
        local match = MatchService.new({ minimumPlayers = 2, durationSeconds = 600, seed = 1 }, {
            now = function()
                return seconds
            end,
            releaseLife = function() end,
            minimumPlayers = function()
                return balance.latest().settings.minimumPlayers
            end,
            intermissionReady = balance.initialSettingsResolved,
            intermission = function()
                return balance.latest().settings.intermission
            end,
        })
        match.join(1)
        match.join(2)
        local function advance(value: number)
            seconds = value
            match.refreshIntermission()
        end
        return balance, match, advance
    end
    test("P36 cold lobby waits for the saved minimum and duration before counting down", function()
        for _, minimum in { 2, 3 } do
            local initial = Record.initial()
            local values = table.clone(initial.settings)
            values.minimumPlayers, values.intermission = minimum, 15
            local request = assert(Record.request({
                action = "saveAndApply",
                revision = initial.revision,
                name = "Saved lobby preset",
                settings = values,
            }))
            local saved = assert(Record.apply(initial, request, 1, 1))
            local balance, match, advance = waitingForStartup(function()
                return saved
            end)
            advance(190)
            assert(not balance.initialSettingsResolved(), "cold default cache claimed readiness")
            assert(
                match.snapshot().intermissionId == 0 and not match.deploy(),
                "lobby started on the provisional defaults"
            )
            assert(balance.refresh(), "saved preset did not resolve")
            advance(190)
            if minimum == 3 then
                assert(match.snapshot().intermissionId == 0, "lobby ignored the saved higher minimum")
                match.join(3)
            end
            local current = match.snapshot()
            assert(
                current.intermissionId > 0 and current.intermissionUntil == 205,
                "lobby did not capture the saved 15 seconds"
            )
        end
    end)
    test("P36 a missing, invalid or unavailable startup record releases the lobby on defaults", function()
        for _, read in
            {
                function(): unknown
                    return nil
                end,
                function(): unknown
                    return false
                end,
                function(): unknown
                    error("store unavailable")
                end,
            }
        do
            local balance, match, advance = waitingForStartup(read)
            assert(match.snapshot().intermissionId == 0, "lobby started before storage returned")
            balance.refresh()
            assert(balance.initialSettingsResolved(), "failed or empty startup kept the lobby gated")
            advance(111)
            local current = match.snapshot()
            assert(
                current.intermissionId > 0 and current.intermissionUntil == 231,
                "lobby did not start its default clock"
            )
        end
    end)
    test(
        "P36 saved minimum and time edits reach a waiting lobby without rewriting its current countdown",
        function()
            local stored: unknown = nil
            local balance = api.new({
                read = function()
                    return stored
                end,
                update = function(change)
                    local nextValue = change(stored)
                    if nextValue ~= nil then
                        stored = nextValue
                    end
                    return nextValue
                end,
            })
            local seconds = 100
            local match = MatchService.new({ minimumPlayers = 2, durationSeconds = 600, seed = 1 }, {
                now = function()
                    return seconds
                end,
                releaseLife = function() end,
                minimumPlayers = function()
                    return balance.latest().settings.minimumPlayers
                end,
                intermission = function()
                    return balance.latest().settings.intermission
                end,
                captureDuration = function()
                    balance.capture()
                    return balance.round().settings.roundDuration
                end,
            })
            local function apply(minimum: number, intermission: number)
                local live = balance.latest()
                local values = table.clone(live.settings)
                values.minimumPlayers = minimum
                values.intermission = intermission
                local request = assert(Record.request({
                    action = "saveAndApply",
                    revision = live.revision,
                    name = "Lobby settings",
                    settings = values,
                }))
                assert(balance.write(request, 1, 1, online))
                match.refreshIntermission()
            end

            apply(3, 30)
            match.join(1)
            match.join(2)
            assert(match.snapshot().intermissionId == 0, "preset minimum was ignored")
            apply(2, 30)
            local first = match.snapshot()
            assert(
                first.intermissionUntil == 130 and first.intermissionId > 0,
                "first saved duration missing"
            )
            seconds = 106
            apply(2, 10)
            assert(match.snapshot().intermissionUntil == 130, "duration edit changed established clock")
            apply(3, 10)
            assert(match.snapshot().intermissionId == 0, "raised minimum failed to cancel the clock")
            seconds = 108
            apply(2, 10)
            local fresh = match.snapshot()
            assert(
                fresh.intermissionId > first.intermissionId and fresh.intermissionUntil == 118,
                "replacement countdown ignored latest duration"
            )
            seconds = 118
            assert(
                match.deploy() and balance.round().activeRevision == balance.latest().activeRevision,
                "deployment did not capture live settings"
            )
            assert(match.ready(1, 1) and match.ready(2, 1) and match.activate(), "fixture did not activate")
            apply(2, 20)
            assert(balance.round().settings.intermission == 10, "edit leaked into deployed preset")
            assert(match.abort(1, "FixtureResult"))
            local replay = match.snapshot()
            assert(
                replay.intermissionUntil == 138 and replay.result and replay.result.reason == "FixtureResult",
                "replay countdown and committed result did not coexist"
            )
        end
    )
    test("Updated Production Settings persist under the same name and apply on deployment", function()
        local stored: unknown = nil
        local storage = {
            read = function(): unknown
                return stored
            end,
            update = function(change: (unknown) -> unknown): unknown
                local updated = change(stored)
                if updated ~= nil then
                    stored = updated
                end
                return updated
            end,
        }
        local server = api.new(storage)
        local name = "Production Settings"
        local values = table.clone(server.latest().settings)
        local function write(service: typeof(server), action: string, revision: number, settings: unknown?)
            return service.write(
                assert(
                    Record.request({ action = action, revision = revision, name = name, settings = settings })
                ),
                1,
                1,
                online
            )
        end

        assert(write(server, "save", 0, values))
        assert(write(server, "apply", 1))
        local edited = table.clone(server.latest().presets[name])
        edited.rocketDamage = 175
        edited.aircraftHealthPerGround = 900
        edited.m7Damage = 7
        assert(write(server, "save", 2, edited))

        local restarted = api.new(storage)
        assert(restarted.refresh())
        assert(restarted.latest().presets[name].rocketDamage == 175, "same-name save was lost")
        assert(
            restarted.latest().activeName == name and restarted.latest().settings.rocketDamage == 150,
            "save changed the live snapshot"
        )
        restarted.capture()
        assert(write(restarted, "apply", 3))
        assert(restarted.round().settings.rocketDamage == 150, "apply changed the captured round")
        restarted.capture()
        assert(restarted.round().settings.rocketDamage == 175, "deployment missed the applied values")

        local deployed = restarted.round().settings
        local aircraft =
            AircraftHealth.new(deployed.aircraftHealthPerGround, deployed.m7Damage, deployed.rocketDamage)
        assert(aircraft.reset(1, 2), "aircraft did not initialize for two Ground players")
        assert(aircraft.snapshot().maximum == 1800, "aircraft did not use the saved health multiplier")
        assert(aircraft.impact(1, "rocket", "RocketLauncher", true) == 175, "rocket used the wrong damage")
        assert(aircraft.impact(1, "rifle", "M7", true) == 7, "rifle used the wrong damage")
        assert(aircraft.snapshot().health == 1618, "aircraft did not retain both hits")

        local anotherServer = api.new(storage)
        assert(
            anotherServer.refresh() and anotherServer.latest().settings.rocketDamage == 175,
            "fresh server missed applied values"
        )
    end)
    test("Save and apply atomically overwrites the live preset for the next round", function()
        local stored: unknown = nil
        local storage = {
            read = function(): unknown
                return stored
            end,
            update = function(change: (unknown) -> unknown): unknown
                local replacement = change(stored)
                if replacement ~= nil then
                    stored = replacement
                end
                return replacement
            end,
        }
        local server = api.new(storage)
        local function request(revision: number, health: number)
            local values = table.clone(server.latest().settings)
            values.groundHealth = health
            return {
                action = "saveAndApply",
                revision = revision,
                name = "Production Settings",
                settings = values,
            }
        end
        local first = assert(Record.request(request(0, 123)))
        assert(not server.write(first, 2, 1, online), "ordinary player could apply a draft")
        assert(server.write(first, 1, 1, online))
        server.capture()
        assert(Record.request(request(1, 0)) == nil, "invalid draft was accepted")
        local edited = assert(Record.request(request(1, 193)))
        assert(server.write(edited, 1, 1, online))
        assert(not server.write(edited, 1, 1, online), "stale draft was accepted twice")
        local live = server.latest()
        assert(live.revision == 2 and live.activeRevision == 2, "edit must commit once")
        assert(live.presets["Production Settings"].groundHealth == 193, "edit did not save")
        assert(live.settings.groundHealth == 193, "edit did not apply")
        assert(server.round().settings.groundHealth == 123, "edit changed existing round")
        server.capture()
        assert(server.round().settings.groundHealth == 193, "next round missed edit")

        local restarted = api.new(storage)
        assert(
            restarted.refresh() and restarted.latest().settings.groundHealth == 193,
            "restart lost applied edit"
        )
        local restore = assert(Record.request({ action = "restore", revision = 2 }))
        assert(restarted.write(restore, 1, 1, online))
        assert(restarted.latest().settings.groundHealth == 123, "prior live snapshot was lost")
    end)
    test(
        "P26 two servers recover missed notifications, keep the round snapshot, restore and survive restart",
        function()
            local stored: unknown = nil
            local deps = {
                read = function(): unknown
                    return stored
                end,
                update = function(transform: (unknown) -> unknown): unknown
                    local nextValue = transform(stored)
                    if nextValue ~= nil then
                        stored = nextValue
                    end
                    return nextValue
                end,
            }
            local a, b = api.new(deps), api.new(deps)
            local grant = assert(Record.request({ action = "grant", revision = 0, userId = 2 }))
            assert(a.write(grant, 1, 1, online))
            assert(b.refresh())
            local values = table.clone(b.latest().settings)
            values.minimumPlayers = 4
            values.medkitHeal = 55
            values.medkitSingleUse = false
            values.intermission = 30
            local save =
                assert(Record.request({ action = "save", revision = 1, name = "Trial", settings = values }))
            assert(b.write(save, 2, 1, online))
            assert(not a.write(save, 1, 1, online), "stale save overwrote a newer edit")
            assert(
                b.write(
                    assert(Record.request({ action = "apply", revision = 2, name = "Trial" })),
                    2,
                    1,
                    online
                )
            )
            assert(b.round().settings.minimumPlayers == 2, "applying a preset changed the current match")
            assert(
                a.latest().revision == 1 and a.refresh() and a.latest().activeRevision == 3,
                "refresh missed authoritative revision"
            )
            a.capture()
            assert(a.round().settings.minimumPlayers == 4, "deployment missed new minimum")
            local restarted = api.new(deps)
            assert(restarted.refresh())
            restarted.capture()
            assert(
                restarted.round().settings.medkitHeal == 55 and restarted.round().settings.medkitSingleUse,
                "restart lost medkit settings"
            )
            assert(a.write(assert(Record.request({ action = "restore", revision = 3 })), 1, 1, online))
            assert(
                a.latest().activeRevision == 4 and a.latest().settings.minimumPlayers == 2,
                "rollback failed to advance and restore"
            )
            assert(a.round().settings.minimumPlayers == 4, "rollback changed an existing round")
            assert(b.refresh())
            b.capture()
            assert(
                b.round().activeRevision == 4 and b.round().settings.minimumPlayers == 2,
                "other server missed rollback"
            )
            local revoke = assert(Record.request({ action = "revoke", revision = 4, userId = 2 }))
            assert(a.write(revoke, 1, 1, online))
            local staleClient = assert(Record.request({ action = "apply", revision = 5, name = "Trial" }))
            assert(not b.write(staleClient, 2, 1, online), "revoked tester wrote from stale cache")
            assert(
                b.refresh() and b.latest().revision == 5 and #b.latest().trusted == 0,
                "revocation failed to converge"
            )
        end
    )
    test(
        "P26 read and write failures preserve confirmed settings, stop and disconnect cancel writes",
        function()
            local calls = 0
            local service = api.new({
                read = function(): unknown
                    error("read outage")
                end,
                update = function(_transform: (unknown) -> unknown): unknown
                    calls += 1
                    error("write outage")
                end,
            })
            local req = assert(Record.request({ action = "apply", revision = 0, name = "Shipped" }))
            assert(
                not service.refresh() and service.status() == "Storage unavailable",
                "outage was reported as success"
            )
            assert(not service.write(req, 2, 1, online) and calls == 0, "untrusted actor reached storage")
            assert(not service.write(req, 1, 1, function()
                return false
            end) and calls == 0, "disconnected actor reached storage")
            assert(not service.write(req, 1, 1, online) and calls == 1, "failed save was accepted")
            assert(
                service.latest().revision == 0 and service.round().settings.aircraftHealthPerGround == 1000,
                "outage replaced last good values"
            )
            service.stop()
            assert(
                not service.refresh() and not service.write(req, 1, 1, online) and calls == 1,
                "stopped service reached storage"
            )
        end
    )
    test(
        "Deleted preset remains deleted across another server and restart without changing the round",
        function()
            local stored: unknown = nil
            local deps = {
                read = function(): unknown
                    return stored
                end,
                update = function(change: (unknown) -> unknown): unknown
                    local nextValue = change(stored)
                    if nextValue ~= nil then
                        stored = nextValue
                    end
                    return nextValue
                end,
            }
            local a, b = api.new(deps), api.new(deps)
            local function write(service: typeof(a), action: string, revision: number, name: string)
                local payload: { [string]: unknown } = { action = action, revision = revision, name = name }
                if action == "save" then
                    payload.settings = service.latest().settings
                end
                return service.write(assert(Record.request(payload)), 1, 1, online)
            end
            assert(write(a, "save", 0, "Trial"), "save failed")
            assert(write(a, "apply", 1, "Trial"), "apply failed")
            assert(b.refresh(), "second server refresh")
            b.capture()
            assert(write(a, "delete", 2, "Trial"), "delete failed")
            assert(not write(b, "apply", 2, "Trial"), "stale apply after deletion")
            assert(b.refresh() and b.latest().presets.Trial == nil, "second server retained deleted preset")
            assert(b.round().activeName == "Trial", "delete changed running round")
            local restarted = api.new(deps)
            assert(
                restarted.refresh() and restarted.latest().presets.Trial == nil,
                "restart revived deleted preset"
            )
        end
    )
end
