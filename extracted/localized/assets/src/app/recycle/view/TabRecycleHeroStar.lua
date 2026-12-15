local TabRecycleHeroStar = class("TabRecycleHeroStar")

function TabRecycleHeroStar:ctor(ui)
	self.ui = ui

	self.requestID = nil
	self.list = nil
    self.selectVid = {}

	self.panel_detail 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_detail")
	self.panel_intro 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_intro")
	--
	self.box = wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_heroStar/box")
	self.lbl_cost = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_heroStar/lbl_cost")
	self.btn_batch = wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_heroStar/btn_batch")

	self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxItem(evt)
	end)
	UIbtn.MakeBtn(self.btn_batch, "recycle_jiangxing_batch_resolve", function()
		self:BatchSelectResolve()
	end)
end

function TabRecycleHeroStar:Start()
	self:SetUIVisible(true)

    local function RefreshUI(list)
    	if not list then
            print("--- server error ---")
        else
        	self.list = list
        	self.box:SetItemNum(#self.list)
            self:UpdateIntro()
        	self.ui:Show()
        end
    end
    self.requestID = DoEvent.RequestEvent(Evt.Evt_Recycle_HeroStar, RefreshUI)
end

function TabRecycleHeroStar:Over()
	self:SetUIVisible(false)
	self.ui:Hide()
	DoEvent.RemoveEvent(Evt.Evt_Recycle_HeroStar, self.requestID)
end

function TabRecycleHeroStar:SetUIVisible(visible)
	wolf.UnitUIMgr:GetUINode(self.panel_detail, "panel_heroStar"):SetVisible(visible)
	wolf.UnitUIMgr:GetUINode(self.panel_intro, "panel_heroStar"):SetVisible(visible)	
end

function TabRecycleHeroStar:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.list[index]

    local btn_resolve = wolf.UnitUIMgr:GetUINode(ui, "btn_resolve")
    local btn_select  = wolf.UnitUIMgr:GetUINode(ui, "btn_select")
    local rich_num 	  = wolf.UnitUIMgr:GetUINode(ui, "rich_num")
    local rich_own	  = wolf.UnitUIMgr:GetUINode(ui, "rich_own")
    local name		  = wolf.UnitUIMgr:GetUINode(ui, "name")
    local icon 		  = wolf.UnitUIMgr:GetUINode(ui, "icon")
    local img_select  = wolf.UnitUIMgr:GetUINode(btn_select, "img_select")
    local bg          = wolf.UnitUIMgr:GetUINode(ui, "bg")

    img_select:SetVisible(table.indexof(self.selectVid, data.bagVid)~=false)
    name:SetTextStr(data.hasItem.name)
    name:SetTextTemplate("new_"..Utils.GetQuality(data.hasItem.quality))
    bg:SetImageInfo("tanchuang_liebiao_pinzhi_bg_"..Utils.GetQuality(data.hasItem.quality))
    rich_own:SetTextStr(string.format(Utils.GetString("recycle_jiangxing_own_cnt"), data.hasItem.num))
    if data.canSum and data.activated then
        rich_num:SetTextStr(string.format(Utils.GetString("recycle_jiangxing_activate_heroStar"), data.activated, data.canSum))
    else
        rich_num:SetTextStr(string.format(Utils.GetString(""), data.activated, data.canSum))
    end
    UIicon.SetItem(icon, UIicon.RecycleJiangxingData(data.hasItem))

    btn_select:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local idx = table.indexof(self.selectVid, data.bagVid)
        if false ~= idx then
            table.remove(self.selectVid, idx)
        else
            table.insert(self.selectVid, data.bagVid)
        end
        img_select:SetVisible(not img_select:IsVisible())
        --
        self:UpdateIntro()
    end)
    UIbtn.MakeBtn(btn_resolve, "recycle_soul_resolve", function()
        PageMgr.OpenView("src.app.recycle.view.RecycleHeroStarItem", Common.Pack(data.bagVid, data.hasItem, data.returnedItem[1].num, data.returnedItem[1].type, function()
            self.selectVid = {}
            self.list = RecycleMgr.heroStarCtrl:GetList()
            self.box:SetItemNum(#self.list)
            self:UpdateIntro()
        end))
    end)
end

function TabRecycleHeroStar:UpdateIntro()
    local cnt = 0
    for _, info in ipairs(self.list) do
        if false ~= table.indexof(self.selectVid, info.bagVid) then
            cnt = cnt + info.returnedItem[1].num*info.hasItem.num
        end
    end
    self.lbl_cost:SetTextStr(cnt)
end

function TabRecycleHeroStar:BatchSelectResolve()
    if 0 == #self.selectVid then
        MessageInfo.ShowMsgError("recycle_jiangxing_select_resolve")
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for _, vid in ipairs(self.selectVid) do
                    RecycleMgr.heroStarCtrl:RemoveInfoByVid(vid)
                end
                Utils.ShowRewards(recv_data.data)
                self.selectVid = {}
                --
                self.list = RecycleMgr.heroStarCtrl:GetList()
                self.box:SetItemNum(#self.list)
                self:UpdateIntro()
            end
        end
        Network.Send_A("heroStar@decomposeBag", {bagVids = table.concat(self.selectVid, ",")}, Recv)
    end
end

return TabRecycleHeroStar