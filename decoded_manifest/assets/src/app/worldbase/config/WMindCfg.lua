WMindCfg = {
	GongXun  	= 11,		--功勋
	SouCheng 	= 12,       --搜城
	TuoDong  	= 13,       --拖动
	GXBTX    	= 41,		--功勋宝箱提醒
	TuJin    	= 51,		--突进
}

WMindCfg.func = {
	[WMindCfg.GXBTX] = function ()
		return MainUI.GetFeatBtn()
	end,
}
	
WMindCfg.task = {
	[WMindCfg.GongXun]  	= {tp = 1,pos = cc.p(0,      0), dirc = "R", msg = "点击任务获取指引"},
	[WMindCfg.TuoDong]  	= {tp = 3,pos = cc.p(0,      0), dirc = "R"},
	[WMindCfg.GXBTX]    	= {tp = 1,pos = cc.p(0,     20),  dirc = "R", msg = "开启功勋宝箱可以提升等级"},
}
