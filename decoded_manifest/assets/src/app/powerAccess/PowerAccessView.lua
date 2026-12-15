local PowerAccessView = class("PowerAccessView")
--我要变强界面 里面的子元素
function PowerAccessView:ctor(ui)
	self.totalPoint = 100
	self.scroll = 0

	self.ui = ui
	self.page = wolf.UnitUIMgr:GetUINode(self.ui, "page")
	self.panel_title = wolf.UnitUIMgr:GetUINode(self.ui, "panel_title")
    if self.panel_title then
        self.panel_title:SetVisible( false )
    end


	--self.own_fp = wolf.UnitUIMgr:GetUINode(self.panel_title, "own_fp")
	--self.vs_fp = wolf.UnitUIMgr:GetUINode(self.panel_title, "vs_fp")
	--self.own_vip = wolf.UnitUIMgr:GetUINode(self.panel_title, "own_vip")
	--self.vs_vip = wolf.UnitUIMgr:GetUINode(self.panel_title, "vs_vip")
	--self.vs_name = wolf.UnitUIMgr:GetUINode(self.panel_title, "vs_name")
	--self.btn_switch = wolf.UnitUIMgr:GetUINode(self.panel_title, "btn_switch")

	--UIbtn.MakeBtn(self.btn_switch, "role_power_switch_target", function()
	--	PageMgr.OpenView("src.app.powerAccess.PowerAccessRank", Common.Pack(function(playerId) self:GetInfo(playerId) end), Common.Pack(PowerAccessMgr.ui_rank))
	--end)

	self.ui:Hide()                   
end

function PowerAccessView:Start(playerId, scroll)
	self.scroll = scroll or 0
	--
	self:GetInfo(playerId)
end

function PowerAccessView:Over()
	DoEvent.RemoveEvent(Evt.Evt_PowerAccess_List, self.powerID)
end

function PowerAccessView:GetInfo(playerId)
	playerId = playerId or 0
    local function RefreshUI()
    	self.mineInfo = PowerAccessMgr.powerCtrl:GetMineInfo()
    	--self.compareInfo = PowerAccessMgr.powerCtrl:GetCompareInfoByID()
    	
        --self:UpdateTitle()
    	self:UpdateUI()
    	self.page:SetCurScroll(self.scroll)
    	self.ui:Show()
    end
    self.powerID = DoEvent.RequestEvent(Evt.Evt_PowerAccess_List, RefreshUI, playerId)
end

function PowerAccessView:UpdateUI()
	self.page:ClearPage() --清空
   
    --没有达成的变灰
    local tableT = {}
    tableT.tabName = "PowerAccessView_unlock"
    --tableT.tabName = "未解锁"
    tableT.arrays = {}

    local tempTable = {}

   local tableTOther = {}


   

    if not self.mineInfo or not self.mineInfo.items then
        return
    end

    for j=#self.mineInfo.items , 1 ,-1 do
        for i=#self.mineInfo.items[j].arrays , 1 , -1 do
            if ( self.mineInfo.items[j].arrays[i].opened == false ) then
                local t = table.remove( self.mineInfo.items[j].arrays , i )
                table.insert( tempTable , t )

                --local t1 = table.remove( self.compareInfo.items[j]["arrays"] , i )
                --table.insert(tableTOther , t)
            end
        end

        if( #self.mineInfo.items[j].arrays == 0 ) then
            table.remove( self.mineInfo.items , j )
            --table.remove( self.compareInfo.items , j )

        end
    end

    for i=#tempTable , 1 , -1 do
        table.insert( tableT.arrays , tempTable[i] )
    end

    --print( "555555555555555555555555555555555555555555555555" )
    --print(self.mineInfo.items)
    --print("5555555555555555555555555555555555555555555")




	for k, _tInfo in ipairs(self.mineInfo.items) do
		local node = self:GetCategory(k, _tInfo)
		self.page:AddPage(node)
	end

    if( #tableT.arrays ~= 0 ) then
        local node = self:GetCategory1( tableT , tableTOther )
        self.page:AddPage( node )
    end
end

function PowerAccessView:UpdateTitle()	
    local function TransferNum(num)
        if num > 1000000 then
            return math.floor(num/10000) .. wolf.TranslateMgr:GetInstance():GetText("san_slg_unit_wan")
        else
            return math.floor(num)
        end
    end
	self.own_fp:SetTextStr(TransferNum(self.mineInfo.fightPower))   --我的战力
	self.vs_fp:SetTextStr(TransferNum(self.compareInfo.fightPower)) --对比玩家的战力
	self.own_vip:SetTextStr(self.mineInfo.vipLv)                    --我的vip等级
	self.vs_vip:SetTextStr(self.compareInfo.vipLv)                  --对比玩家vip 等级
	self.vs_name:SetTextStr(self.compareInfo.name)                  --对比玩家的名字
    --print( "----------------------------  " .. self.compareInfo.name )
end

--创建一个Item
function PowerAccessView:GetCategory(key, _tInfo)
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template")
	local cate = wolf.UnitUIMgr:CreateUITemplate("panel_power_category")
	local lbl_name = wolf.UnitUIMgr:GetUINode(cate, "title_bg/lbl_name")
	lbl_name:SetTextStr(_tInfo.tabName)
    lbl_name:SetUIState(true)
	--

    local image_dian = wolf.UnitUIMgr:GetUINode(cate,"title_bg/Image_dian")
    local image_dianhui = wolf.UnitUIMgr:GetUINode(cate,"title_bg/Image_dianhui")
    image_dian:SetVisible(true)
    image_dianhui:SetVisible(false)

	local cate_size = cate:GetSize()
	local disY = 10 -- 标题与items间距
	local list = {}

    --print( "--------------------------------------" )
    --print( #_tInfo.arrays )

	for i, mineInfo in ipairs(_tInfo.arrays) do
		--local item = self:GetPowerItem(mineInfo, self.compareInfo.items[key]["arrays"][i])
        local item = self:GetPowerItem(mineInfo)
		table.insert(list, item)
	end
	local node, h = self:ArrayItems(list)
	UIHelper.SetUISize(panel, cate_size.x, cate_size.y+h+disY)              --设置某个节点的size
	panel:AddChild(node)
	panel:AddChild(cate)
	node:SetLocalPos(cc.p(0, 0))
	cate:SetLocalPos(cc.p(0, h+disY + 4))
	return panel
end

--创建一个Item 灰色
--function PowerAccessView:GetCategory1(mineInfo , compareInfo)
function PowerAccessView:GetCategory1(mineInfo)
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template")
    --print( panel )
    --print(panel.name)
	local cate = wolf.UnitUIMgr:CreateUITemplate("panel_power_category")
	local lbl_name = wolf.UnitUIMgr:GetUINode(cate, "title_bg/lbl_name")
	lbl_name:SetTextStr(mineInfo.tabName)
	lbl_name:SetUIState(false)   --变灰
    --

    local image_dian = wolf.UnitUIMgr:GetUINode(cate,"title_bg/Image_dian")
    local image_dianhui = wolf.UnitUIMgr:GetUINode(cate,"title_bg/Image_dianhui")
    image_dian:SetVisible(false)
    image_dianhui:SetVisible(true)

	local cate_size = cate:GetSize()
	local disY = 10 -- 标题与items间距
	local list = {}

    --print( "--------------------------------------" )
    --print( #mineInfo.arrays )






	for i, mineInfo in ipairs(mineInfo.arrays) do
		--local item = self:GetPowerItem(mineInfo, compareInfo[i])
        local item = self:GetPowerItem(mineInfo)
		table.insert(list, item)
	end
	local node, h = self:ArrayItems(list)
	UIHelper.SetUISize(panel, cate_size.x, cate_size.y+h+disY)              --设置某个节点的size
	panel:AddChild(node)
	panel:AddChild(cate)
	node:SetLocalPos(cc.p(0, 0))
	cate:SetLocalPos(cc.p(0, h+disY + 4))
	return panel

end


--function PowerAccessView:GetPowerItem(mineInfo, compareInfo)   
function PowerAccessView:GetPowerItem(mineInfo)  
    local item = wolf.UnitUIMgr:CreateUITemplate("panel_power_item")   --创建模板 在UI编辑器中选中UI空间 添加模板 就可以看到节点下的控件 了
	local btn_jump = wolf.UnitUIMgr:GetUINode(item, "btn_jump")        --前往btn（跳转）
	local panel_mine = wolf.UnitUIMgr:GetUINode(item, "mine")          --
	
	local recommend = wolf.UnitUIMgr:GetUINode(item, "recommend")
	local lbl_name = wolf.UnitUIMgr:GetUINode(item, "lbl_name")
	local icon = wolf.UnitUIMgr:GetUINode(item, "icon_bg/clip/icon")
	
	local mine_bar = wolf.UnitUIMgr:GetUINode(panel_mine, "prog_bar")
	
	local lbl_limit = wolf.UnitUIMgr:GetUINode(item, "lbl_limit")

    --local panel_other = wolf.UnitUIMgr:GetUINode(item, "other")
    --local lbl_player = wolf.UnitUIMgr:GetUINode(panel_other, "lbl_player")
    --local other_bar = wolf.UnitUIMgr:GetUINode(panel_other, "prog_bar")

	local function GetBarColorIdx(pt)
		if pt >= 0 and pt < 70 then
			return 0
		elseif pt >= 70 and pt < 90 then
			return 1
		else
			return 2
		end
	end

	lbl_name:SetTextStr(mineInfo.name)
	
	wolf.UnitUIMgr:GetUINode(mine_bar, "lbl_score"):SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"),  mineInfo.score))
    --lbl_player:SetTextStr(string.format(Utils.GetString("role_power_other_score"), self.compareInfo.name))
	--wolf.UnitUIMgr:GetUINode(other_bar, "lbl_score"):SetTextStr(string.format(Utils.GetString("nation_task_occupy_pt"),  compareInfo.score))
	--
	local mine_idx = GetBarColorIdx(mineInfo.score)
	--local other_idx = GetBarColorIdx(compareInfo.score)
	wolf.UnitUIMgr:GetUINode(mine_bar, "con_bar"):SetIndex(mine_idx)
    wolf.UnitUIMgr:GetUINode(mine_bar, "con_bar"):GetControlByIndex(mine_idx):SetPercentage(mineInfo.score/self.totalPoint, true)
	--wolf.UnitUIMgr:GetUINode(other_bar, "con_bar"):SetIndex(other_idx)
	--wolf.UnitUIMgr:GetUINode(other_bar, "con_bar"):GetControlByIndex(other_idx):SetPercentage(compareInfo.score/self.totalPoint, true)
	recommend:SetVisible(mineInfo.recommend == true)
	if mineInfo.picType == 102 then mineInfo.picType = 9 end
	UIicon.SetIcon(icon, mineInfo.picType, mineInfo.pic)

	btn_jump:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
		if mineInfo.opened then
			self.scroll = self.page:GetCurScroll()
			PageMgr.SetViewStartArags("PowerAccessView", Common.Pack(0, self.scroll))
			JumpMgr.Jump(mineInfo.access)
		end
	end)

	item:SetUIState(mineInfo.opened)
	lbl_limit:SetVisible(not mineInfo.opened)
	if not mineInfo.opened then
		lbl_limit:SetTextStr(mineInfo.notOpenedReason)
		btn_jump:UIForbid()
	end
	lbl_limit:SetUIState(true)

	return item
end

function PowerAccessView:ArrayItemsTest( list )
    local panel = wolf.UnitUIMgr:CreateUITemplate("Paneltest")
    local offX, offY, disX, disY = 16, 16, 10, 10
    local col = 2
    local row = math.ceil( #list/ col ) -- 一列最多 2个，多少行
    local item_w , item_h = list[1]:GetSize().x , list[1]:GetSize().y

    local width = offX + item_w*col + disX  		-- 最大宽度
	local height = offY + item_h*row +disY*(row-1)  -- 最大高度
	for i, item in ipairs(list) do
		local x = offX + (item_w+disX)*math.floor(i/math.ceil(i/col)-1)
		local y = offY + (item_h+disY)*(row-math.ceil(i/col))
		item:SetLocalPos(cc.p(x, y))
		panel:AddChild(item)
	end
	UIHelper.SetUISize(panel, width, height)
	return panel, height


end






function PowerAccessView:ArrayItems(list)
    local panel = wolf.UnitUIMgr:CreateUITemplate("common_panel_template")
	local offX, offY, disX, disY = 16, 16, 10, 10
	local col = 2
	local row = math.ceil(#list/col)
	local item_w, item_h = list[1]:GetSize().x, list[1]:GetSize().y
	local width = offX + item_w*col + disX  		-- 最大宽度
	local height = offY + item_h*row +disY*(row-1)  -- 最大高度
	for i, item in ipairs(list) do
		local x = offX + (item_w+disX)*math.floor(i/math.ceil(i/col)-1)
		local y = offY + (item_h+disY)*(row-math.ceil(i/col))
		item:SetLocalPos(cc.p(x, y))
		panel:AddChild(item)
	end
	UIHelper.SetUISize(panel, width, height)
	return panel, height
end

return PowerAccessView