local HeroUpQualAct = class("HeroUpQualAct")

function HeroUpQualAct:ctor(ui)
	self.champid = -1
	self.pos = nil
	self.pic_size = nil

	self.ui = ui
	self.panel_lx  = wolf.UnitUIMgr:GetUINode(self.ui, "panel_lx")
	self.hero_src  = wolf.UnitUIMgr:GetUINode(self.ui, "hero_src")
	self.hero_src_2= wolf.UnitUIMgr:GetUINode(self.ui, "hero_src_2")
	self.hero_desc = wolf.UnitUIMgr:GetUINode(self.ui, "hero_desc")
	self.img_shine = wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_shine")
	self.img_bomb  = wolf.UnitUIMgr:GetUINode(self.ui, "img_bomb")
	self.img_plist = wolf.UnitUIMgr:GetUINode(self.ui, "img_plist")
	self.img_line  = wolf.UnitUIMgr:GetUINode(self.ui, "img_line")

	self.orign_pos = self.hero_src:GetLocalPos()
	self.action_list = {}

	self.OFFX = 400

------------------------------------------------------------
	-- 动作参数
	self.param = {
		h_initscale = 3,   	-- 初始英雄缩放
		h_fadein  	= 0.1, 	-- 英雄淡入时间
		h_small_t 	= 0.1,  -- 英雄缩小时间
		h_small 	= 0.95, -- 英雄缩小比例
		h_big_t 	= 0.1,  -- 英雄放大时间
		h_shark     = 5,   -- 英雄上下抖动距离
		h_shark_t 	= 0.07,  -- 英雄上下抖动时间（单次向上/下）
		h_shark_cnt = 6,	-- 英雄上下抖动次数

		s_fadein 	= 0.2,  -- 转动光的淡入时间
		s_rotate_t  = 1.4,	-- 转动光的旋转时间
		s_rotate    = 560,	-- 转动光的旋转角度
		s_fadeout   = 0.2,	-- 转动光的淡出时间

		h2_big 		= 3,	-- 虚影英雄的放大比例
		h2_big_t	= 0.25,	-- 虚影英雄的放大时间
		h2_fadeout	= 0.3,	-- 虚影英雄的淡出时间

		h_move_d	= 0.4,	-- 英雄开始左移延迟时间
		h_move 		= 0.55,	-- 英雄左移时间

		lx_cnt		= 400,  		-- 粒子数量
		lx_radius	= 700,  		-- 粒子半径
		lx_inner	= 300,  		-- 内半径
		lx_time		= 0.2,			-- 粒子播放时间
		lx_dirc		= -1, 			-- 粒子方向（-1:外 1:内）
		lx_pic		= "trail036", 	-- 粒子图片
	}
------------------------------------------------------------

	self.ui:Hide()
	self.model, self.btn = Utils.AddModal(self.ui, 200)

	local function CloseView()
		-- PageMgr.CloseView()
	end
	self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, CloseView)
end

function HeroUpQualAct:Start(champid, callback)
	self.champid = champid
	self.callback = callback
    -- 设置不显示tips
    TipsMgr.SetTipsShowStatus(false)

    HeroMgr.heroTopCtrl:ShowCommonUIAuto()

	local pic = HeroConfig.GetName(champid)
--	local flipX = HeroConfig.GetFlipX(champid)
	self.pos = cc.pAdd(HeroConfig.GetPos(champid), cc.p(self.OFFX, 0))
	-- self.pic_size = UIPic.CreatePicMult(self.hero_src, PicType.hero, pic, self.pos, flipX, true)
	UICreature.Set("HeroUpQualAct", self.hero_src, false, self.champid, nil, true, cc.p(self.OFFX, 0), false)
	-- UIPic.CreatePicMult(self.hero_src_2, PicType.hero, pic, self.pos, flipX, true)
	UICreature.Set("HeroUpQualAct", self.hero_src_2, false, self.champid, nil, true, cc.p(self.OFFX, 0), false)
	self.hero_src_2:Hide()
	self:SetView()
	self.ui:Show()
	self:RunAction()
end

function HeroUpQualAct:Over()
	if self.model then
		Utils.RemoveModal(self.model, true)
		self.model = nil
	end
	for _, action in ipairs(self.action_list) do
		wolf.DoActionMgr:GetInstance():RemoveAction(action)
	end
	HeroMgr.heroTopCtrl:HideCommonUIAuto()
	
	self.hero_src:RunActionAP(wolf.DoPlaceTo:Create(cc.p(0, 0)))
	self.hero_src_2:RunActionAP(wolf.DoSpawn:Create(wolf.DoPlaceTo:Create(cc.p(0, 0)), wolf.DoScaleInTo:Create(1)))
	UIMeteor.Close()
	self.img_plist:Hide()
	self.ui:Hide()
	UIPic.ReleasePicMult()
	UICreature.Release("HeroUpQualAct")
end

function HeroUpQualAct:SetView()
	local scale = wolf.DoScaleInTo:Create(self.param.h_initscale)
	local alpha = wolf.DoAlpha:Create(0)
	self:RunActionAP(self.hero_src, wolf.DoSpawn:Create(scale, alpha))
	-- self:RunActionAP(self.img_shine, wolf.DoAlpha:Create(0))
	self:RunActionAP(self.hero_src_2, wolf.DoAlpha:Create(128))
	self.img_shine:SetLocalAlpha(0)
end

function HeroUpQualAct:RunActionAP(node, action)
	local act = node:RunActionAP(action)
	table.insert(self.action_list, act)
	local function ActionOver()
		table.removebyvalue(self.action_list, act)
	end
	act:AddEventLua(Evt.Evt_Core_DoAction_Over, ActionOver)
end

function HeroUpQualAct:RunAction()
	self:RunHeroAction()
	self:RunShineAction()
end

function HeroUpQualAct:RunHeroAction()
	local fadein = wolf.DoFadeIn:Create(self.param.h_fadein)
	--
	local small = wolf.DoScaleTo:Create(self.param.h_small_t, self.param.h_small)
	--
	local big = wolf.DoScaleTo:Create(self.param.h_big_t, 1)
	--
	local callback1 = wolf.DoCallFunc:Create(function()
		UIHelper.RunImageDB(self.img_line)	
	end)
	local sp = wolf.DoSpawn:Create(fadein, wolf.DoSequence:Create(init_s, small, callback1, big))
	local up = wolf.DoMoveBy:Create(self.param.h_shark_t, cc.p(0, self.param.h_shark))
	local sq = wolf.DoSequence:Create(up, up:Reverse())
	local shark = wolf.DoRepeat:Create(sq, self.param.h_shark_cnt)
	local callback2 = wolf.DoCallFunc:Create(function()
		self.img_shine:RunAction(wolf.DoFadeOut:Create(self.param.s_fadeout))
		self.img_plist:Show()
		self.img_line:Hide()
		local mp = cc.p(wolf.SystemData:GetScreenW()/2, wolf.SystemData:GetScreenH()/2)	
		UIMeteor.Show(self.panel_lx, mp, self.param.lx_cnt, self.param.lx_radius, self.param.lx_time, 0.8, 0.8, self.param.lx_dirc, self.param.lx_pic, self.param.lx_inner)
		UIHelper.RunImageDB(self.img_bomb, function()
			self.hero_src_2:Show()
			local h2_big = wolf.DoScaleTo:Create(self.param.h2_big_t, self.param.h2_big)
			local fadeout = wolf.DoFadeOut:Create(self.param.h2_fadeout)
			local spawn = wolf.DoSpawn:Create(h2_big, fadeout)
			local sq = wolf.DoSequence:Create(spawn, wolf.DoCallFunc:Create(UIMeteor.Close))
			self:RunActionAP(self.hero_src_2, sq)

			local delay = wolf.DoDelayTime:Create(self.param.h_move_d)
			local move_dest = wolf.DoMoveBy:Create(self.param.h_move, cc.p(-self.OFFX, 0))
			local easeout = wolf.DoEaseElasticOut:Create(move_dest)
			local callback3 = wolf.DoCallFunc:Create(function()
				PageMgr.CloseView()
				if self.callback then
					self.callback()
				end
			end)
			-- self.hero_src:RunActionAP(wolf.DoSequence:Create(delay, easeout, callback3))
			self:RunActionAP(self.hero_src, wolf.DoSequence:Create(delay, easeout, callback3))
		end)
	end)
	-- self.hero_src:RunActionAP(wolf.DoSequence:Create(sp, shark, callback2))
	self:RunActionAP(self.hero_src, wolf.DoSequence:Create(sp, shark, callback2))
end

function HeroUpQualAct:RunShineAction()
	local delay = wolf.DoDelayTime:Create(0)
	local fadein = wolf.DoFadeIn:Create(self.param.s_fadein)
	local rotate = wolf.DoRotateBy:Create(self.param.s_rotate_t, self.param.s_rotate)
	self.img_shine:RunAction(wolf.DoSequence:Create(delay, fadein, rotate))
end

return HeroUpQualAct