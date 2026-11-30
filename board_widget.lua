local Blitbuffer = require("ffi/blitbuffer")
local Geom       = require("ui/geometry")
local RenderText = require("ui/rendertext")
local Size       = require("ui/size")

local Device         = require("device")
local Font           = require("ui/font")
local HexGrid        = require("hex_grid")
local HexWidgetBase  = require("hex_widget_base")
local gwb            = require("grid_widget_base")
local GridWidgetBase = gwb.GridWidgetBase
local drawLine       = gwb.drawLine

-- ---------------------------------------------------------------------------
-- Colour palette
-- ---------------------------------------------------------------------------

local C_BG        = Blitbuffer.COLOR_WHITE
local C_SEL       = Blitbuffer.COLOR_GRAY_D
local C_GIVEN_BG  = Blitbuffer.COLOR_GRAY_E
local C_WRONG     = Blitbuffer.COLOR_GRAY_B
local C_LINE      = Blitbuffer.COLOR_BLACK
local C_GIVEN_FG  = Blitbuffer.COLOR_BLACK
local C_USER_FG   = Blitbuffer.COLOR_GRAY_2

-- ---------------------------------------------------------------------------
-- HidatoBoardWidget
-- ---------------------------------------------------------------------------

local HidatoBoardWidget = GridWidgetBase:extend{
    board = nil,
}

function HidatoBoardWidget:init()
    local n       = self.board and self.board.n or 5
    self.cols     = n
    self.rows     = n
    self.max_value  = n * n
    GridWidgetBase.init(self)
    self._n = n
end

function HidatoBoardWidget:onCellTap(row, col)
    if self.onCellSelected then
        self.onCellSelected(row, col)
    end
end

-- ---------------------------------------------------------------------------
-- paintTo
-- ---------------------------------------------------------------------------

function HidatoBoardWidget:paintTo(bb, x, y)
    if not self.board then return end
    self.paint_rect = Geom:new{ x = x, y = y, w = self.dimen.w, h = self.dimen.h }

    local n    = self._n
    local cell = self.cell_w

    -- White background
    bb:paintRect(x, y, self.dimen.w, self.dimen.h, C_BG)

    -- -----------------------------------------------------------------------
    -- Cell backgrounds
    -- -----------------------------------------------------------------------
    for r = 1, n do
        for c = 1, n do
            local cx = x + math.floor((c - 1) * cell)
            local cy = y + math.floor((r - 1) * cell)
            local cw = math.ceil(cell)
            local ch = math.ceil(cell)

            if self.selected and self.selected.r == r and self.selected.c == c then
                bb:paintRect(cx, cy, cw, ch, C_SEL)
            elseif self.board.wrong_marks[r][c] then
                bb:paintRect(cx, cy, cw, ch, C_WRONG)
            elseif self.board:isGiven(r, c) then
                bb:paintRect(cx, cy, cw, ch, C_GIVEN_BG)
            end
        end
    end

    -- -----------------------------------------------------------------------
    -- Grid lines
    -- -----------------------------------------------------------------------
    -- The outer border is the board's only frame, so it is drawn thick
    -- enough to read as one.
    local thin  = Size.line.thin  or 1
    local thick = math.max(Size.line.thick or 2, math.floor(cell * 0.05))

    for i = 0, n do
        local lw = (i == 0 or i == n) and thick or thin
        -- The last line is drawn inside the widget, not past its edge.
        local p  = math.floor(i * cell) - (i == n and lw or 0)
        drawLine(bb, x + p, y, lw, self.dimen.h, C_LINE)
        drawLine(bb, x, y + p, self.dimen.w, lw, C_LINE)
    end

    -- -----------------------------------------------------------------------
    -- Cell values
    -- -----------------------------------------------------------------------
    local cell_padding = self.number_padding or 2
    local cell_inner   = math.max(1, math.floor(cell - 2 * cell_padding))

    for r = 1, n do
        for c = 1, n do
            local v = self.board:getDisplayValue(r, c)
            if v ~= 0 then
                local cx    = x + math.floor((c - 1) * cell)
                local cy    = y + math.floor((r - 1) * cell)
                local text  = tostring(v)
                local color = self.board:isGiven(r, c) and C_GIVEN_FG or C_USER_FG
                local m     = RenderText:sizeUtf8Text(0, cell_inner, self.number_face, text, true, false)
                local base  = cy + cell_padding + math.floor((cell_inner + m.y_top - m.y_bottom) / 2)
                local tx    = cx + cell_padding + math.floor((cell_inner - m.x) / 2)
                RenderText:renderUtf8Text(bb, tx, base, self.number_face, text, true, false, color)
            end
        end
    end
end

-- ---------------------------------------------------------------------------
-- Selection
-- ---------------------------------------------------------------------------

function HidatoBoardWidget:setSelected(r, c)
    self.selected = r and c and { r = r, c = c } or nil
end

-- ---------------------------------------------------------------------------
-- HidatoHexWidget — the same grid on hexagons. Given numbers on grey, a
-- wrong entry darker, the selected cell darker still; a thick outline round
-- the board.
-- ---------------------------------------------------------------------------

local HidatoHexWidget = HexWidgetBase:extend{
    board = nil,
}

function HidatoHexWidget:init()
    local n = self.board.n
    self.rows, self.cols = n, n
    HexWidgetBase.init(self)
    -- Largest face whose widest number (n*n) fits across a hexagon.
    local L = self.layout
    local sample = tostring(n * n)
    local max_w, max_h = L.hw * 1.35, L.s * 0.9
    local lo, hi, best = 6, math.max(6, math.floor(L.s)), 6
    while lo <= hi do
        local mid = math.floor((lo + hi) / 2)
        local m = RenderText:sizeUtf8Text(0, Device.screen:getWidth(), Font:getFace("cfont", mid), sample, true, false)
        if m.x <= max_w and (m.y_top + m.y_bottom) <= max_h then best, lo = mid, mid + 1 else hi = mid - 1 end
    end
    self.number_face = Font:getFace("cfont", best)
end

function HidatoHexWidget:onCellTap(r, c)
    if self.onCellSelected then self.onCellSelected(r, c) end
end

function HidatoHexWidget:setSelected(r, c)
    self.selected = r and c and { r = r, c = c } or nil
end

function HidatoHexWidget:paintTo(bb, x, y)
    if not self.board then return end
    self:beginPaint(bb, x, y, C_BG)
    local board, L = self.board, self.layout
    local n = board.n
    local lw = math.max(1, Size.line.thin or 1)
    local thick = math.max(Size.line.thick or 2, math.floor(L.s * 0.1))
    for r = 1, n do
        for c = 1, n do
            local cx, cy = self:cellCenter(r, c)
            local fill = C_BG
            if self.selected and self.selected.r == r and self.selected.c == c then
                fill = C_SEL
            elseif board.wrong_marks[r][c] then
                fill = C_WRONG
            elseif board:isGiven(r, c) then
                fill = C_GIVEN_BG
            end
            HexGrid.paintCell(bb, x + cx, y + cy, L.s, fill, C_LINE, lw)
        end
    end
    -- Board outline: every side that has no neighbour.
    local topo = board.topo
    for r = 1, n do
        for c = 1, n do
            local cx, cy = self:cellCenter(r, c)
            for d = 1, 6 do
                if not topo:step(r, c, d) then
                    HexGrid.paintEdge(bb, x + cx, y + cy, L.s, d, thick, C_LINE)
                end
            end
        end
    end
    for r = 1, n do
        for c = 1, n do
            local v = board:getDisplayValue(r, c)
            if v ~= 0 then
                local cx, cy = self:cellCenter(r, c)
                local text = tostring(v)
                local color = board:isGiven(r, c) and C_GIVEN_FG or C_USER_FG
                local m = RenderText:sizeUtf8Text(0, L.hw * 2, self.number_face, text, true, false)
                RenderText:renderUtf8Text(bb, math.floor(x + cx - m.x / 2),
                    math.floor(y + cy + (m.y_top - m.y_bottom) / 2), self.number_face, text, true, false, color)
            end
        end
    end
end

-- The widget a board needs: squares or hexagons.
function HidatoBoardWidget.forBoard(board, opts)
    opts.board = board
    if board.grid == "hex" then
        opts.max_width, opts.max_height = opts.max_w, opts.max_h
        return HidatoHexWidget:new(opts)
    end
    opts.max_size = math.min(opts.max_w, opts.max_h)
    return HidatoBoardWidget:new(opts)
end

return HidatoBoardWidget
