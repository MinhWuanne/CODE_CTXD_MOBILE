local GodGeneralsOffsets = {}
local heros = {}

heros["47"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y

heros["50"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y

heros["51"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y

heros["52"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y

heros["55"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y

heros["57"] =
    {
        pos = {
            [1] = {x = 0, y = 0},
            [2] = {x = 0, y = 0}
        },
        scale = 1,
    }--x,y



function GodGeneralsOffsets.GetConfig( heroid )
	return heros[tostring(heroid)]
end

return GodGeneralsOffsets