local ThreeKindomBattleView = class("ThreeKindomBattleView")

function ThreeKindomBattleView:ctor(root)
	self.root = root

	self._tBtnTxt = {"kindom_battle_info_9", "kindom_battle_info_10", "kindom_battle_info_11"}			-- 攻击国家的名称
	 -- 魏蜀吴国城池集合
    self.tCitys = {
    	[SanNation.WEI] = {},
    	[SanNation.SHU] = {},
    	[SanNation.WU]  = {},
	}
    self.clickCity = false -- 是否点击了城市

	self.touch_bg   	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_touch/img_bg")					-- 地图及城池
	self.layout_self_info= wolf.UnitUIMgr:GetUINode(self.root, "layout_self_info")
	self.panel_info  	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_self_info/panel_info")			-- 个人及国家信息面板
	self.panel_title 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_title/title")					-- 标题
	self.btn_back 	 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_back/root/back")				    -- 返回按钮
    self.btn_rule 		 = wolf.UnitUIMgr:GetUINode(self.root, "layout_back/root/PushButton_rule")		-- 规则按钮
	self.btn_report  	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_btn/Panel_bt/PushButton_report")	-- 战报按钮
	self.btn_rank 	  	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_btn/Panel_bt/PushButton_rank")	-- 排行按钮
	self.btn_shop 	  	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_btn/Panel_bt/PushButton_shop")	-- 排行按钮
	self.panel_rule 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_rule/panel_rule")				-- 规则面板
	self.panel_battle 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_battle_info/panel_battle")		-- 挑战面板
	self.panel_notice_up = wolf.UnitUIMgr:GetUINode(self.root, "layout_notice_up/panel")				-- 段位提升提示
	self.panel_notice 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_notice/panel")					
	self.panel_rank 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_rank/panel")						-- 排行榜
	self.panel_report 	 = wolf.UnitUIMgr:GetUINode(self.root, "layout_report/panel")					-- 战报
	--
	for k, force in ipairs({"wei", "shu", "wu"}) do
	    for i = 1, ThreeKindomBattleMgr.Constant.UnitNum do
	        local city = wolf.UnitUIMgr:GetUINode(self.touch_bg, string.format("%s/city_%d", force, i))
            city:Hide()
	        table.insert(self.tCitys[k], city)
	    end
	end
    self.panel_info:Hide()
    wolf.UnitUIMgr:GetUINode(self.panel_title, "title"):Hide()
    --
    -- if nil ~= ThreeKindomBattleMgr.enter_code then
    if nil ~= ThreeKindomBattleMgr.map_pos then
        self.touch_bg:SetWorldPos(ThreeKindomBattleMgr.map_pos)
        ThreeKindomBattleMgr.enter_code = nil
    else
        --移动地图
        local pic = self.tCitys[PlayerData.force][ThreeKindomBattleMgr.Constant.UnitNum/2]
        self:MoveMap(pic, false)
    end
    --
    self:FreshRedPoint()
    self:ConfigEventListen()
    self:ConfigCityBtns()
    self:ShowKindomBattleView()
end
-- 按钮事件注册
function ThreeKindomBattleView:ConfigEventListen()
    -- 返回
    local function BackPress()
        PageMgr.BackScene()
    end
    self.btn_back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BackPress)
    --规则
    local function RulePress()
        PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleRule", Common.Pack(nil), Common.Pack(self.panel_rule), false)
    end
    self.btn_rule:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, RulePress)
    --战报
    local function ReportPress()
        PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleReport", Common.Pack(nil), Common.Pack(self.panel_report), false)
    end
    self.btn_report:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ReportPress)
    --排名
    local function RankPress()
        PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleRank", Common.Pack(nil), Common.Pack(self.panel_rank), false)
    end
    self.btn_rank:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, RankPress)
    --商店
    local function ShopPress()
        local function HideShop()
        end
        local args = {StoreMgr.GetAllStoreType().landMineWarDisposableStore, HideShop}
        PageMgr.OpenMgr("StoreMgr", Common.Pack(args))        
    end
    self.btn_shop:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, ShopPress)
end

-- 注册可攻击国家按钮事件
function ThreeKindomBattleView:ConfigCityBtns()
    local function MvoeToCitys(forceId)
        local pic = self.tCitys[forceId][ThreeKindomBattleMgr.Constant.UnitNum/2]
        self:MoveMap(pic, true)
    end
    -- 去除本国不可攻击名称
    table.remove(self._tBtnTxt, PlayerData.force)
    local _tForceId = {SanNation.WEI, SanNation.SHU, SanNation.WU}
    table.removebyvalue(_tForceId, PlayerData.force)
    for k, txt in ipairs(self._tBtnTxt) do
        local move_btn = wolf.UnitUIMgr:GetUINode(self.root, "layout_btn/Panel_bt/ui_btn_ly_"..k)
        UIbtn.MakeBtn(move_btn, txt, function() MvoeToCitys(_tForceId[k]) end)
    end
end

function ThreeKindomBattleView:Start()
    local function Callback()
        self:UpdateUI()
    end
    ThreeKindomBattleMgr.GetBaseData(Callback)
end

function ThreeKindomBattleView:Over()
	ThreeKindomBattleMgr.map_pos = self.touch_bg:GetWorldPos()
end

function ThreeKindomBattleView:ReStart()
    ThreeKindomBattleMgr.is_data_dirty = true
    local function Callback()
        self:UpdateUI()
    end
    ThreeKindomBattleMgr.GetBaseData(Callback)
end

function ThreeKindomBattleView:UpdateUI()
    --刷新建筑
    self:RefreshGroupInfo(ThreeKindomBattleMgr.group_info)
    -- 国家、个人积分信息
    self:UpdateNationInfo()
    --弹出框
    if false == ThreeKindomBattleMgr.group_info.entered then
        if ThreeKindomBattleMgr.group_info.change > 0 then
        --     PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleNotice", Common.Pack(ThreeKindomBattleMgr.group_info.change, ThreeKindomBattleMgr.group_info.level, ThreeKindomBattleMgr.group_info.rank), Common.Pack(self.panel_notice), false)
        -- else
            PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleNoticeUp", Common.Pack(ThreeKindomBattleMgr.group_info.change, ThreeKindomBattleMgr.group_info.level, ThreeKindomBattleMgr.group_info.rank), Common.Pack(self.panel_notice_up), false)
        end
    end
    --
    self:UpdateTitle()
end
-- 国家、个人积分信息
function ThreeKindomBattleView:UpdateNationInfo()
    if not self.nationInfo then
        self.nationInfo = require("src.app.threeKindomBattle.view.KindomNationInfo").new(self.panel_info)
    end
    self.nationInfo:Start(ThreeKindomBattleMgr.group_info)
end
-- 刷新城池信息
function ThreeKindomBattleView:RefreshGroupInfo(groupInfo)
    local playerId = groupInfo.player.playerId
    
    local function InitGroupInfo(citys, cityInfo, shili)
        for unitIndex, unit in ipairs(citys) do
           local info = cityInfo[unitIndex]
           local hp = info.hp
           local maxHp = info.maxHp
           Utils.GetNationAlias(wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/shili"), shili)
           wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/img_nation"):SetImageInfo(Utils.GetAreaType(shili))
           local name = wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/name")
           name:SetTextStr(info.name)
           name:SetTextTemplate("new_"..Utils.GetQuality(info.quality))
           local power = wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/power")
           power:SetTextStr(Utils.NumberFormat(info.fightPower))
           local img_hp = wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/hp")
           if hp < maxHp then
               img_hp:Show()
               local bar = wolf.UnitUIMgr:GetUINode(unit, "kindomBattle_city/hp/bar_hp")
               bar:SetMaxNum(maxHp)
               bar:SetCurNum(hp)
           else
               img_hp:Hide() --满血状态不显示
           end
           unit:Show()
        end
    end    
    for index, units in pairs(groupInfo.groups) do
        InitGroupInfo(self.tCitys[tonumber(index)], units.units, tonumber(index))
    end
end
--标题信息
function ThreeKindomBattleView:UpdateTitle()
    wolf.UnitUIMgr:GetUINode(self.panel_title, "title"):SetTextStr(ThreeKindomBattleMgr.group_info.lvTitle)
    wolf.UnitUIMgr:GetUINode(self.panel_title, "title"):Show()
    local str = string.format(Utils.GetString("kindom_battle_info_19"), ThreeKindomBattleMgr.group_info.nextScore, ThreeKindomBattleMgr.group_info.nextLevel)
    wolf.UnitUIMgr:GetUINode(self.panel_title, "rich_pt"):SetTextStr(Utils.GenerateOtherHtmlStr(str,
        {temp="new_touxiang_caozuo", size = 24},
        {temp="new_zhanli", size = 24},
        {temp="new_touxiang_caozuo", size = 24},
        {temp="new_special2", size = 24}))
end

--将地图移动到势力所在的位置
function ThreeKindomBattleView:MoveMap(selfPic, smooth)
    local pos1 = selfPic:GetWorldPos()
    local pos2 = cc.p(wolf.SystemData:GetScreenW()/2, wolf.SystemData:GetScreenH()/2)
    local deltaPos = cc.p(pos2.x - pos1.x, pos2.y - pos1.y)
    local distance =  math.sqrt(math.pow(deltaPos.x, 2) + math.pow(deltaPos.y, 2))
    local deltaPos =  cc.pAdd(self.touch_bg:GetWorldPos(), deltaPos)
    local max_x = 0
    local min_x = - self.touch_bg:GetRect().w + wolf.SystemData:GetScreenW() / wolf.SystemData:GetScaleMin()
    local max_y = 0
    local min_y = - self.touch_bg:GetRect().h + wolf.SystemData:GetScreenH() / wolf.SystemData:GetScaleMin()
    if deltaPos.x > max_x then
        deltaPos.x = max_x
    elseif deltaPos.x < min_x then
        deltaPos.x = min_x
    end
    if deltaPos.y > max_y then
        deltaPos.y = max_y
    elseif deltaPos.y < min_y then
        deltaPos.y = min_y
    end
    if true == smooth then
        local smooothTime = distance / ThreeKindomBattleMgr.Constant.MapMoveSpeed
        local smoothAction = wolf.DoMoveTo:Create(smooothTime, cc.p(deltaPos))
        self.touch_bg:RemoveAllAction()
        self.touch_bg:RunAction(smoothAction)
    else
        self.touch_bg:SetWorldPos(deltaPos)
    end
end

-- 根据势力ID获取城池
function ThreeKindomBattleView:GetCitysByForceId(forceId)
	return self.tCitys[forceId]
end

function ThreeKindomBattleView:ShowKindomBattleView()
    ThreeKindomBattleMgr.active = true
    TouchMgr.Start()
    TouchMgr.SetContainer(self.touch_bg, function(touchType, touchPos)
    	self:CheckClick(touchType, touchPos)
    end)
end

--和点击相关
function ThreeKindomBattleView:CheckClick(touchType, clickPos)
    if not self.clickCity then
        if TouchType.Touch_Push == touchType then
            local function ContainsPoint(_tCitys)
            	for forceId, citys in ipairs(_tCitys) do
	                for index, building in ipairs(citys) do
	                    local rect = {}
	                    local size = building:GetSize()
	                    rect.x = building:GetLocalPos().x
	                    rect.y = building:GetLocalPos().y
	                    rect.w = size.x
	                    rect.h = size.y
	                    if self:ContainsPoint(rect, clickPos) then
	                        self.touch_city = building
	                        building:RunAction(wolf.DoScaleTo:Create(0.2,0.9))
	                        break
	                    end
	                end
	            end
            end
            ContainsPoint(self.tCitys)
        elseif TouchType.Touch_Release_Move == touchType then
            if nil ~= self.touch_city then
                self.touch_city:RunAction(wolf.DoScaleTo:Create(0.2,1))
                self.touch_city = nil
            end
        elseif TouchType.Touch_Release == touchType then
            if nil ~= self.touch_city then
                self.clickCity = true
                local forceId, unitId = self:GetForceIdAndUnitId(self.touch_city)
                local function ClickFunc()
                    self:ShowChallengeInfo(forceId, unitId)
                    self.clickCity = false
                end
                local scaleTo = wolf.DoScaleTo:Create(0.2,1)
                scaleTo:AddEventLua(Evt.Evt_Core_DoAction_Over, ClickFunc)
                self.touch_city:RunAction(scaleTo)
                self.touch_city = nil
            end
        end
    end
end

function ThreeKindomBattleView:ShowChallengeInfo(forceId, unitId)
    if PlayerData.force == forceId then --己方不能攻打
        MessageInfo.ShowMsgError("kindom_battle_info_2")
    else
        local pack = Common.Pack(ThreeKindomBattleMgr.group_info, forceId, unitId, self.panel_info)
        PageMgr.OpenView("src.app.threeKindomBattle.view.KindomBattleInfo", pack, Common.Pack(self.panel_battle), false)
    end
end

function ThreeKindomBattleView:GetForceIdAndUnitId(city)
    for forceId, citys in ipairs(self.tCitys) do
    	for unitId, building in ipairs(citys) do
	        if building == city then
	            return forceId, unitId
	        end
    	end
    end
    return 1, 0
end

--公共用到的部分
function ThreeKindomBattleView:ContainsPoint(rect, point)
    local bRet = false

    if point.x >= rect.x and point.x <= (rect.x + rect.w) and point.y >= rect.y and point.y <= (rect.y + rect.h) then
        bRet = true
    end

    return bRet
end

function ThreeKindomBattleView:FreshRedPoint()
    local haveNew = wolf.UnitUIMgr:GetUINode(self.btn_shop, "new")
    if true == RedPointMgr.GetStoreState(RedPointType.SGZBOneShangDian) then
        haveNew:Show()
    else
        haveNew:Hide()
    end
    RedPointMgr.AddRdEvent("ThreeKindomBattleMgr", RedPointType.SGZBPaiMing,{},self.btn_rank)
    RedPointMgr.AddRdEvent("ThreeKindomBattleMgr", RedPointType.SGZBZhanBao,{},self.btn_report)
end

return ThreeKindomBattleView