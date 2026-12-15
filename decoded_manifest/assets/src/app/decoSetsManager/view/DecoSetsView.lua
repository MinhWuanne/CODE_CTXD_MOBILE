local DecoSetsView = class("DecoSetsView")

function DecoSetsView:ctor(ui)
	self.ui = ui

	self.heroVid = HeroMgr.HERO_VID_NONE -- 当前选择的英雄
    self.decoType = nil -- 当前选择的命格类型
    self.decoPos = nil  -- 当前选择的命格位置
    self.currDecoIdx = nil -- 当前选择的命格idx
    self.heroArray = {} -- 英雄列表
    self.decoSets = {} -- 命格列表
    self.decoList = {} -- 穿戴的命格
    self.setDesc = {}
    self.decoIconList = {}
	--
	self.herosID = nil
	self.decoListID = nil

    self.leftDecoItem = nil
    self.rightDecoItem = nil

	self.panel_btns = wolf.UnitUIMgr:GetUINode(self.ui, "panel_btns")
	self.box_deco 	= wolf.UnitUIMgr:GetUINode(self.ui, "box")
	self.img_hero 	= wolf.UnitUIMgr:GetUINode(self.ui, "clip/img_hero")
	self.box_heros 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_heros/box_heros")
	self.btn_left 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_heros/btn_left")
	self.btn_right 	= wolf.UnitUIMgr:GetUINode(self.ui, "panel_heros/btn_right")
	self.btn_type 	= wolf.UnitUIMgr:GetUINode(self.panel_btns, "btn_type")
    self.box_pos    = wolf.UnitUIMgr:GetUINode(self.panel_btns, "box")
	self.lbl_type 	= wolf.UnitUIMgr:GetUINode(self.btn_type, "lbl_type")
	self.panel_suits_group = wolf.UnitUIMgr:GetUINode(self.ui, "panel_suits_group")

	self.box_heros:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxHeros(evt)
	end)
	self.box_deco:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
		self:SetBoxDecos(evt)
	end)
    self.box_pos:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxPos(evt)
    end)
    self.btn_type:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        local function CallFunc(selectType)
            self.decoType = selectType
            self.currDecoIdx = nil
            self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
            self:UpdateCurrDecoType()
            self.box_deco:SetItemNum(#self.decoSets)
            if self.leftDecoItem then
                self.leftDecoItem:SetVisible(false)
            end
            if self.rightDecoItem then
                self.rightDecoItem:SetVisible(false)
            end
        end
		PageMgr.OpenView("src.app.decoSetsManager.view.DecoVariousView", Common.Pack(self.setDesc, self.decoType, CallFunc), Common.Pack(DecoSetsMgr.ui_various))
	end)
    UIHelper.SetBoxLRBtnActive(self.btn_left, self.btn_right, self.box_heros, 123)
	--
	self.ui:Hide()
end

function DecoSetsView:Start(heroVid)
	self.heroVid = heroVid
    --
    self.box_pos:SetItemNum(6)
    self:GetHerosList()
    self:GetDecoSets()
    --
	-- TouchEffect.RemoveTouchFunc(Touch.release, "DecoSetsView")
    -- TouchEffect.AddTouchFunc(Touch.release, "DecoSetsView", function(x, y)
    local btn_touch = wolf.UnitUIMgr:GetUINode(self.ui, "touch")
    btn_touch:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if self.leftDecoItem and self.rightDecoItem and self.leftDecoItem:IsVisible() and self.rightDecoItem:IsVisible() then
            -- local rect1 = self.leftDecoItem:GetNode():GetAABBRect()
            -- local rect2 = self.rightDecoItem:GetNode():GetAABBRect()
            -- if not ((x >= rect1.x and x <= rect1.x + rect1.w and y >= rect1.y and y <= rect1.y + rect1.h) and (x >= rect2.x and x <= rect2.x + rect2.w and y >= rect2.y and y <= rect2.y + rect2.h)) then
            --     self.leftDecoItem:SetVisible(false)
            --     self.rightDecoItem:SetVisible(false)
            -- end
            self.leftDecoItem:SetVisible(false)
            self.rightDecoItem:SetVisible(false)
        elseif self.leftDecoItem and self.leftDecoItem:IsVisible() then
            -- local rect = self.leftDecoItem:GetNode():GetAABBRect()
            -- if not (x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h) then
            --     self.leftDecoItem:SetVisible(false)
            -- end
            self.leftDecoItem:SetVisible(false)
        elseif self.rightDecoItem and self.rightDecoItem:IsVisible() then
            -- local rect = self.rightDecoItem:GetNode():GetAABBRect()
            -- if not (x >= rect.x and x <= rect.x + rect.w and y >= rect.y and y <= rect.y + rect.h) then
            --     self.rightDecoItem:SetVisible(false)
            -- end
            self.rightDecoItem:SetVisible(false)
        else
            if self.decoPos then
                self.decoIconList[self.decoPos]:SelectItem(false)
            end
            --
            self.decoPos = nil
            self.currDecoIdx = nil
            self.box_pos:RefreshItem()
            self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
            self.box_deco:SetItemNum(#self.decoSets)
        end
    end)
end

function DecoSetsView:Over()
	-- TouchEffect.RemoveTouchFunc(Touch.release, "DecoSetsView")
	DoEvent.RemoveEvent(Evt.Evt_Heros_List, self.herosID)
    DoEvent.RemoveEvent(Evt.Evt_Suits_Deco_List, self.decoListID)
    --
    if self.leftDecoItem then
        self.leftDecoItem:Over()
        self.leftDecoItem = nil
    end
    if self.rightDecoItem then
        self.rightDecoItem:Over()
        self.rightDecoItem = nil
    end
    for _, item in pairs(self.decoIconList) do
        item:Over()
    end
    self.decoIconList = {}
    self.ui:Hide()
end

function DecoSetsView:GetHerosList()
	-- 获取英雄列表
    local function GetHerosList(heros_cnt)
    	if 0 == heros_cnt then
            print("--- server error ---")
        else
            self.heroArray = DecoSetsMgr.heroCtrl:GetHerosList()
            if not self.heroVid then
        	    self.heroVid = self.heroArray[1].hero_vid
            end
            self.box_heros:SetItemNum(heros_cnt)
            --
            self:GetDressedDecos()
        end
    end
    self.herosID = DoEvent.RequestEvent(Evt.Evt_Heros_List, GetHerosList)
end

function DecoSetsView:GetDressedDecos()
	-- 装备的命格列表
    local function GetDressedDecos(decoList)
        if not decoList then
            print("--- server error ---")
        else
            self.decoList = decoList
            self:UpdateSuitsGroup()
            --
            self.ui:Show()
        end
    end
    self.decoListID = DoEvent.RequestEvent(Evt.Evt_Suits_Deco_List, GetDressedDecos, self.heroVid)
end

function DecoSetsView:GetDecoSets()
	-- 所有命格列表
    local function GetDecoSets(decoSets)
        if not decoSets then
            print("--- server error ---")
        else
            self.decoSets = decoSets
            self.setDesc = DecoSetsMgr.decoSetsCtrl:GetSetDesc()
            self:UpdateCurrDecoType()
            self.box_deco:SetItemNum(#self.decoSets)
        end
    end
    self.decoListID = DoEvent.RequestEvent(Evt.Evt_Deco_Sets_Info, GetDecoSets, {0, 0})
end

function DecoSetsView:UpdateSuitsGroup()
    --
    self.heroDef = DecoSetsMgr.heroCtrl:GetHeroDefByVid(self.heroVid)
    self.img_hero:SetImageInfo(self.heroDef.pic)
    self.img_hero:SetLocalPos(HeroConfig.GetPos(self.heroDef.champ_id, HeroConfig.TARGET.CircleCard))
    --
    for i = 1, 6 do
        self:UpdateDeco(i)
    end	
end

function DecoSetsView:UpdateDeco(pos)
    local icon_deco = wolf.UnitUIMgr:GetUINode(self.panel_suits_group, tostring(pos))
    --
    local status = DecoSetsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, pos)
    local function touchFunc()
        -- self:SwitchDecoPos(pos)
        if self.decoPos then
            self.decoIconList[self.decoPos]:SelectItem(false)
        end
        self.decoPos = pos
        self.decoIconList[self.decoPos]:SelectItem(true)
        self.box_pos:RefreshItem()
        self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
        self.box_deco:SetItemNum(#self.decoSets)
        if 3 == status then
            local bagVid = DecoSetsMgr.decoListCtrl:GetDecoVid(self.heroVid, pos)
            local decoInfo = DecoSetsMgr.decoSetsCtrl:GetDecoInfoByVid(bagVid)
            self:UpdateDecoDetailInfo(pos, decoInfo)
        else
            if self.leftDecoItem then
                self.leftDecoItem:SetVisible(false)
            end
            if self.rightDecoItem then
                self.rightDecoItem:SetVisible(false)
            end
        end
        self.currDecoIdx = nil
    end
    if not self.decoIconList[pos] then
        self.decoIconList[pos] = require("src.app.decoSetsManager.view.DecoStatusItem").new(icon_deco)
    end
    local info = self.decoList[pos].info
    self.decoIconList[pos]:Start(info, pos, status, nil, nil, touchFunc)
    self.decoIconList[pos]:SelectItem(self.decoPos==pos)
end
-- 当前选择的命格类型
function DecoSetsView:UpdateCurrDecoType()
    self.lbl_type:SetTextStr(DecoSetsMgr.decoSetsCtrl:GetSetName(self.decoType))
end

function DecoSetsView:SetBoxPos(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local btn         = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local lbl_num     = wolf.UnitUIMgr:GetUINode(ui, "lbl_num")
    local img_select  = wolf.UnitUIMgr:GetUINode(ui, "img_select")
    local panel_arrow = wolf.UnitUIMgr:GetUINode(ui, "panel_arrow")
    lbl_num:SetTextStr("san_slg_zn_num_"..index)
    for i = 1, 6 do
        wolf.UnitUIMgr:GetUINode(panel_arrow, tostring(i)):SetVisible(index==i)
    end
    img_select:SetVisible(index==self.decoPos)
    --
    local function SelectDecoPos()
        self.currDecoIdx = nil
        self:SwitchDecoPos(index)
        if self.leftDecoItem then
            self.leftDecoItem:SetVisible(false)
        end
        if self.rightDecoItem then
            self.rightDecoItem:SetVisible(false)
        end
    end
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectDecoPos)
end

function DecoSetsView:SetBoxHeros(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local heroDef = self.heroArray[index]
    --
    local root_node = wolf.UnitUIMgr:GetUINode(ui, "root")
    local hero_icon = wolf.UnitUIMgr:GetUINode(ui, "common_hero_72")
    local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")
    if root_node then
	    local top_btn = UIicon.GetNodeUserInBtnTopEx(hero_icon, true)
	    top_btn:AddChild(root_node)
    end
    local top_btn_node = UIicon.GetNodeUserInBtnTopEx(hero_icon, false)
    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg"):SetVisible(heroDef.army_id ~= 0)
    if heroDef.army_id ~= 0 then
	    local txt_army = string.format(Utils.GetString("hero_avatar_army"), heroDef.army_id)
	    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg/lbl_army"):SetTextStr(txt_army)
    end
    local txt_lv = string.format(Utils.GetString("hero_avatar_lv"), heroDef.lv)
    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_lv_bg/lbl_lv"):SetTextStr(txt_lv)

    img_select:SetVisible(self.heroVid==heroDef.hero_vid)
    local function SelectItem()
        if self.heroVid ~= heroDef.hero_vid then
            self.heroVid = heroDef.hero_vid
            self:GetDressedDecos()
            self.box_heros:RefreshItem()
            if self.rightDecoItem then
                self.rightDecoItem:SetVisible(false)
            end
            if self.leftDecoItem then
                self.leftDecoItem:SetVisible(false)
            end
        end
    end
    UIicon.SetItem(hero_icon, UIicon.HeroCultivateAvatar(heroDef), SelectItem)
    if self.heroVid == heroDef.hero_vid then
        SelectItem()
    elseif self.heroVid == HeroMgr.HERO_VID_NONE and index == 1 then
        SelectItem()
    else
        UIicon.SelectItem(hero_icon, false)
    end
end

function DecoSetsView:SetBoxDecos(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local data = self.decoSets[index]

    local lbl_lv   = wolf.UnitUIMgr:GetUINode(ui, "lbl_lv")
    local lbl_star = wolf.UnitUIMgr:GetUINode(ui, "lbl_star")
    local lbl_name = wolf.UnitUIMgr:GetUINode(ui, "lbl_name")
    local img_select = wolf.UnitUIMgr:GetUINode(ui, "select")
    local icon 	   = wolf.UnitUIMgr:GetUINode(ui, "icon")
    --
    lbl_lv:SetTextStr(data.lv)
    lbl_star:SetTextStr(string.format(Utils.GetString("suits_deco_select_info_3"), data.star))
    lbl_name:SetVisible(nil~=data.champId)
    if data.champId then
        lbl_name:SetTextTemplate("new_"..Utils.GetColorByAptitude(tonumber(Config.tCHAMP_ID[tostring(data.champId)].aptitude)))
        lbl_name:SetTextStr(Config.tCHAMP_ID[tostring(data.champId)].name)
    end
    --
    img_select:SetVisible(self.currDecoIdx==index)
    local function ClickFunc()
        self.currDecoIdx = index
        self:UpdateDecoDetailInfo(data.pos, data)
        self.box_deco:RefreshItem()
    end
    UIicon.SetItem(icon, UIicon.BagItemData(data), ClickFunc)
end

function DecoSetsView:UpdateDecoDetailInfo(pos, data)
    local leftItem = wolf.UnitUIMgr:GetUINode(self.ui, "left")
    local rightItem = wolf.UnitUIMgr:GetUINode(self.ui, "right")
    --
    local status = DecoSetsMgr.decoListCtrl:GetDecoLoadStatus(self.heroVid, pos)
    if 2 == status then
        if self.leftDecoItem then
            self.leftDecoItem:SetVisible(false)
        end
        if not self.rightDecoItem then
            self.rightDecoItem = require("src.app.decoSetsManager.view.DecoItemInfo").new()
            self.rightDecoItem:SetParent(rightItem)
        end
        self.rightDecoItem:Start(data)
        self.rightDecoItem:SetVisible(true)
        local function DressDeco()
            if not data.champId then
                self:DressDeco(data, self.heroVid, pos)
            else
                self:SwitchDeco(data, self.heroVid, pos)
            end
        end
        self.rightDecoItem:SetBtns("bag_item_equip", DressDeco)
    elseif 3 == status then
        if not self.leftDecoItem then
            self.leftDecoItem = require("src.app.decoSetsManager.view.DecoItemInfo").new()
            self.leftDecoItem:SetParent(leftItem)
        end
        local bagVid = DecoSetsMgr.decoListCtrl:GetDecoVid(self.heroVid, pos)
        local decoInfo = DecoSetsMgr.decoSetsCtrl:GetDecoInfoByVid(bagVid)
        self.leftDecoItem:Start(decoInfo)
        self.leftDecoItem:SetVisible(true)
        local function UnLoadDeco()
            self:UnLoadDeco(bagVid, self.heroVid, pos)
        end
        local function DevelopDeco()
            PageMgr.OpenMgr("SuitsMgr", Common.Pack(self.heroVid, pos))
        end
        self.leftDecoItem:SetBtns("suits_attr_info_4", UnLoadDeco, "deco_manager_info_2", DevelopDeco)
        --
        if self.rightDecoItem then
            self.rightDecoItem:SetVisible(false)
        end
        if bagVid ~= data.bagVid then
            if not self.rightDecoItem then
                self.rightDecoItem = require("src.app.decoSetsManager.view.DecoItemInfo").new()
                self.rightDecoItem:SetParent(rightItem)
            end
            self.rightDecoItem:Start(data)
            self.rightDecoItem:SetVisible(true)
            local function ReplaceDeco()
                if not data.champId then
                    self:DressDeco(data, self.heroVid, pos, bagVid)
                else
                    self:SwitchDeco(data, self.heroVid, pos, bagVid)
                end
            end
            self.rightDecoItem:SetBtns("equip_replace_equipment", ReplaceDeco)
        end
    end
end

function DecoSetsView:SwitchDecoPos(pos)
    if self.decoPos == pos then
        self.decoIconList[self.decoPos]:SelectItem(false)
        self.decoPos = nil
    else
        if self.decoPos then
            self.decoIconList[self.decoPos]:SelectItem(false)
        end
        self.decoPos = pos
        self.decoIconList[self.decoPos]:SelectItem(true)
    end
    self.box_pos:RefreshItem()
    self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
    self.box_deco:SetItemNum(#self.decoSets)
end

-- 穿戴命格
function DecoSetsView:DressDeco(data, heroVid, pos, bagVid)
    local heroDef = DecoSetsMgr.heroCtrl:GetHeroDefByVid(heroVid)
    SuitsMgr.DressDeco(data, heroVid, pos, function(isAchive)
        if bagVid then
            DecoSetsMgr.decoSetsCtrl:UnLoadDeco(bagVid)
        end
        DecoSetsMgr.decoSetsCtrl:DressDeco(data.bagVid, heroDef.champ_id, Config.tCHAMP_ID[tostring(heroDef.champ_id)].name, self.heroVid)
        self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
        self:UpdateDeco(pos)
        self.box_deco:RefreshItem()
        if self.rightDecoItem then
            self.rightDecoItem:SetVisible(false)
        end        
        if self.leftDecoItem then
            self.leftDecoItem:SetVisible(false)
        end
    end)
end
-- 卸下名额
function DecoSetsView:UnLoadDeco(bagVid, heroVid, pos)
    SuitsMgr.UnLoadDeco(bagVid, heroVid, pos, function()
        DecoSetsMgr.decoSetsCtrl:UnLoadDeco(bagVid)
        self.decoSets = DecoSetsMgr.decoSetsCtrl:GetDecoListByType(self.decoType, self.decoPos)
        self:UpdateDeco(pos)
        self.box_deco:RefreshItem()
        self.leftDecoItem:SetVisible(false)
    end)
end
-- 交换已穿戴命格
function DecoSetsView:SwitchDeco(data, heroVid, pos, bagVid)
    local heroDef = DecoSetsMgr.heroCtrl:GetHeroDefByVid(heroVid)
    local function CallFunc()
        DecoSetsMgr.decoListCtrl:DelDeconInfo(data.heroVid, pos)
        DecoSetsMgr.decoListCtrl:AddDressDeconInfo(self.heroVid, pos, data)
        if bagVid then
            DecoSetsMgr.decoSetsCtrl:UnLoadDeco(bagVid)
        end
        DecoSetsMgr.decoSetsCtrl:DressDeco(data.bagVid, heroDef.champ_id, Config.tCHAMP_ID[tostring(heroDef.champ_id)].name, self.heroVid)
        self:UpdateDeco(pos)
        self.box_deco:RefreshItem()
        if self.rightDecoItem then
            self.rightDecoItem:SetVisible(false)
        end        
        if self.leftDecoItem then
            self.leftDecoItem:SetVisible(false)
        end
    end
    DecoSetsMgr.SwitchDeco(data.heroVid, heroVid, pos, CallFunc)
end

return DecoSetsView