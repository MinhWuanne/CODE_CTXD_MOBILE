TipsMgr = TipsMgr or {}

function TipsMgr.Init()
    print('TipsMgr.Init')
    --
    TipsMgr.Layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/message_tips.layout", true)
    wolf.UnitUIMgr:GetInstance():SetUILevel(TipsMgr.Layout, 3)
    --
    TipsMgr.TIPS_ROOT = wolf.UnitUIMgr:GetUINode(TipsMgr.Layout, "tips_root")
    TipsMgr.MSG_ROOT = wolf.UnitUIMgr:GetUINode(TipsMgr.Layout, "message_root")

	--
	EventMgr.AddListener(Evt.Evt_Scene_Show, TipsMgr.OnSceneShow)

	TipsMgr.TreasureTip = nil
end

function TipsMgr.Free()
    print('TipsMgr.Free')
    --
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/message_tips.layout")
    TipsMgr.TIPS_ROOT = nil
    TipsMgr.MSG_ROOT = nil
    TipsMgr.Layout = nil
    --
	EventMgr.RemoveListener(Evt.Evt_Scene_Show, TipsMgr.OnSceneShow)
	
	if nil ~= TipsMgr.TreasureTip then
		TipsMgr.TreasureTip:Free()
		TipsMgr.TreasureTip = nil
	end
end

---------------------------------------------------------------------------

--[[ 格式
{
	title = "",   	-- title，如强化成功等
	sub_title = "", -- 如：提升6级等
	fightPower = 0,
	fp_add = 0,   	-- 战力增量
	attrs = {		-- 属性变化
		att = 0,
		def = 0,
		maxHp = 0,
		...
	},
	prefix_attr = "", -- 每条属性前缀

	--
	onlyfp = false, -- 只显示战力
	TipsType = 1,   -- 飘字类型（1：普通  2：大师、连锁达成等）

	-- 
	attr_pos = "",  -- 字符串，messageInfo中的节点名称("hero_attr_pt"/"attr_mid_pt")
	fp_pos  = "",   -- 字符串，messageInfo中的节点名称("hero_attr_fp_pt"/"fp_mid_pt")
	sp_disapear = false, -- 属性是否播特定动画
	sp_target_pos = cc.p(0, 0), -- 属性目标世界坐标
	callback = function() end,
}
]]

local tips_list = {}
TipsMgr.canShowTips = true
TipsMgr.isRun = false
TipsMgr.tipsInfo = nil
function TipsMgr.AddTips(t)
	t = t or {}
	-- 清除普通类型的tips
	if t.TipsType == 2 then
		-- for k, v in ipairs(tips_list) do
		-- 	if v.TipsType ~= 2 then
		-- 		tips_list[k] = nil
		-- 	end
		-- end
		for i = #tips_list, 1, -1 do
			local info = tips_list[i]
			if 2 ~= info.TipsType then
				table.remove(tips_list, i)
			end
		end
	end
	table.insert(tips_list, t)
	TipsMgr.ShowTips()
end

function TipsMgr.SetTipsShowStatus(status)
	TipsMgr.canShowTips = status
	if TipsMgr.canShowTips then
		TipsMgr.ShowTips()
	end
end

function TipsMgr.GetTipsShowStatus()
	return TipsMgr.canShowTips
end

------------------------------local stl-------------------------------

local action_param = {
	title_move_time 	= 0.05,  -- 强化成功文字飞入时间
	title_move_dis 		= 500,   -- 强化成功文字飞入距离
	title_scale_time 	= 0.35, -- 强化成功文字缩放时间
	item_scale_time 	= 0.05,  -- 属性条目缩放时间
	item_dis_delay		= 0.05,  -- 每个属性条目直接时间间隔
	fp_scale_big    	= 4,    -- 战力初始放大比例
	fp_scale_small  	= 0.8,    -- 战力动画缩放比例
	fp_scale_small_time = 0.08,    -- 战力动画缩放时间
	fp_scale_orig_time  = 0.05,  -- 战力文字scale=1需要时间
	title2items_delay   = 0,   -- 标题动作完后多长时间做属性动作
	items2dispear_delay   =0,     -- 属性动作完后多长时间消失
	d2c_delay           = 0.8,      -- 属性消失多长时间回调（即属性消失于战力消失时间间隔, 与fp_delay_act关系密切）

	fp_delay_act        = 0.8,   --迟多长时间播放
	fp_add_move_time  	= 0.8,  -- 战力增加移动时间
	fp_add_move_dis  	= 30,    -- 战力增加移动距离
	fp_dis_delay 		= 0,   -- 站里增加与总战力时间间隔

	attrs_delay 		= 0.8,   -- 飘字停留时间

	title_dispear_time  = 0.15,    -- 强化成功文字消失时间
	title_dispear_dis  	= 35,    -- 强化成功文字消失距离
	item_dispear_time  	= 0.05,    -- 属性条目消失时间
	item_dispear_time_dis= 0.05,    -- 属性条目间隔时间
	item_dispear_dis  	= 15,    -- 属性条目消失距离
	fp_dispear_time_dis = 1,   -- 战力间隔多长时间消失
	fp_dispear_time     = 0.15,   -- 战力消失时间
}

local function GetPosByKey(pos_key, tag)
	if "attribute" == tag then
		pos_key = pos_key or "hero_attr_pt"
		local node = wolf.UnitUIMgr:GetUINode(TipsMgr.TIPS_ROOT, pos_key)
		return node:GetLocalPos()
	elseif "fightPower" == tag then
		pos_key = pos_key or "hero_attr_fp_pt"
		local node = wolf.UnitUIMgr:GetUINode(TipsMgr.TIPS_ROOT, pos_key)
		return node:GetLocalPos()
	end
end

local function ArrayItems(tObj, offX, offY, disX, disY)
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template", true)
    local max_w = 0
    local total_h = offY
    for i = #tObj, 1, -1 do
    	local obj = tObj[i]
    	local size = obj:GetSize()
    	if max_w < size.x then
    		max_w = size.x
    	end
    	local x = offX
    	local y = total_h
    	total_h = total_h + disY + size.y
    	obj:SetLocalPos(cc.p(x, y))
        panel:AddChild(obj)
    end
    UIHelper.SetUISize(panel, max_w, total_h-disY)
    return panel
end
------------------
--@ 播放tips动作

-- scale: 目标缩放比例
-- durtion: 缩放时间
-- delay1: 延迟多少时间播放缩放动作
-- delay2: 延迟多少时间调用回调
local function CenterScaleTo(target, scale, durtion, delay1, delay2, pos, callback)
    if not target then
        return
    end
    local time1 = wolf.DoDelayTime:Create(delay1)
    local scale = wolf.DoScaleTo:Create(durtion, scale)
    local move = wolf.DoMoveBy:Create(durtion, pos)
    local spawn = wolf.DoSpawn:Create(scale, move)
    local time2 = wolf.DoDelayTime:Create(delay2)
    local callfunc = wolf.DoCallFunc:Create(function()
    	if callback then callback() end
    end)
    local sq = wolf.DoSequence:Create(time1, spawn, time2, callfunc)
    target:RunAction(sq)
end
--@ 初始化动作
local function InitTips()
	local attrNode = TipsMgr.TIPS_ROOT:GetChildByName("ATTR_NODE")
	local fpNode = TipsMgr.TIPS_ROOT:GetChildByName("FIGHTPOWER_NODE")
	if attrNode then
		for i = 0, attrNode:GetChildNum()-1 do
			local child = attrNode:GetChildAt(i)
			if "TITLE_NODE" == child:GetNodeName() then
				child:SetLocalDeltaPos(cc.p(action_param.title_move_dis, 0))
				local title_bg = wolf.UnitUIMgr:GetUINode(child, "title_bg")
				title_bg:SetLocalScale(cc.p(1, 0))
			else
				child:SetLocalScale(cc.p(1, 0))
			end
		end
	end
	if fpNode then
		fpNode:SetLocalAlpha(0)
		fpNode:SetLocalScale(action_param.fp_scale_big)
	end
end
--@ 移动后消失
local function MoveAFadeOut(node, durtion, delay1, delay2, pos, callback, idx)
	local time1 = wolf.DoDelayTime:Create(delay1)
	local move = wolf.DoMoveBy:Create(durtion, pos)
	local fadeout = wolf.DoFadeOut:Create(durtion)
	local time2 = wolf.DoDelayTime:Create(delay2)
	local callfunc = wolf.DoCallFunc:Create(function()
		if callback then callback() end
	end)
	node:RunAction(wolf.DoSequence:Create(time1, wolf.DoSpawn:Create(move, fadeout), time2, callfunc))
end
--@ 属性消失条目动作
local function AttrItemsDisapearAction(callfunc)
	if TipsMgr.ActList["attr"] then
		for k, v in ipairs(TipsMgr.ActList["attr"]) do
			MoveAFadeOut(v,
				action_param.item_dispear_time,
				action_param.item_dispear_time+action_param.attrs_delay+(k-1)*action_param.item_dispear_time_dis,
				action_param.d2c_delay,
				cc.p(0, action_param.item_dispear_dis),
				function()
					if k == #TipsMgr.ActList["attr"] then
						if callfunc then callfunc() end
						local attr_node = TipsMgr.TIPS_ROOT:GetChildByName("ATTR_NODE")
						if attr_node then
							attr_node:UnActive()
						end
						TipsMgr.ActList["attr"] = {}
		            	TipsMgr.hasAttrAction = false
						TipsMgr.isRun = false
						TipsMgr.ShowTips()
					end
					v:UnActive()
				end)
		end
	end
end
--@ 标题消失条目动作
local function TitleDisapearAction()
	if TipsMgr.ActList["title"] then
		for k, v in ipairs(TipsMgr.ActList["title"]) do		
			MoveAFadeOut(v,
				action_param.title_dispear_time,
				action_param.attrs_delay,
				0,
				cc.p(0, action_param.title_dispear_dis),
				function()
					v:UnActive()
					TipsMgr.ActList["title"] = {}
				end)			
		end
	end
end

local function AttrSpDispearAction(wPos, callfunc)
	local attrNode = TipsMgr.TIPS_ROOT:GetChildByName("ATTR_NODE")
	local size = attrNode:GetSize()
	local lPos = TipsMgr.TIPS_ROOT:PosWorld2Local(cc.p(wPos.x*wolf.SystemData:GetScaleX(), wPos.y*wolf.SystemData:GetScaleY()))
	local delay = wolf.DoDelayTime:Create(1.2)
	local move = wolf.DoMoveTo:Create(0.4, lPos)
	local callback = wolf.DoCallFunc:Create(callfunc)
	CenterScaleTo(attrNode, 0, 0.4, 1.2, 0, cc.p(0, -size.y/2))
	attrNode:RunAction(wolf.DoSequence:Create(delay, move, callback))
end

local function DispearAttr()
	local callfunc = TipsMgr.tipsInfo.callback
	if type(TipsMgr.tipsInfo.sp_disapear) == "function" then
		TipsMgr.tipsInfo.sp_disapear = TipsMgr.tipsInfo.sp_disapear()
	end
	if not TipsMgr.tipsInfo.sp_disapear then
		TitleDisapearAction()
		AttrItemsDisapearAction(callfunc)
	else
		local wPos = TipsMgr.tipsInfo.sp_target_pos
		AttrSpDispearAction(wPos, callfunc)
	end
end

--@ 每条属性显示条目
local function AttrItemsAction()
	local _tAttr = TipsMgr.ActList["attr"]
	if 0 == #_tAttr then
		DispearAttr()
	else
		for k, obj in ipairs(_tAttr) do
			obj:SetLocalScale(cc.p(1, 0))
			local size = obj:GetSize()
			CenterScaleTo(obj, 1, 
				action_param.item_scale_time,
				(k-1)*action_param.item_dis_delay,
				action_param.items2dispear_delay,
				cc.p(0, -size.y/2), 
				function()
					if k == #_tAttr then
						DispearAttr()
					end
				end)
		end
	end
end
--@ 标题显示动作
local function TitleAction()
	local _tTitle = TipsMgr.ActList["title"]
	for _, title_obj in ipairs(_tTitle) do
		if title_obj then
			local title_bg = wolf.UnitUIMgr:GetUINode(title_obj, "title_bg")
			local img_shine = wolf.UnitUIMgr:GetUINode(title_obj, "img_shine")
			local size = title_obj:GetSize()
			title_obj:RunAction(wolf.DoMoveBy:Create(action_param.title_move_time, cc.p(-action_param.title_move_dis, -size.y/2+15)))
			CenterScaleTo(title_bg, 1, action_param.title_scale_time, 0, action_param.title2items_delay, cc.p(0, 0), AttrItemsAction)
			UIHelper.RunImageDB(img_shine)
		end
	end
end
--@ 战力消失动作
local function RunFpDispearAction()
	local fp_obj = TipsMgr.TIPS_ROOT:GetChildByName("FIGHTPOWER_NODE")
	if fp_obj then
		fp_obj:RunAction(wolf.DoSequence:Create(
			wolf.DoDelayTime:Create(action_param.fp_dispear_time_dis),
			wolf.DoFadeOut:Create(action_param.fp_dispear_time),
			wolf.DoCallFunc:Create(function()
				fp_obj:UnActive()
			end)
		))
	end
end
--@ 战力显示动作
local function RunChnFpAction(immediately)
	local fp_obj = TipsMgr.TIPS_ROOT:GetChildByName("FIGHTPOWER_NODE")
	if fp_obj then
		local panel_add = wolf.UnitUIMgr:GetUINode(fp_obj, "panel_add")
		local delay = immediately and 0 or action_param.fp_delay_act
		local time = wolf.DoDelayTime:Create(delay)
		local callback1 = wolf.DoCallFunc:Create(function()
    		AudioMgr.PlaySound(AudioMgr.UISound.FightPower_promote)
		end)
		local small = wolf.DoScaleTo:Create(action_param.fp_scale_small_time, action_param.fp_scale_small)
		local fadein = wolf.DoFadeIn:Create(action_param.fp_scale_small_time)
		local sp = wolf.DoSpawn:Create(small, fadein)
		local big = wolf.DoScaleTo:Create(action_param.fp_scale_orig_time, 1)
		local delay_t = wolf.DoDelayTime:Create(action_param.fp_dis_delay)
		local callback = wolf.DoCallFunc:Create(function()
			panel_add:RunAction(
				wolf.DoSequence:Create(
					wolf.DoMoveBy:Create(action_param.fp_add_move_time, cc.p(0, action_param.fp_add_move_dis)),
					wolf.DoCallFunc:Create(RunFpDispearAction))) end)
		local sq = wolf.DoSequence:Create(time, callback1, sp, big, delay_t, callback)
		fp_obj:RunAction(sq)
	end
end
--@ 属性（包括标题）动作
local function RunChnAttrAction()
	local attrNode = TipsMgr.TIPS_ROOT:GetChildByName("ATTR_NODE")
	if attrNode then
		--
		local title_obj = attrNode:GetChildByName("TITLE_NODE")
		if title_obj then
			TitleAction()
		else
			AttrItemsAction()
		end
	end
end

local function RunTipsAction()
	InitTips()
	local onlyfp = TipsMgr.tipsInfo.onlyfp
	local callback = TipsMgr.tipsInfo.callback
	if not onlyfp then
		RunChnAttrAction()
		RunChnFpAction(false, callback)
	else
		RunChnFpAction(true, callback)
	end
end

------------------
--@ 创建结点
-- 创建大标题
local function CreateChnTitleNode(title)
	local title_o = wolf.UnitUIMgr:CreateUITemplate("panel_condition_achive")
	local lbl_title = wolf.UnitUIMgr:GetUINode(title_o, "title_bg/lbl_title")
	lbl_title:SetTextStr(title)
	return title_o
end
-- 创建小标题
local function CreateChnSubTitleNode(sub_title)
	local sub_t_o = wolf.UnitUIMgr:CreateUITemplate("panel_attr_change")
	local rich_attr = wolf.UnitUIMgr:GetUINode(sub_t_o, "img_attr/rich_attr")
	rich_attr:SetTextStr(sub_title)
	return sub_t_o
end
-- 创建属性条
local function CreateChnAttrNode(html_str)
	local attr_o = wolf.UnitUIMgr:CreateUITemplate("panel_attr_change")
	local rich_attr = wolf.UnitUIMgr:GetUINode(attr_o, "img_attr/rich_attr")
	rich_attr:SetTextStr(html_str)
	return attr_o
end
-- 创建战力
local function CreateChnFpNode(fightPower, fp_add)
	local fp_obj 	= wolf.UnitUIMgr:CreateUITemplate("panel_fightpower_add")
	local img_fp 	= wolf.UnitUIMgr:GetUINode(fp_obj, "img_fp")
	local panel_add = wolf.UnitUIMgr:GetUINode(fp_obj, "panel_add")
	local lbl_fp 	= wolf.UnitUIMgr:GetUINode(img_fp, "lbl_fp")
	local lbl_add 	= wolf.UnitUIMgr:GetUINode(panel_add, "lbl_add")
	lbl_fp:SetTextStr(string.format(Utils.GetString("player_fight_power_total"), Utils.NumberFormat(fightPower)))
	lbl_add:SetTextStr("+" .. math.floor(fp_add))
	return fp_obj
end

--------------------
--@ 获得属性变化对象（包含标题、小标题）
--@ 需要做动作的对象
TipsMgr.ActList = {["title"] = {}, ["attr"] = {}}
local function GetTipsAttrNode()
	local title = TipsMgr.tipsInfo.title or ""
	local sub_title = TipsMgr.tipsInfo.sub_title or ""
	local attrs = TipsMgr.tipsInfo.attrs or {}
	local attr_pos = TipsMgr.tipsInfo.attr_pos
	local prefix_attr = TipsMgr.tipsInfo.prefix_attr or ""
	--
	local objList = {}
	if title and "" ~= title then
		local title_o = CreateChnTitleNode(title)
		title_o:SetNodeName("TITLE_NODE")
		table.insert(objList, title_o)
		table.insert(TipsMgr.ActList["title"], title_o)
	end
	if sub_title and "" ~= sub_title then
		local sub_t_o = CreateChnAttrNode(sub_title)
		sub_t_o:SetNodeName("SUBTITLE_NODE")
		table.insert(objList, sub_t_o)
		table.insert(TipsMgr.ActList["attr"], sub_t_o)
	end

	local keys = {}
	for k,v in pairs(attrs) do
		keys[#keys + 1] = k
	end
	local dic_sort = function ( t1,t2 )
        return t1 < t2
    end
    table.sort( keys,  dic_sort)

	for idx, key in ipairs(keys) do
		local value = attrs[key]
		if (type(value) == "string" and "" ~= value or 0 <= value) then
			local str = Utils.GetString(prefix_attr)..Utils.GetString("san_slg_attribute_" .. key) .. "+" .. ((type(value) == "string") and value or math.floor(value))
			local html_str = Utils.GenerateHtmlStr({str, "new_ts2", 24})
			local attr_o = CreateChnAttrNode(html_str)
			attr_o:SetNodeName(key.."_NODE")
			table.insert(objList, attr_o)
			table.insert(TipsMgr.ActList["attr"], attr_o)
		end
	end
	--
	local node = ArrayItems(objList, nil, 0, 0, 8, 0)
	node:SetLocalPos(cc.pSub(GetPosByKey(attr_pos, "attribute"), cc.pMul(node:GetSize(), 0.5)))
    TipsMgr.TIPS_ROOT:AddChild(node)
    node:SetNodeName("ATTR_NODE")
end
--@ 获得战力变化对象
local function GetTipsFightPowerNode()
	local fightPower = TipsMgr.tipsInfo.fightPower or 0
	local fp_add = TipsMgr.tipsInfo.fp_add or 0
	local fp_pos = TipsMgr.tipsInfo.fp_pos
	--
	if fp_add > 0 then
		local fp_o = CreateChnFpNode(fightPower, fp_add)
		fp_o:SetLocalPos(cc.pSub(GetPosByKey(fp_pos, "fightPower"), cc.pMul(fp_o:GetSize(), 0.5)))
	    TipsMgr.TIPS_ROOT:AddChild(fp_o)
	    fp_o:SetNodeName("FIGHTPOWER_NODE")
	end
end

---------------------
--@ 弹tips
function TipsMgr.ShowTips()
	if TipsMgr.isRun or not TipsMgr.canShowTips then return end
	local tipsInfo = table.remove(tips_list, 1)
	if not tipsInfo then return end
	local onlyfp = tipsInfo.onlyfp or false
	TipsMgr.tipsInfo = tipsInfo
	--
	TipsMgr.isRun = true
	TipsMgr.RemoveCurrAction()
	--
	if not onlyfp then
		GetTipsAttrNode()
	end
	GetTipsFightPowerNode()
    --
    TipsMgr.hasAttrAction = true
    RunTipsAction()
end
---------------------
--@ 不清除动作列表
TipsMgr._tExceptName = {}
-- 移除当前action
function TipsMgr.RemoveCurrAction()
	TipsMgr.isRun = false
	if TipsMgr.TIPS_ROOT then
		local function RemoveNodeAction(node)
			if not table.indexof(TipsMgr._tExceptName, node:GetNodeName()) then
				node:RemoveAllAction()
				for i = 0, node:GetChildNum()-1 do
					local child = node:GetChildAt(i)
					RemoveNodeAction(child)
				end
			end
		end
		RemoveNodeAction(TipsMgr.TIPS_ROOT)
		for _, name in ipairs({"ATTR_NODE", "FIGHTPOWER_NODE"}) do
			local child = TipsMgr.TIPS_ROOT:GetChildByName(name)
			if child then
				child:UnActive()
				child:LeaveParent()
			end
		end
	end
	TipsMgr.ActList = {["title"] = {}, ["attr"]  = {}}
end

function TipsMgr.RemoveAllActions()
	TipsMgr.isRun = false
	TipsMgr.RemoveCurrAction()
	tips_list = {}
end

----------------------------------------------------------------------

function TipsMgr.UseEquipRefineExpTx(o_pos, t_pos)
	local tx_obj = wolf.UnitUIMgr:CreateUITemplate("equip_refine_tx", true)
	tx_obj:SetLocalPos(TipsMgr.TIPS_ROOT:PosWorld2Local(o_pos))
    TipsMgr.TIPS_ROOT:AddChild(tx_obj)
    tx_obj:SetNodeName("equip_refine_tx")
    table.insert(TipsMgr._tExceptName, "equip_refine_tx")
    --action
    local move = wolf.DoMoveTo:Create(0.7, t_pos)
    local callback1 = wolf.DoCallFunc:Create(function()
    	wolf.UnitUIMgr:GetUINode(tx_obj, "qiu"):Hide()
    end)
    local delay = wolf.DoDelayTime:Create(0.7)
    local callback2 = wolf.DoCallFunc:Create(function()
    	tx_obj:UnActive()
    	tx_obj = nil
    end)
    tx_obj:RunAction(wolf.DoSequence:Create(move, callback1, delay, callback2))
end



-----------------------------------------------------------------------

function TipsMgr.ShowMsgCD(cd, title, callback,hidecd)
    if TipsMgr.ui_begin_cd then
        TipsMgr.ui_begin_cd:ClearNode()
        TipsMgr.ui_begin_cd = nil
    end
    --
	TipsMgr.ui_begin_cd = require("src.app.nationTaskUI.view.NationTaskBeginCD").new()
	TipsMgr.ui_begin_cd:Start(cd, title, function()
		if callback then callback() end
		TipsMgr.ui_begin_cd = nil
	end)
	TipsMgr.ui_begin_cd:SetCdVisible(not hidecd)
	--
	TipsMgr.MSG_ROOT:AddChild(TipsMgr.ui_begin_cd:GetNode())
	TipsMgr.ui_begin_cd:GetNode():SetLocalPos(cc.p(-TipsMgr.ui_begin_cd:GetNode():GetSize().x/2, -TipsMgr.ui_begin_cd:GetNode():GetSize().y/2))
end

function TipsMgr.ShowKfyzCD(cd, title, callback)
    if TipsMgr.ui_kfyz_cd then
        TipsMgr.ui_kfyz_cd:ClearNode()
        TipsMgr.ui_kfyz_cd = nil
    end
	TipsMgr.ui_kfyz_cd = require("src.app.nationTaskUI.view.KfyzTaskBegin").new()
	TipsMgr.ui_kfyz_cd:Start(title, function()
		if TipsMgr.ui_begin_cd then
			TipsMgr.ui_begin_cd:ShowOnlyCD()
			TipsMgr.ui_begin_cd:SetVisible(true)
		end
		TipsMgr.ui_kfyz_cd:ShowOnlyTitle()
	end)
	TipsMgr.ui_kfyz_cd:SetParent(TipsMgr.MSG_ROOT)
	TipsMgr.ui_kfyz_cd:SetPos(-TipsMgr.ui_kfyz_cd:GetNode():GetSize().x/2, -TipsMgr.ui_kfyz_cd:GetNode():GetSize().y/2)
	--
	TipsMgr.ShowMsgCD(cd, title, function()		
        TipsMgr.ui_kfyz_cd:Over()
        TipsMgr.ui_kfyz_cd = nil
		if callback then
			calback()
		end
	end)
	TipsMgr.ui_begin_cd:SetVisible(false)
end

function TipsMgr.ShowKfyzTaskStartCD(cd, title, callback)
	if cd and cd > 0 then
	    if TipsMgr.ui_kfyz_task_cd then
	        TipsMgr.ui_kfyz_task_cd:ClearNode()
	        TipsMgr.ui_kfyz_task_cd = nil
	    end
	    --
		TipsMgr.ui_kfyz_task_cd = require("src.app.nationTaskUI.view.NationTaskBeginCD").new()
		TipsMgr.ui_kfyz_task_cd:Start(cd, title, function()
			if callback then callback() end
			TipsMgr.ui_kfyz_task_cd = nil
		end)
		--
		TipsMgr.MSG_ROOT:AddChild(TipsMgr.ui_kfyz_task_cd:GetNode())
		TipsMgr.ui_kfyz_task_cd:GetNode():SetLocalPos(cc.p(-TipsMgr.ui_kfyz_task_cd:GetNode():GetSize().x/2, -TipsMgr.ui_kfyz_task_cd:GetNode():GetSize().y/2))
	end
end

function TipsMgr.ShowMsgRemind(title, callback)
    if TipsMgr.ui_remind then
        TipsMgr.ui_remind:Over()
        TipsMgr.ui_remind = nil
    end
    --
	TipsMgr.ui_remind = require("src.app.congratulate.view.CongratulateRemind").new()
	TipsMgr.ui_remind:Start(title, function()
		if callback then callback() end
		TipsMgr.ui_remind = nil
	end)
	--
	TipsMgr.ui_remind:SetParent(TipsMgr.MSG_ROOT)
	TipsMgr.ui_remind:SetPos(cc.p(-TipsMgr.ui_remind:GetNode():GetSize().x/2, -TipsMgr.ui_remind:GetNode():GetSize().y/2+60))
end

function TipsMgr.OnSceneShow(scene_name)
    print("------------TipsMgr.OnSceneShow--------------")
    print(scene_name)
    print(tostring(TipsMgr.ui_begin_cd))
    print("------------TipsMgr.OnSceneShow--------------")

	if TipsMgr.ui_begin_cd then
		TipsMgr.ui_begin_cd:SetVisible("WorldScene" == scene_name or "CapitalScene" == scene_name)
	end
	if TipsMgr.ui_remind then
		TipsMgr.ui_remind:SetVisible("BattleScene" ~= scene_name)
	end
	if TipsMgr.ui_kfyz_task_cd then
		TipsMgr.ui_kfyz_task_cd:SetVisible("EptScene" == scene_name)
    end
end

function TipsMgr.ShowTreasureTip(data, arrowTarget, arrowDir, arrowDelta, autoHide, tipType)
	if nil == TipsMgr.TreasureTip then
		TipsMgr.TreasureTip = require("src.app.bag.view.BagTreasureAttrIntro").new()
		TipsMgr.TreasureTip:Init()
	end
	if nil ~= tipType then
		TipsMgr.TreasureTip:SetType(tipType)
	end

	TipsMgr.TreasureTip:Start(data, arrowTarget, arrowDir, arrowDelta, autoHide)
end

function TipsMgr.HideTreasureTip()
	if nil ~= TipsMgr.TreasureTip then
		TipsMgr.TreasureTip:Over()
	end
end

function TipsMgr.ShowVipChestTip(data, arrowTarget, arrowDir, arrowDelta, autoHide, tipType)
	print("TipsMgr.ShowVipChestTip---------------------------------->")
	if nil == TipsMgr.ChestTip then
		TipsMgr.ChestTip = require("src.app.bag.view.BagVipChestAttrIntro").new()
		TipsMgr.ChestTip:Init()
	end
	if nil ~= tipType then
		TipsMgr.ChestTip:SetType(tipType)
	end
	TipsMgr.hasVipChestTip = true
	TipsMgr.ChestTip:Start(data, arrowTarget, arrowDir, arrowDelta, autoHide)
end

function TipsMgr.HideVipChestTip()
	if nil ~= TipsMgr.ChestTip then
		TipsMgr.ChestTip:Over()
	end
	-- 
end

function TipsMgr.IsHaveVipChestTip( )
	return TipsMgr.hasVipChestTip
end

