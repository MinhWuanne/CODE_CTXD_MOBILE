TechnologyConfig = TechnologyConfig or {}

local techs_data = {
	[1] = {
		map = "keji_kuang_ditu_muniuliuma",
		icon = "keji_icon_muniuliuma",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 350),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[2] = {
		map = "keji_kuang_ditu_jinlan",
		icon = "keji_icon_jinlan",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[3] = {
		map = "keji_kuang_ditu_longgufanche",
		icon = "keji_icon_longgufanche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[4] = {
		map = "keji_kuang_ditu",
		icon = "keji_icon_zhugeliannu",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[5] = {
		map = "keji_kuang_ditu_piliche",
		icon = "keji_icon_piliche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[6] = {
		map = "keji_kuang_ditu_yunshu",
		icon = "keji_icon_yunshu",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[7] = {
		map = "keji_kuang_ditu_chongche",
		icon = "keji_icon_chongche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[8] = {
		map = "keji_kuang_ditu_daoche",
		icon = "keji_icon_daoche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[9] = {
		map = "keji_kuang_ditu_1",
		icon = "keji_icon_zhanche1",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[10] = {
		map = "keji_kuang_ditu_2",
		icon = "keji_icon_zhanche2",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[11] = {
		map = "keji_kuang_ditu_3",
		icon = "keji_icon_zhanche3",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[12] = {
		map = "keji_kuang_ditu_4",
		icon = "keji_icon_zhanche4",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[13] = {
		map = "keji_kuang_ditu_6",
		icon = "keji_icon_yangche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},

	[14] = {
		map = "keji_kuang_ditu_7",
		icon = "keji_icon_huoche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[15] = {
		map = "keji_kuang_ditu_8",
		icon = "keji_icon_niuche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[16] = {
		map = "keji_kuang_ditu",
		icon = "keji_icon_yangche",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[17] = {
		map = "keji_kuang_ditu",
		icon = "keji_icon_muniuliuma",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[18] = {
		map = "keji_kuang_ditu",
		icon = "keji_icon_muniuliuma",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
	[19] = {
		map = "keji_kuang_ditu",
		icon = "keji_icon_muniuliuma",
		pos = {cc.p(137, 175),cc.p(276, 239),cc.p(209, 309),cc.p(421, 397),cc.p(648, 357),cc.p(538, 245),cc.p(406, 239),
				cc.p(306, 100),cc.p(462, 106),cc.p(647, 153),cc.p(752, 237),cc.p(806, 345),cc.p(896, 257),cc.p(863, 130),
		}
	},
}



function TechnologyConfig.GetTechInfo(tech_id)
	if not tech_id or tonumber(tech_id) > #techs_data then
		print("无效的tech_id")
		return
	end
	--print("TechnologyConfig "..techs_data[tonumber(tech_id)].map)
	return techs_data[tonumber(tech_id)]
end

function TechnologyConfig.GetTechPos(tech_id)
	local data = TechnologyConfig.GetTechInfo(tech_id)
	return data.pos
end

function TechnologyConfig.GetTechMap(tech_id)
	local data = TechnologyConfig.GetTechInfo(tech_id)
	return data.map
end

function TechnologyConfig.GetTechIcon(tech_id)
	local data = TechnologyConfig.GetTechInfo(tech_id)
	print("-----------------GetTechIcon----------------")
	print(tech_id)
	print("-----------------GetTechIcon----------------")
	return data.icon
end