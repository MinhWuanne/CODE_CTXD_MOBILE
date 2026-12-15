--世界状态
WTag = {
	--城市数量
	CITY_NUM     = 254,
	--国家数量
	COUNTRY_NUM  = 4,
	--玩家部队个数
	SELF_UNIT_NUM= 3,
	--兵种个数
	UNIT_TYPE_NUM= 4,

	--城市状态
	CITY_PEACE   = 1,     -- 和平
	CITY_FIGHT   = 2,     -- 战争
	CITY_RUINS   = 3,     -- 废墟

	--城市地形
	TERRAIN_ZC   = 1,     -- 主城
	TERRAIN_DC   = 2,     -- 大城
	TERRAIN_GQ1  = 3,     -- 关卡1
	TERRAIN_GQ2  = 4,     -- 关卡2
	TERRAIN_AD   = 8,     -- 暗道

    --Rect类型
	RECT_BIG     = 1,     -- 大号
	RECT_MID     = 2,     -- 中号
	RECT_SML     = 3,     -- 小号

	--组队
	TEAM_OUT     = 0,     -- 无队伍
	TEAM_MEMB    = 1,     -- 队员
	TEAM_LEAD    = 2,     -- 队长

	JOIN_TEAM    = 1,     -- 加入队伍
	LEAVE_TEAM   = 2,     -- 离开队伍

	--国别
	FOREC_WEI    = 1,     
	FOREC_SHU    = 2,     
	FOREC_WU     = 3,     
	FOREC_MAN    = 4,     

	--结盟
	NATION_LEAGUE= 1,     -- 国家结盟
	BOTH_LEAGUE  = 2,     -- 双雄结盟

	--城市类型
	CITY_MAIN    = 1,     -- 主城
	CITY_NORMAL  = 2,     -- 普通城池

	-- 部队状态
	UNIT_IDLE    = 11,    -- 空闲
	UNIT_MOVE    = 12,    -- 移动中
	UNIT_BATTLE  = 13,    -- 战争中(排队)
	UNIT_FIGHT   = 14,    -- 战斗中
	UNIT_DUEL    = 15,    -- 单挑中
	UNIT_LEVY    = 16,    -- 募兵中
	UNIT_WAIT    = 17,    -- 待命中

	--护送战车状态
	HSZC_IDLE    = 1,     -- 到达一个城池固定停留时间状态
	HSZC_MOVE    = 12,    -- 移动中
	HSZC_BATTLE  = 13,    -- 战争中(排队)

	--状态转换
	WAIT_BATTLE  = 1,     -- 待命->排队
	BATTLE_DUEL  = 2,     -- 排队->出击
	DUEL_BATTLE  = 3,     -- 出击->排队
	BATTLE_FIGHT = 4,     -- 排队->战斗


	WAY_IDLE     = 3,     -- 普通移动
	WAY_GUANYUAN = 6,     -- 官员令召集
	WAY_TUJING   = 10,    -- 突进移动
	WAY_CHETUI   = 11,    -- 撤退移动

	--城市事件
	ZYZS_EVT     = 1,     -- 资源征收
	MZRW_EVT     = 2,     -- 蛮族任务
	XSRW_EVT     = 3,     -- 悬赏任务
	SJRW_EVT     = 6,     -- 世界任务
	SJBS_EVT     = 7,     -- 世界任务
	BFMS_EVT     = 5,     -- 拜访名仕
	HSZC_EVT     = 8,     -- 护送战车
	CFT_PHA_EVT  = 10,    -- 1v1城池幻影事件
	CFT_TOK_EVT  = 11,    -- 1v1城池军令事件
	CFT_BUF_EVT  = 12,    -- 1v1城池战力事件

	--城市的策略
	CELUE_IDLE   = 0,     -- 普通
	CELUE_TUJING = 1,     -- 突进
	CELUE_CHETUI = 2,     -- 撤退

	CELUE_TUJING_DIS = 3, -- 不可突进
	CELUE_CHETUI_DIS = 4, -- 不可撤退

	--手操类型
	HAND_WORLD   = 1, 	  --世界战
	HAND_ATKCITY = 2,	  --攻城战

	--手操类型
	ARMY_FIGHT   = 1,     --作战
	ARMY_MOVE    = 2,	  --移动
	ARMY_CALL    = 3, 	  --召集
	ARMY_LINE    = 4,     --上阵
	ARMY_INTO    = 5,     --进城


	--部队的类型
	UNIT_PLAYER  = 101,   -- 玩家(自己或者其他玩家)
	UNIT_NPC     = 102,   -- NPC(远征军和支援军,包括蛮族远征军)
	UNIT_SHADOW  = 103,   -- 幻影(幻影只会在攻城战中出现)
	--UNIT_NPC   = 104,   -- 新手任务前三天蛮族远征军
	UNIT_RESC    = 106,   -- 资源部队
	TYPE_HSZC    = 107,   -- 护送部队

	--世界任务
	TASK_GSCC    = 1,     -- 攻守城池
	TASK_KJKT    = 2,     -- 开疆扩土
	TASK_MZRQ    = 3,     -- 蛮族入侵
	TASK_TJXR    = 4,     -- 天降祥瑞
	TASK_SDGS    = 5,     -- 闪电战
	--
	TASK_CROSS_TJXR = 40,  -- 跨服天降祥瑞
	TASK_CROSS_YZ 	= 41,  -- 跨服远征
	TASK_CROSS_KJKT	= 42,  -- 跨服1v1

	--手操Tip类型
	TIP_WAIT     = 1,     --点击待命
	TIP_ONLINE   = 2,     --点击上阵
	TIP_ATK      = 3,     --点击出击
	TIP_WATCH    = 4,     --点击观战
	TIP_INTO     = 5,     --点击进城

	--占领城池类型
	OCCUPY       = 1,     --仅仅主攻
	ASSIST       = 2,     --仅仅助攻
	ASSOCC       = 3,     --主攻助攻

	--悬赏令
	XSL_ADD      = 1,     --加悬赏令
	XSL_DEL      = -1,    --减悬赏令

	--拒捕状态
	XSL_DO        = 1,     --拒捕前
	XSL_OVER      = -1,    --拒捕后

	--职务类型
	OFFICE_GW     = 1,     --1.國王
	OFFICE_ZYP    = 2,	   --2.正一品
	OFFICE_FYP    = 3,     --3.副一品

	--将军职位
	GENERAL_QIAN  = 1,     --前将军
	GENERAL_YOU   = 2,     --右将军
	GENERAL_ZUO   = 3,     --前将军
	GENERAL_HOU   = 4,     --后将军
	GENERAL_YI    = 5,     --翊将军

	--将军图腾
	GENERAL_PIC1  = 	   "qinglong",
	GENERAL_PIC2  =  	   "baihu",
	GENERAL_PIC3  =  	   "henghuang",
	GENERAL_PIC4  =  	   "qiling",
	GENERAL_PIC5  =  	   "xuanwu",

	--军令类型
	TOKEN_GYL     = 2,     --征召令
	TOKEN_SBL     = 3,     --神兵令
	TOKEN_QXL     = 4,     --奇袭令
	TOKEN_JXL     = 5,     --疾行令
	TOKEN_SDL     = 6,     --杀敌令
	TOKEN_FHL     = 7,     --复活令
	TOKEN_TCL     = 9,     --屠城令
	TOKEN_LJL     = 10,    --乱击令
	TOKEN_JZL     = 11,    --禁足令

	TOKEN_JGL     = 12,    --进攻令
	TOKEN_FYL     = 13,    --防御令
	TOKEN_BLL     = 14,    --堡垒令
	TOKEN_CFL     = 15,    --冲锋令

	--季节
	SEASON_NONE   = 0,     --无季节
	SEASON_SPRING = 1,     --神兵令
	SEASON_SUMMER = 2,     --奇袭令
	SEASON_AUTUMN = 3,     --疾行令
	SEASON_WINTER = 4,     --杀敌令

	--地图类型
	WLD_MINMAP    = 1,     --MINI地图
	WLD_MIDMAP    = 2,     --MID地图

	--Tip显示类型
	ShaDiLing     	= 1,     --杀敌令
	FuHuoLing1    	= 2,     --复活令(原)
	FuHuoLing2    	= 3,     --复活令(CD)
	QiXiLing1     	= 4,     --奇袭令(原)
	QiXiLing2     	= 5,     --奇袭令(CD)

	--Model状态
	MODEL_BORROW  	= 1,     --借出
	MODEL_RETURN  	= 2,     --归还
	MODEL_NONE    	= 3,     --无操作

	--英雄任务
	HERO_RED_TASK   = 1,     -- 红将
	HERO_GOLD_TASK  = 2,     -- 中号

	--护送战车任务状态
	HSZC_STATE_STT  = 1,     --开始
	HSZC_STATE_SUCC = 2,     --完成
	HSZC_STATE_FAIL = 3,     --失败

	--跨服远征
	KFYZ_STATE_TURN   = 0,   --轮次开始
	KFYZ_STATE_YYKS1  = 1,   --预约开始1   
	KFYZ_STATE_YYKS2  = 2,   --预约开始2
	KFYZ_STATE_YYJS   = 3,   --预约结束
	KFYZ_STATE_ZDKS   = 4,   --战斗开始
	KFYZ_STATE_BLJS   = 5,   --轮次结束
	KFYZ_STATE_SJJS   = 6,   --赛季结束
	--UIICON
	UIMAIN_ICON_HSZC  = 1000001,   --护送战车

	--结盟
	NATION_TASK_BGN   = 1,   -- 国家任务开始或者持续
	NATION_TASK_END   = 2,   -- 国家任务结束

	--军令配置
	TOKEN_NAME = {
		[1]  = "world_title_gyl",  
		[2]  = "world_title_gyl",
		[3]  = "world_title_sbl",  
	},

	--软引导解锁等级
	SOFE_LEVEL_1  = {
		[5] = true,
		[6] = true,
		[7] = true,
	}, 

	--部队友好提示
	TALK_INQUNE  = "world_talk_1",	   --战斗排队
	TALK_BEGIN   = "world_talk_2",     --战斗开始
	TALK_ATK     = "world_talk_3",     --战斗出击
	TALK_RETREAT = "world_talk_4",     --战斗退兵

	TASK_MZRQ_NUM= 6,

	VISION_PRICE = 40,		-- 幻影单价

	--军师号令状态
	JSHL_ATK      		= "ATTACK_ORDER",     --攻击
	JSHL_DEF      		= "DEFEND_ORDER",     --防御
	JSHL_RETREAT      	= "RETREAT_ORDER",    --攻击
	JSHL_CLUMP      	= "GATHER_ORDER",     --防御

	--世界震屏
	SHAKE_SCREEN_WEAK   = 1,
	SHAKE_SCREEN_MIDDLE = 2,
	SHAKE_SCREEN_STRONG = 3,

	--部队状态配置
	ARMY_STATE = {
		[11]  = {"world_unit_idle"  ,"common_touxiang_duiwu_bg"},   
		[12]  = {"world_unit_move"  ,"common_touxiang_duiwu_bg"},  
		[13]  = {"world_unit_battle","common_touxiang_duiwu_bg_2"},  
		[14]  = {"world_unit_fight" ,"common_touxiang_duiwu_bg_1"},  
		[15]  = {"world_unit_duel"  ,"common_touxiang_duiwu_bg_1"},  
		[16]  = {"world_ui_mubing"  ,"common_touxiang_duiwu_bg"},  
		[17]  = {"world_unit_wait"  ,"common_touxiang_duiwu_bg_2"},  
	}
}

--地图设计分辨率
WPix = {
	MAP_BIG_W    = 7790,
	MAP_BIG_H    = 5120,
	MAP_MID_W    = 1021,
	MAP_MID_H    = 670,
	MAP_SML_W    = 260,
	MAP_SML_H    = 170,
}

--地图设计分辨率转化比
WCoe = {
	MAP_BIG_MID  = cc.p(WPix.MAP_BIG_W/WPix.MAP_MID_W,WPix.MAP_BIG_H/WPix.MAP_MID_H),
	MAP_BIG_SML  = cc.p(WPix.MAP_BIG_W/WPix.MAP_SML_W,WPix.MAP_BIG_H/WPix.MAP_SML_H),
	MAP_MID_SML  = cc.p(WPix.MAP_MID_W/WPix.MAP_SML_W,WPix.MAP_MID_H/WPix.MAP_SML_H),
}

WHandPos = {
	[1] = cc.p(-120,37+30),
	[2] = cc.p(-120,-79+30),
	[3] = cc.p(-120,-195+30),
}

WForceArea = {
	[1] = 101,
	[2] = 201,
	[3] = 301,
	[4] = 1,
}

WTokenFunc = {
	[1] = {
		[WTag.TOKEN_GYL] = true,     
		[WTag.TOKEN_SBL] = true,     
	},

	[2] = {
		[WTag.TOKEN_QXL] = true,
		[WTag.TOKEN_JXL] = true,
		[WTag.TOKEN_SDL] = true,
		[WTag.TOKEN_FHL] = true,
		[WTag.TOKEN_LJL] = true,
		[WTag.TOKEN_TCL] = true,
		[WTag.TOKEN_JZL] = true,
		[WTag.TOKEN_JGL] = true,
		[WTag.TOKEN_FYL] = true,
		[WTag.TOKEN_BLL] = true,
		[WTag.TOKEN_CFL] = true,
	}
}

--世界buff
WBuffSign = {
	Flash1	= 1,--加速幻影
	Flash2 	= 2,--加速幻影
	Lessen	= 3--免伤光环
}
