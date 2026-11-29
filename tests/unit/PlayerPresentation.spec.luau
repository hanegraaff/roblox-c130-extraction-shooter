--!strict
-- P10 A1/R04/R12: deterministic role, cue, target, rejection and readiness views.
type API = typeof(require(game:GetService("ReplicatedStorage").Shared.PlayerPresentation))

local function expect(actual: unknown, expected: unknown)
    assert(
        actual == expected,
        string.format("expected %s, observed %s", tostring(expected), tostring(actual))
    )
end

return function(test: (string, () -> ()) -> (), candidate: unknown)
    local rules = candidate :: API

    test("Round presentation distinguishes every phase, living role and local preview", function()
        expect(rules.view("Lobby", "Waiting", "Waiting", nil), "Waiting")
        expect(rules.view("Deploying", "Ground", "Alive", nil), "Deploying")
        expect(rules.view("Active", "Ground", "Alive", nil), "Ground")
        expect(rules.view("Active", "Gunship", "Alive", nil), "Operator")
        expect(rules.view("Results", "Ground", "Alive", nil), "Results")
        expect(rules.view("Resetting", "Gunship", "Alive", nil), "Resetting")
        expect(rules.view("Lobby", nil, nil, "Ground"), "GroundPreview")
        expect(rules.view("Lobby", nil, nil, "Gunship"), "OperatorPreview")
        expect(rules.view("Active", "Spectator", "Spectating", "Gunship"), "RoundLobby")
    end)

    test("P27 desktop and compact phone arrival text share one deadline", function()
        for seconds = 0, 20 do
            local now = 120 - seconds
            expect(rules.arrivalText(120, now), string.format("C-130 arrives in %d", seconds))
            expect(rules.arrivalText(120, now, true), string.format("C-130 in %ds", seconds))
        end
        expect(rules.arrivalText(120, 119.999, true), "C-130 in 1s")
        expect(rules.arrivalText(nil, 120, true), "Preparing")
    end)

    test("P24 arrival uses a delayed client's current server time and never opens theater early", function()
        expect(rules.view("Scatter", "Ground", "Alive", nil), "GroundScatter")
        expect(rules.view("Scatter", "Gunship", "Alive", nil), "OperatorArrival")
        expect(rules.view("Scatter", "Ground", "Eliminated", nil, true), "RoundLobby")
        expect(rules.view("Scatter", "Spectator", "Spectating", nil, true), "RoundLobby")
        expect(rules.arrivalText(120, 100), "C-130 arrives in 20")
        expect(rules.arrivalText(120, 107.8), "C-130 arrives in 13")
        expect(rules.arrivalText(120, 119.999), "C-130 arrives in 1")
        expect(rules.arrivalText(120, 120), "C-130 arrives in 0")
        expect(rules.arrivalText(nil, 120), "Preparing deployment")
        expect(rules.arrivalText(math.huge, 120), "Preparing deployment")
    end)

    test("Elimination and late arrival keep distinct headings without active controls", function()
        local eliminated = rules.view("Active", "Ground", "Eliminated", nil)
        local late = rules.view("Active", "Spectator", "Spectating", nil)
        expect((eliminated == "RoundLobby" and late == "RoundLobby"), true)
        expect(rules.view("Active", "Ground", "Eliminated", nil, true), "Spectator")
        expect(rules.view("Active", "Spectator", "Spectating", nil, true), "Spectator")
        expect(rules.view("Active", "Ground", "Alive", nil, true), "Ground")
        expect(rules.view("Results", "Ground", "Eliminated", nil, true), "Results")
        expect(rules.title("RoundLobby", true), "ELIMINATED • BACK IN THE LOBBY")
        expect(rules.title("Spectator", true), "ELIMINATED • SPECTATING")
        expect(rules.title("Spectator", false), "SPECTATING")
        expect(rules.view("Active", "Gunship", "Eliminated", nil), "RoundLobby")
        expect(rules.view("Unknown", {}, nil, "Gunship"), "Waiting")
    end)

    test("All competitive results have plain-language winning team and reason", function()
        local cases = {
            { "Ground", "AircraftDestroyed", "Ground team wins", "The C-130 was destroyed." },
            { "Ground", "OperatorForfeit", "Ground team wins", "The C-130 operator left the round." },
            { "Gunship", "GroundEliminated", "C-130 wins", "All ground players were eliminated." },
            { "Gunship", "GroundDeparted", "C-130 wins", "The last ground player left the round." },
            { "Gunship", "Timeout", "C-130 wins", "The C-130 survived until time ran out." },
        }
        for _, case in cases do
            local result = { roundId = 2, winner = case[1], reason = case[2] }
            expect(rules.resultText(result, 2), case[3] .. "\n" .. case[4])
        end
    end)

    test(
        "Round result ignores stale commits and gives unknown or canceled reasons a readable label",
        function()
            local result = { roundId = 5, winner = "None", reason = "NoParticipants" }
            expect(rules.resultText(result, 6), "Round ended")
            expect(rules.resultText(nil, 5), "Round ended")
            expect(rules.resultText(result, 5), "Round ended\nBoth sides left the round.")
            result.reason = "Unrecognized"
            expect(rules.resultText(result, 5), "Round ended\nThe round was canceled.")
        end
    )

    test("Health and ammunition gauges use their actual capacity and reject incomplete data", function()
        expect(rules.gaugeFraction(100, 100), 1)
        expect(rules.gaugeFraction(50, 200), 0.25)
        expect(rules.gaugeFraction(1000, 1000), 1)
        expect(rules.gaugeFraction(1000, 9000), 1 / 9)
        expect(rules.gaugeFraction(1000, 10000), 0.1)
        expect(rules.gaugeFraction(29, 30), 29 / 30)
        expect(rules.gaugeFraction(0, 1), 0)
        expect(rules.gaugeFraction(400, 300), nil)
        expect(rules.gaugeFraction(1, 0 / 0), nil)
        expect(rules.gaugeFraction(nil, nil), nil)
        expect(rules.gaugeFraction(-1, 300), nil)
        expect(rules.gaugeFraction(math.huge, 300), nil)
        expect(rules.gaugeFraction(0 / 0, 300), nil)
    end)

    test("Countdowns represent deadline and unavailable state", function()
        expect(rules.remaining(30.2, 0.3), 30)
        expect(rules.remaining(10, 12), 0)
        expect(rules.remaining(math.huge, 0), nil)
        expect(rules.remaining(nil, 0), nil)
    end)

    test("Spectator cycles a stable unsorted roster in either direction and wraps", function()
        local alive = { 13, -2, 10 }
        expect(rules.spectatorTarget(alive, nil, 0), -2)
        expect(rules.spectatorTarget(alive, 13, 1), -2)
        expect(rules.spectatorTarget(alive, -2, -1), 13)
        expect(rules.spectatorTarget(alive, 10, 0), 10)
        expect(rules.spectatorTarget(alive, 10, 1), 13)
        expect(rules.spectatorTarget(alive, 10, -1), -2)
        expect((alive[1] == 13 and alive[2] == -2 and alive[3] == 10), true)
    end)

    test("A lost spectator target advances to a survivor or the no-target overview", function()
        expect(rules.spectatorTarget({ 10, 30 }, 20, 0), 30)
        expect(rules.spectatorTarget({ 10, 30 }, 30, 0), 30)
        expect(rules.spectatorTarget({ 10 }, 30, 0), 10)
        expect(rules.spectatorTarget({}, 10, 0), nil)
        expect(rules.spectatorTarget({}, 10, -1), nil)
    end)

    test("Rejected Ground actions have corrective text without changing any state", function()
        expect(
            rules.groundRejection("Pickup", false, "Available", false, true, nil, 0),
            "Actions are available to living Ground players."
        )
        expect(
            rules.groundRejection("Pickup", true, "Available", false, false, nil, 0),
            "Move closer to pick up the launcher."
        )
        expect(
            rules.groundRejection("Pickup", true, "Held", true, false, nil, 0),
            "You already carry the launcher."
        )
        expect(rules.groundRejection("Pickup", true, "Available", false, true, nil, 0), nil)
        expect(
            rules.groundRejection("Drop", true, "Held", false, false, nil, 0),
            "You aren't carrying the launcher."
        )
        expect(rules.groundRejection("Drop", true, "Held", true, false, nil, 0), nil)
        expect(rules.groundRejection("Reload", true, nil, false, false, nil, 0), "Equip the M-7 to reload.")
        local reloading = { ammo = 29, unlimitedReserve = true, capacity = 30, reloadUntil = 4 }
        expect(
            rules.groundRejection("Reload", true, nil, false, false, reloading, 3),
            "M-7 reload is already in progress."
        )
        expect(rules.groundRejection("Reload", true, nil, false, false, reloading, 4), nil)
        expect((reloading.ammo == 29 and reloading.reloadUntil == 4 and reloading.unlimitedReserve), true)
        reloading.ammo = 30
        expect(
            rules.groundRejection("Reload", true, nil, false, false, reloading, 4),
            "The M-7 magazine is full."
        )
    end)

    test("Readiness fills through the configured window and disappears at its deadline", function()
        expect(rules.readinessFraction(12, 12, 0), 0)
        expect(rules.readinessFraction(12, 12, 6), 0.5)
        expect(rules.readinessFraction(12, 12, 12), nil)
        expect(rules.readinessFraction(12, 12, 13), nil)
        expect(rules.readinessFraction(15, 15, 3), 1 - 12 / 15)
        expect(rules.readinessFraction(5, 2, 3.5), 0.25)
        expect(rules.readinessFraction(10, 1, 0), 0)
        expect(rules.readinessFraction(12, 0, 0), nil)
        expect(rules.readinessFraction(12, math.huge, 0), nil)
        expect(rules.readinessFraction(math.huge, 12, 0), nil)
        expect(rules.readinessFraction(nil, nil, 0), nil)
    end)

    test("Presentation intensity changes are bounded and cyclic in both directions", function()
        expect(rules.cycleIntensity("Full", false), "Off")
        expect(rules.cycleIntensity("Off", false), "Reduced")
        expect(rules.cycleIntensity("Reduced", false), "Full")
        expect(rules.cycleIntensity("Full", true), "Reduced")
        expect(rules.cycleIntensity("Reduced", true), "Off")
        expect(rules.cycleIntensity("Off", true), "Full")
        expect((rules.intensity("Off") == 0 and rules.intensity("Full") == 1), true)
        expect((rules.intensity("Reduced") > 0 and rules.intensity("Reduced") < 1), true)
    end)
end
