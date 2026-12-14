-- ============================================================
--  EMBER — color palette (single source of truth for Hyprland)
-- ============================================================
-- Tokens are stored as RRGGBB hex strings. Use C.rgba(token, alpha)
-- to build the `rgba(rrggbbaa)` strings that Hyprland expects.
-- Alpha defaults to "ff" (fully opaque).

local C = {
    base     = "0a0e1a", -- window / bar background
    mantle   = "1e1e2e", -- deepest dark (text on accent hover)
    surface0 = "192831", -- raised inputs (wofi input, terminal black)
    surface1 = "2a3a4a", -- borders, selection backgrounds
    text     = "cdd6f4", -- foreground
    subtext  = "8a8fa6", -- muted-but-readable text
    muted    = "6c7086", -- inactive / disabled
    accent   = "ff8800", -- primary orange
    accent2  = "e96f5a", -- ember red / warning
    gold     = "ffaa33", -- connected / dual (warm)
    copper   = "bb6e59", -- running / all (warm)
    rose     = "9e5f55", -- single (warm)
    red      = "c8574b", -- danger / muted audio
}

function C.rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

return C
