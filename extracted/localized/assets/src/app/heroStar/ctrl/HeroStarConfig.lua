HeroStarConfig = HeroStarConfig or {}

--------------------------------------------------------

Config.SMALL = 0
Config.BIG = 1

local config_default = {
	[1] = {
		pos = cc.p(317, 612),
		iconType = Config.SMALL,
		line = {4},
	},
	[2] = {
		pos = cc.p(512, 612),
		iconType = Config.SMALL,
		line = {5},
	},
	[3] = {
		pos = cc.p(225, 527),
		iconType = Config.SMALL,
		line = {10, 6},
	},
	[4] = {
		pos = cc.p(427, 522),
		iconType = Config.SMALL,
		line = {1, 5, 6},
	},
	[5] = {
		pos = cc.p(660, 525),
		iconType = Config.SMALL,
		line ={2, 4},
	},
	[6] = {
		pos = cc.p(425, 415),
		iconType = Config.SMALL,
		line = {3, 4, 7, 11},
	},
	[7] = {
		pos = cc.p(555, 410),
		iconType = Config.SMALL,
		line = {6},
	},
	[8] = {
		pos = cc.p(687, 412),
		iconType = Config.SMALL,
		line = {13},
	},
	[9] = {
		pos = cc.p(107, 327),
		iconType = Config.SMALL,
		line = {10},
	},
	[10] = {
		pos = cc.p(285, 395),
		iconType = Config.SMALL,
		line = {3, 9},
	},
	[11] = {
		pos = cc.p(427, 272),
		iconType = Config.BIG,
		line = {6, 12, 13, 16, 17},
	},
	[12] = {
		pos = cc.p(240, 242),
		iconType = Config.SMALL,
		line = {11, 14},
	},
	[13] = {
		pos = cc.p(692, 245),
		iconType = Config.SMALL,
		line = {8, 11},
	},
	[14] = {
		pos = cc.p(107, 132),
		iconType = Config.SMALL,
		line = {12},
	},
	[15] = {
		pos = cc.p(277, 95),
		iconType = Config.SMALL,
		line = {16},
	},
	[16] = {
		pos = cc.p(420, 92),
		iconType = Config.SMALL,
		line = {11, 15},
	},
	[17] = {
		pos = cc.p(622, 102),
		iconType = Config.SMALL,
		line = {11, 18},
	},
	[18] = {
		pos = cc.p(755, 90),
		iconType = Config.SMALL,
		line = {17},
	},
}

local config_temp1 = {
	[1] = {
		pos = cc.p(440, 593),
		iconType = Config.SMALL,
		line = {4},
	},
	[2] = {
		pos = cc.p(678, 590),
		iconType = Config.SMALL,
		line = {5},
	},
	[3] = {
		pos = cc.p(216, 450),
		iconType = Config.SMALL,
		line = {4, 6},
	},
	[4] = {
		pos = cc.p(410, 383),
		iconType = Config.BIG,
		line = {1, 3, 5, 8, 9},
	},
	[5] = {
		pos = cc.p(610, 371),
		iconType = Config.SMALL,
		line ={2, 4},
	},
	[6] = {
		pos = cc.p(165, 298),
		iconType = Config.SMALL,
		line = {3},
	},
	[7] = {
		pos = cc.p(113, 110),
		iconType = Config.SMALL,
		line = {8},
	},
	[8] = {
		pos = cc.p(411, 111),
		iconType = Config.SMALL,
		line = {4},
	},
	[9] = {
		pos = cc.p(725, 116),
		iconType = Config.SMALL,
		line = {4},
	},

}

local tPos = {
	["DEFAULT"] = config_default,
	["SPECIAL"] = config_temp1,
}

-------------------------------------------------------

function HeroStarConfig.GetConfig(sectionId, lv)
	if sectionId ~= 1 then
		return tPos["DEFAULT"]
	else
		return tPos["SPECIAL"]
	end
end

function HeroStarConfig.GetPos(sectionId, lv, idx)
	local config = HeroStarConfig.GetConfig(sectionId, lv)
	return config[idx].pos
end

function HeroStarConfig.GetLine(sectionId, lv, idx)
	local config = HeroStarConfig.GetConfig(sectionId, lv)
	return config[idx].line
end