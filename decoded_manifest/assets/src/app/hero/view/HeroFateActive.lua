local HeroFateActive = class("HeroFateActive")
local randian = 10.65

local param = {
	-- init
	i_t_u_pos = cc.p(-510, -300),				-- 宿命激活文字（上）位置
	i_t_d_pos = cc.p(510, 300),					-- 宿命激活文字（下）位置
	
	i_h_pos = cc.p(800/math.tan(randian), 800),	-- 所有英雄位置

	--
	t_u_dis = cc.p(250, 250),			-- 上部文字移动偏移量
	t_d_dis = cc.p(-250, -250),			-- 下部文字移动偏移量
	t_u_t_1 = 0.2,						-- 上部文字移动时间
	t_d_t_1 = 0.2,						-- 下部文字移动时间
	t_u_t_2 = 0.05,						-- 上部文字移动回弹时间
	t_d_t_2 = 0.05,						-- 下部文字移动回弹时间

	--
	heros_delay = 0.05,					-- 英雄移动延迟时间
	h_delay_dis = 0.25,					-- 英雄间移动间隔时间
	h_two_delay = 0.05,					-- 同一英雄两次移动延迟时间
	h_m_t_0 = 0.1,						-- 英雄第一次移动时间
	h_m_t_1 = 0.05,						-- 英雄第二次移动时间
	h_m_t_2 = 0.24,						-- 英雄每次回弹时间
	h_m_t_3 = 0.20,
	h_m_t_4 = 0.16,
	h_m_t_5 = 0.012,
	h_m_t_6 = 0.08,
	h_m_t_7 = 0.04,
	h_m_p_0 = cc.p(-1600/math.tan(randian), -1600),			-- 英雄第一次移动偏移量
	h_m_p_1 = cc.p(-800/math.tan(randian), -800),			-- 英雄第二次移动偏移量
	h_pos_shark = {						-- 英雄每次回弹的偏移量（以英雄最终位置作为参考点）
		cc.p(-30/math.tan(randian), -30),
		cc.p(25/math.tan(randian), 25),
		cc.p(-20/math.tan(randian), -20),
		cc.p(15/math.tan(randian), 15),
		cc.p(-10/math.tan(randian), -10),
		cc.p(5/math.tan(randian), 5),
		cc.p(0, 0),
	},

	--
	i_f_n_bg_s = 0.5,							-- 宿命名字缩放
	i_f_n_bg_a = 128,							-- 宿命名字透明度
	i_f_n_bg_pos = cc.p(-700, 236*0.5*0.5),		-- 宿命名字位置（y轴不需要改）
	text_delay = 1,					-- 宿命名字延迟动画时间
	t_m_t = 0.2,						-- 宿命名字动画时间
	t_s_t_2 = 0.3,						-- 宿命名字背景放大至消失动画时间
	t_s_2 = 3,							-- 宿命名字背景缩放比例

	--
	word_s_t = 0.05,						-- 文字放大特效时间
	word_s   = 2,						-- 文字放大特效比例
}

function HeroFateActive:ctor(ui)
	self.ui = ui
	self.index = 1
	self.fateDef = nil
	self.modal = nil
	self.callback = nil

	self.OFFSET = {
		["5-1"] = cc.p(11, -113),
		["5-2"] = cc.p(-14, -60),
		["5-3"] = cc.p(0, 0),
		["5-4"] = cc.p(7, 49),
		["5-5"] = cc.p(-15, 101),

		["4-1"] = cc.p(-4, -105),
		["4-2"] = cc.p(5, -63),
		["4-3"] = cc.p(15, 0),
		["4-4"] = cc.p(21, 55),

		["3-1"] = cc.p(-4, -95),
		["3-2"] = cc.p(7, -47),
		["3-3"] = cc.p(13, 10),

		["2-1"] = cc.p(4, -68),
		["2-2"] = cc.p(1, -29),

		["1-1"] = cc.p(0, 0),
	}
	self.tHeros = {}
	self.mask		 = wolf.UnitUIMgr:GetUINode(self.ui, "mask")
	self.panel_heros = wolf.UnitUIMgr:GetUINode(self.ui, "panel_heros")
	self.lbl_name 	 = wolf.UnitUIMgr:GetUINode(self.ui, "img_tx_bg/lbl_name")
	self.rich_attr 	 = wolf.UnitUIMgr:GetUINode(self.ui, "img_tx_bg/rich_attr")
	self.btn_close 	 = wolf.UnitUIMgr:GetUINode(self.ui, "btn_close")
	self.img_tx_bg 	 = wolf.UnitUIMgr:GetUINode(self.ui, "img_tx_bg")
	self.panel_text_u= wolf.UnitUIMgr:GetUINode(self.ui, "panel_text_u")
	self.panel_text_d= wolf.UnitUIMgr:GetUINode(self.ui, "panel_text_d")
	self.img_pt		 = wolf.UnitUIMgr:GetUINode(self.ui, "img_pt")
	self.img_tx_bg2  = wolf.UnitUIMgr:GetUINode(self.ui, "img_tx_bg2")

	self.OriginPos = {}
	if HighWolfVer("1.0.12") then
		for i = 1, 5 do
	        local clip = wolf.UnitUIMgr:GetUINode(self.panel_heros, string.format("bg%d/clip", i))
	        clip:SetClipStrData("9,0,285,0,425,750,140,750")
	        --
			local pos = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg" .. i):GetLocalPos()
			table.insert(self.OriginPos, pos)
		end
	end
	self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		PageMgr.CloseView()
	end)
end

function HeroFateActive:Start(hero_vid, index, callback)
	self.hero_vid = hero_vid
	self.index = index
	self.callback = callback

	if HeroMgr.TEST then
		local same_n = true
		local hero_n =  "guanyinping"
		self.fateDef = {
			activate = 1,
			id = 0,
			link_type = 1,
			name = "",
			attr = {},
			links = {
				{pic = same_n and hero_n or "daqiao", name = "", has = true, champId = HeroConfig.GetHeroInfoByName(same_n and hero_n or "daqiao")},
				{pic = same_n and hero_n or "zhurong", name = "", has = true, champId = HeroConfig.GetHeroInfoByName(same_n and hero_n or "zhurong")},
				{pic = same_n and hero_n or "lvlingqi", name = "", has = true, champId = HeroConfig.GetHeroInfoByName(same_n and hero_n or "lvlingqi")},
				{pic = same_n and hero_n or "huangyueying", name = "", has = true, champId = HeroConfig.GetHeroInfoByName(same_n and hero_n or "huangyueying")},
				{pic = same_n and hero_n or "xiaoqiao", name = "", has = true, champId = HeroConfig.GetHeroInfoByName(same_n and hero_n or "xiaoqiao")},
			},
		}
	else
		self.hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(self.hero_vid)
		self.fateDef = HeroMgr.heroFateCtrl:GetFateByVid(self.hero_vid, self.index)
	end
	local hero_name = self.hero_def and self.hero_def.name or ""
	local hero_quality = self.hero_def and self.hero_def.quality or 1

	self.lbl_name:SetTextStr(self.fateDef.name)
	local html_str = Utils.GenerateHtmlStr({hero_name, "new_"..Utils.GetQuality(hero_quality).."2", 32})
	local attr_str = ""
	for i = 1, #self.fateDef.attr do
		local promote_str = string.format(Utils.GetString("hero_fate_promote"), self.fateDef.attr[i]:GetNameString())
		local num_str = self.fateDef.attr[i]:GetValueString() .. " "
		attr_str = attr_str .. Utils.GenerateHtmlStr({promote_str, "new_touxiang_caozuo", 32}, {num_str, "new_zhandou_3", 32})
	end
	html_str = html_str .. attr_str
	self.rich_attr:SetTextStr(html_str)
	local links_cnt = #self.fateDef.links
	for i = 1, 5 do
		local bg = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..i)
		local hero = wolf.UnitUIMgr:GetUINode(self.panel_heros, string.format("bg%d/clip/hero", i))
		bg:SetVisible(i<=links_cnt)
		if i <= links_cnt then
			table.insert(self.tHeros, bg)
			local linkDef = self.fateDef.links[i]
			local file = "Data/Art/Creature/hero/" .. linkDef.pic .. ".CreaExport/" .. linkDef.pic .. "_character_data.creature_pack"
			local creatureExist = cc.FileUtils:getInstance():isFileExist(file)
			local pos = cc.pAdd(HeroConfig.GetPos(linkDef.champId, HeroConfig.TARGET.HEROFATE), self.OFFSET[links_cnt.."-"..i])
			if not creatureExist then
				UIPic.CreatePicMult(hero, PicType.card, linkDef.pic, pos, HeroConfig.GetFlipX(linkDef.champId, HeroConfig.TARGET.HEROFATE))
			else
				pos = cc.pAdd(pos, cc.p(0, 158))
				UICreature.Set("HeroFateActive", hero, false, linkDef.champId, HeroConfig.TARGET.Card, true, pos, false)
			end
		end
	end
	self:_SetAlignmentH()

	self:_InitFateAction()
	self:_SetFateAction()

	self.modal = Utils.AddModal(self.ui, 200)
	self.ui:Show()
end

function HeroFateActive:Over()
	local tPosX = {-121, 169, 459, 749, 1039}
	for i = 1, 5 do
		wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg" .. i):SetLocalPos(cc.p(tPosX[i], 0))
	end
	if self.callback then
		self.callback()
	end
	self.mask:Hide()
	self.ui:Hide()
	UIPic.ReleasePicMult()
	UICreature.Release("HeroFateActive")
    Utils.RemoveModal(self.modal, true)
	self.modal = nil
end

function HeroFateActive:_SetAlignmentH()
	if 5 == #self.tHeros then return end -- 不需要排序
	local disx = 290
	local w_item = 444
	local w_max = 1334
	local w_total = w_item*(#self.tHeros)-(w_item-disx)*(#self.tHeros-1)
	local s_posx = (w_max - w_total)/2
	for i, v in ipairs(self.tHeros) do
		local posx = s_posx + disx*(i-1)
		v:SetLocalPos(cc.p(posx, 0))
	end
end

function HeroFateActive:_InitFateAction()
	self.panel_text_u:SetLocalDeltaPos(param.i_t_u_pos)
	self.panel_text_d:SetLocalDeltaPos(param.i_t_d_pos)
	self.img_pt:SetLocalDeltaPos(param.i_t_u_pos)
	self.img_tx_bg:SetLocalScale(param.i_f_n_bg_s)
	self.img_tx_bg:SetLocalAlpha(param.i_f_n_bg_a)
	self.img_tx_bg:SetLocalDeltaPos(param.i_f_n_bg_pos)
	self.img_tx_bg:Hide()
	self.img_tx_bg2:SetLocalAlpha(255)
	self.img_tx_bg2:SetLocalDeltaPos(cc.p(0, (self.img_tx_bg2:GetLocalScale().y-1)*236/2))
	self.img_tx_bg2:SetLocalScale(1)
	self.img_tx_bg2:Hide()
	for i = 1, #self.fateDef.links do
		wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..i):SetLocalDeltaPos(param.i_h_pos)
	end
end

function HeroFateActive:_SetFateAction()
	self.mask:Show()
	local function Move(node, duration1, duration2, pos, dis, callback)
		local move1 = wolf.DoMoveBy:Create(duration1, cc.pAdd(pos, dis))
		local move2 = wolf.DoMoveBy:Create(duration2, cc.pMul(dis, -1))
		local callback = wolf.DoCallFunc:Create(function()
			if callback then
				callback()
			end
		end)
		local sq = wolf.DoSequence:Create(move1, move2, callback)
		node:RunAction(sq)
	end
	Move(self.panel_text_u, param.t_u_t_1, param.t_u_t_2, cc.pMul(param.i_t_u_pos, -1), param.t_u_dis, function()
		UIHelper.TextNodeScale("hero_fate_active", cc.p(583, 47), "new_special1", 70, param.word_s_t, param.word_s, wolf.UnitUIMgr:GetUINode(self.panel_text_u, "txt_bg"))
	end)
	Move(self.panel_text_d, param.t_d_t_1, param.t_d_t_2, cc.pMul(param.i_t_d_pos, -1), param.t_d_dis, function()
		UIHelper.TextNodeScale("hero_fate_active", cc.p(129, 18), "new_special1", 70, param.word_s_t, param.word_s, wolf.UnitUIMgr:GetUINode(self.panel_text_d, "txt_bg"))
	end)
	Move(self.img_pt, param.t_u_t_1, param.t_u_t_2, cc.pMul(param.i_t_u_pos, -1), param.t_u_dis)
	self:_SetHerosAction()
	self:_SetTxtAction()
end

function HeroFateActive:_SetTxtAction()
	local delay = wolf.DoDelayTime:Create(param.text_delay)
	local show = wolf.DoShow:Create()
	local move = wolf.DoMoveBy:Create(param.t_m_t, cc.pMul(param.i_f_n_bg_pos, -1))
	local scale = wolf.DoScaleTo:Create(param.t_m_t, 1)
	local fadein = wolf.DoFadeIn:Create(param.t_m_t)
	local callfunc = wolf.DoCallFunc:Create(function()
		local img_shine = wolf.UnitUIMgr:GetUINode(self.img_tx_bg, "img_shine")
		UIHelper.RunImageDB(img_shine)
		self.img_tx_bg2:Show()
		local scale = wolf.DoScaleTo:Create(param.t_s_t_2, param.t_s_2)
		local move = wolf.DoMoveBy:Create(param.t_s_t_2, cc.p(0, -(236*param.t_s_2-236)/2))
		local fadeout = wolf.DoFadeOut:Create(param.t_s_t_2)
		local sp = wolf.DoSpawn:Create(scale, move, fadeout)
		local callfunc2 = wolf.DoCallFunc:Create(function() self.mask:Hide() end)
		self.img_tx_bg2:RunAction(wolf.DoSequence:Create(sp, callfunc2))
	end)
	local sp = wolf.DoSpawn:Create(move, scale, fadein)
	local sq = wolf.DoSequence:Create(delay, show, sp, callfunc)
	self.img_tx_bg:RunAction(sq)
end

function HeroFateActive:_SetHerosAction()
	local cnt = #self.fateDef.links
	local mid = math.floor(cnt/2) + 1
	local idx = 1
	local node = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..mid)
	self:_SetHeroAction(node, 0*param.h_delay_dis+param.heros_delay, param.h_m_t_0, param.h_m_p_0, function()
		node:SetLocalDeltaPos(cc.pMul(param.h_m_p_0, -1))
		self:_SetHeroAction2(node, param.h_two_delay, param.h_m_t_1, param.h_m_p_1)
	end)
	for i = 1, mid do
		local pre = mid - i
		local nxt = mid + i
		if pre > 0 then
			local node = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..pre)
			self:_SetHeroAction(node, i*param.h_delay_dis+param.heros_delay, param.h_m_t_0, param.h_m_p_0, function()
				node:SetLocalDeltaPos(cc.pMul(param.h_m_p_0, -1))
				self:_SetHeroAction2(node, param.h_two_delay, param.h_m_t_1, param.h_m_p_1)
			end)			
		end
		if nxt <= #self.fateDef.links then
			local node = wolf.UnitUIMgr:GetUINode(self.panel_heros, "bg"..nxt)
			self:_SetHeroAction(node, i*param.h_delay_dis+param.heros_delay, param.h_m_t_0, param.h_m_p_0, function()
				node:SetLocalDeltaPos(cc.pMul(param.h_m_p_0, -1))
				self:_SetHeroAction2(node, param.h_two_delay, param.h_m_t_1, param.h_m_p_1)
			end)
		end
	end
end

function HeroFateActive:_SetHeroAction(node, delay, duration, pos, callback)
	local delay = wolf.DoDelayTime:Create(delay)
	local down = wolf.DoMoveBy:Create(duration, pos)
	local callfunc = wolf.DoCallFunc:Create(function()
		if callback then
			callback()
		end
	end)
	local sq = wolf.DoSequence:Create(delay, down, callfunc)
	node:RunAction(sq)
end

function HeroFateActive:_SetHeroAction2(node, delay, duration, pos, callback)
	local delay = wolf.DoDelayTime:Create(delay)
	local down1 = wolf.DoMoveBy:Create(duration, cc.pAdd(pos, self:_TableCPPAdd(param.h_pos_shark, 1)))
	local up1 = wolf.DoMoveBy:Create(param.h_m_t_2, self:_TableCPPAdd(param.h_pos_shark, 2))
	local down2 = wolf.DoMoveBy:Create(param.h_m_t_3, self:_TableCPPAdd(param.h_pos_shark, 3))
	local up2 = wolf.DoMoveBy:Create(param.h_m_t_4, self:_TableCPPAdd(param.h_pos_shark, 4))
	local down3 = wolf.DoMoveBy:Create(param.h_m_t_5, self:_TableCPPAdd(param.h_pos_shark, 5))
	local up3 = wolf.DoMoveBy:Create(param.h_m_t_6, self:_TableCPPAdd(param.h_pos_shark, 6))
	local down4 = wolf.DoMoveBy:Create(param.h_m_t_7, self:_TableCPPAdd(param.h_pos_shark, 7))
	local callfunc = wolf.DoCallFunc:Create(function()
		if callback then
			callback()
		end
	end)
	local sq = wolf.DoSequence:Create(delay, down1, up1, down2, up2, down3, up3, down4, callfunc)
	node:RunAction(sq)
end

function HeroFateActive:_TableCPPAdd(_t, idx)
	local ccp = cc.p(0, 0)
	if _t[idx-1] and _t[idx] then
		return cc.pSub(_t[idx], _t[idx-1])
	elseif _t[idx] then
		return cc.pSub(_t[idx], ccp)
	else
		return ccp
	end
end

return HeroFateActive