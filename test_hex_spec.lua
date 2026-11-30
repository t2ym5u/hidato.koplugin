local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"

package.preload["gettext"] = function()
    return setmetatable({}, { __call = function(_, s) return s end })
end
package.path = DIR .. "common/?.lua;" .. DIR .. "?.lua;" .. package.path

-- Hidato on hexagons: consecutive numbers share a side, every puzzle has
-- one solution (checked by the exhaustive counter, not by the solver that
-- dug it), levels show fewer clues as they go up, and saves keep the grid.
describe("Hidato on hexagons", function()
    local Board, Logic, Topology

    setup(function()
        Board    = dofile(DIR .. "board.lua")
        Logic    = assert(loadfile(DIR .. "logic.lua"))()
        Topology = require("grid_topology")
    end)

    local function newBoard(n, diff, seed)
        math.randomseed(seed)
        return Board:new{ n = n, grid = "hex", difficulty = diff }
    end

    it("the solver's hex distance is the topology's", function()
        for r1 = 1, 6 do for c1 = 1, 6 do for r2 = 1, 6 do for c2 = 1, 6 do
            assert.are.equal(Topology.hexDistance(r1, c1, r2, c2),
                Logic._hexDistance(r1 - 1, c1 - 1, r2 - 1, c2 - 1))
        end end end end
    end)

    it("the solution is a path of neighbouring hexagons", function()
        local b = newBoard(6, "hard", 3)
        local where = {}
        for r = 1, 6 do for c = 1, 6 do where[b.solution[r][c]] = { r, c } end end
        for k = 1, 35 do
            local a, z = where[k], where[k + 1]
            assert.are.equal(1, Topology.hexDistance(a[1], a[2], z[1], z[2]))
        end
    end)

    it("every level and size: unique, and fewer clues as the level goes up", function()
        for _, n in ipairs({ 5, 6 }) do
            local avg = {}
            for _, d in ipairs({ "easy", "medium", "hard" }) do
                local sum = 0
                for seed = 1, 4 do
                    local b = newBoard(n, d, seed)
                    local count, exhausted = Board._countCompletions(b.puzzle, b.given, n, 2, 4000000, "hex")
                    assert.is_false(exhausted)
                    assert.are.equal(1, count, n .. " " .. d .. " seed " .. seed)
                    for r = 1, n do for c = 1, n do if b.given[r][c] then sum = sum + 1 end end end
                end
                avg[d] = sum / 4
            end
            assert.is_true(avg.easy > avg.medium and avg.medium > avg.hard,
                ("%d: %.1f / %.1f / %.1f"):format(n, avg.easy, avg.medium, avg.hard))
        end
    end)

    it("saves and loads the grid; a save from before it is square", function()
        local b = newBoard(5, "medium", 1)
        local b2 = Board:new{ empty = true }
        assert.is_true(b2:load(b:serialize()))
        assert.are.equal("hex", b2.grid)
        assert.are.same(b.puzzle, b2.puzzle)
        local old = b:serialize()
        old.grid = nil
        local b3 = Board:new{ empty = true, grid = "hex" }
        assert.is_true(b3:load(old))
        assert.are.equal("square", b3.grid)
    end)

    it("the same seed gives the same puzzle", function()
        assert.are.same(newBoard(6, "hard", 8).puzzle, newBoard(6, "hard", 8).puzzle)
    end)
end)
