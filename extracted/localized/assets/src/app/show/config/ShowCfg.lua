SFM = {}
SFM.Qing_Dao_Army = 101            -- 轻骑兵+刀盾兵

--剧情部队配置
ShowCfg = {
	--1.冲向襄阳的第一支部队
	armylist1 = {
		[1] = {
			-- 方向:以x轴为角度0，逆时针计算  0- 90 : 1  90-180 : 3  180-270 : 5  270-360 : 7
		 	dir  = 5,      
		 	tp   = 101,
		 	time = 1.5,
		 	pic1 = "machao",
		 	pic2 = "qingqibing",
		 	pic3 = "gongjianbing",
		 	rad  = 135,
		 	skew = -0.35,
		 	pos  = cc.p(273,117),
		 	to   = cc.p(-200,-90),
			npos = cc.p(0,20),
			name = "world_role_liubao"
		},

		[2] = {
			dir  = 7,     
			tp   = 101,
			time = 1.8,
			pic1 = "machao",
			pic2 = "qingqibing",
			pic3 = "daodunbing",
			rad  = 225,
			skew = -0.35,
			pos  = cc.p(-350,86),
			to   = cc.p(270,-36),
			npos = cc.p(0,20),
			name = "world_role_xiongnubingtuan"
		},


		[3] = {
			dir  = 1,  
			tp   = 101,
			time = 2,    
			pic1 = "machao",
			pic2 = "qingqibing",
			pic3 = "gongjianbing",
			rad  = -45,
			skew = -0.35,
			pos  = cc.p(-250,-371),
			to   = cc.p(210,300),
			npos = cc.p(0,20),
			name = "world_role_xiongnubingtuan"
		},
		
		[4] = {
			dir  = 3,   
			tp   = 101,
			time = 1.8,
			pic1 = "machao",
			pic2 = "qingqibing",
			pic3 = "daodunbing",
			rad  = 45,
			skew = -0.35,
			pos  = cc.p(340,-340),
			to   = cc.p(-210,210),
			npos = cc.p(0,20),
			name = "world_role_xiongnubingtuan"
		},
	},

	--2.官员令号令英雄
	armylist2 = {
		herocnt = 20,
		limit   = 20
	},

	firelist = {
		--襄阳
		[1] = cc.p(0,91),
		[2] = cc.p(-117,-165),
		[3] = cc.p(-182,37),
		[4] = cc.p(197,43),
		[5] = cc.p(211,-143),
		[6] = cc.p(117,280),
		[7] = cc.p(586,226),
		[8] = cc.p(653,0),

		[9]  = cc.p(230,119),
		[10] = cc.p(342,342),
		[11] = cc.p(-220,-330),
		[12] = cc.p(-339,59),
	},

	herolist = {
		--襄阳
		[1] = "zhenji",
		[2] = "zhanghe",
		[3] = "xiahoudun",
		[4] = "caoren",
		[5] = "lejin",
		[6] = "zhaoyun",
		[7] = "machao",
		[8] = "huangzhong",
		[9]  = "huangyueying",
		[10] = "pangtong",
		[11] = "weiyan",
		[12] = "daqiao",
		[13] = "xiaoqiao",
		[14] = "ganning",
		[15] = "luxun",
		[16] = "sunce",
	}
}


--剧情阵型配置
ShowCfg[SFM.Qing_Dao_Army] = { 
                                    cc.p(0, 100),
	cc.p(-60, 20),  cc.p(-30, 20),  cc.p(0, 20),    cc.p(30, 20),   cc.p(60, 20),
	cc.p(-60, -30), cc.p(-30, -30), cc.p(0, -30),   cc.p(30, -30),  cc.p(60, -30),
	cc.p(-60, -80), cc.p(-30, -80), cc.p(0, -80),   cc.p(30, -80),  cc.p(60, -80),

	cc.p(-60, -130), cc.p(-30, -130), cc.p(0, -130),   cc.p(30, -130),  
	cc.p(-60, -180), cc.p(-30, -180), cc.p(0, -180),   cc.p(30, -180),  
}

function ShowCfg.GetArmyFormation(armytype)
    return ShowCfg[armytype]
end
