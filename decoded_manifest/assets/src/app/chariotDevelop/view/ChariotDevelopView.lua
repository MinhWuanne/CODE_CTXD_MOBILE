local ChariotDevelopView = class("ChariotDevelopView")

function ChariotDevelopView:ctor( vid )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chariot_develop.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)

    local back = wolf.UnitUIMgr:GetUINode(self.ui, "back/root/back")
    back:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.CloseMgr()
    end)

	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_tab = wolf.UnitUIMgr:GetUINode(layout,"panel_tab")
    local _tTabText = {"chariot_develop_improve_title", "chariot_develop_upstar_title", "chariot_develop_info_title"}
    self.tab = wolf.UnitUIMgr:GetUINode(panel_tab,"tab")

    local panel_chariots = wolf.UnitUIMgr:GetUINode(layout,"panel_chariots")
    self.box = wolf.UnitUIMgr:GetUINode(panel_chariots,"box_chariot")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        self:ShowChariotItem(event)
    end)
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, function(event)
        self:HideChariot(event)
    end)

    local btn_top = wolf.UnitUIMgr:GetUINode(panel_chariots, "panel_top/btn_top")
    local btn_bottom = wolf.UnitUIMgr:GetUINode(panel_chariots, "panel_bottom/btn_bottom")
    UIHelper.SetBoxLRBtnActive(btn_top, btn_bottom, self.box, 120)
    local btn_que = wolf.UnitUIMgr:GetUINode(panel_chariots, "btn_que")
    btn_que:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("HeroFormationMgr",{0})
    end)

    self.panel_star = wolf.UnitUIMgr:GetUINode(layout,"panel_star")
    self.panel_hero_name = wolf.UnitUIMgr:GetUINode(layout,"panel_hero_name")
    self.img_charior = wolf.UnitUIMgr:GetUINode(layout,"panel_chariot_img/img_chairot")
    self.img_charior_pos = self.img_charior:GetLocalPos()
    self.panel_master_tip = wolf.UnitUIMgr:GetUINode(layout,"panel_master_tip")
    self.panel_master_tip:Hide()
    self.panel_right = wolf.UnitUIMgr:GetUINode(layout,"panel_right")

    local con_panel = wolf.UnitUIMgr:GetUINode(self.panel_right,"con_panel")
    
    self.views = {}
    local idx = #self.views + 1
    local panel = con_panel:GetControlByIndex(idx - 1)
    self.views[idx] = require("src.app.chariotDevelop.view.ChariotDevelopImproveView").new(panel)

    local idx = #self.views + 1
    local panel = con_panel:GetControlByIndex(idx - 1)
    self.views[idx] = require("src.app.chariotDevelop.view.ChariotDevelopUpStarView").new(panel)

    local idx = #self.views + 1
    local panel = con_panel:GetControlByIndex(idx - 1)
    self.views[idx] = require("src.app.chariotDevelop.view.ChariotDevelopInfoView").new(panel)
    self.tab_index = -1
    self.cur_view = nil
    
    self.chariotVid = vid

    -- local btn_chariot = wolf.UnitUIMgr:GetUINode(layout,"btn_chariot")
    -- btn_chariot:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
    --     self:ShowChariotDatailView()
    -- end)
end

function ChariotDevelopView:Destory( )
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function ChariotDevelopView:RefreshView( viewDatas,tab_index,only_refresh_view )
    print("ChariotDevelopView:RefreshView")
    print(tab_index)
    self.chariotVid = self.chariotVid or viewDatas[1].chariotVid

    local data = nil
    local idx = 0
    for i=1,#viewDatas do
        data = viewDatas[i]
        local chariotVid = data.chariotVid
        if chariotVid == self.chariotVid then
            idx = i - 1
            break
        end
    end
    self:UpdateLeft(data)
    self.item_pos = self.item_pos or {}
    if not only_refresh_view then
        self.box:SetItemNum(#viewDatas)
    end
    if idx and ChariotDevelopMgr.defaultType then
        self.box:SetFirstItem(idx)
    end

    self.tab:AddEventLua(Evt.Evt_Core_UI_Tab_Change, function(evt) self:SwitchTab(evt) end)
    if tab_index then
        self.tab:InitTab(tab_index - 1)
    end
end

function ChariotDevelopView:UpdateLeft( chariot_info )
    self.cur_chariot_info = chariot_info
    local name = chariot_info.name
    if chariot_info.lv > 0 then
        name = name .. "+" .. chariot_info.lv
    end
    local lbl_name = wolf.UnitUIMgr:GetUINode(self.panel_hero_name, "lbl_name")
    lbl_name:SetTextStr(name)
    lbl_name:SetTextTemplate("new_" .. Utils.GetColorByAptitude(chariot_info.quality).."2")
    self:UpdateChariotImage(chariot_info)
    local img_juexing = wolf.UnitUIMgr:GetUINode(self.panel_hero_name, "img_juexing")
    -- if chariot_info.star > 0 then
    --     --img_juexing:SetUIState(true)
    --     img_juexing:Show()
    -- else
    --     img_juexing:Hide()
    --     --img_juexing:SetUIState(false)
    -- end
    -- self:UpdateStarPanel(chariot_info.star)
end

function ChariotDevelopView:UpdateChariotImage( info )
    -- Utils.SetChariotBigModeByName( self.img_charior,info.pic )
    self.img_charior:SetLocalPos(self.img_charior_pos)
    local id = ChariotConfig.GetChariotIdByPic(info.pic)
    ChariotConfig.UpdateHeroPic(self.img_charior, id)
end

function ChariotDevelopView:ShowChariotItem( event )
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1

    local hero_def = ChariotDevelopMgr.GetListDataByIndex(index)
    if not hero_def then return end

    local root_node = wolf.UnitUIMgr:GetUINode(ui, "root")
    local hero_icon = wolf.UnitUIMgr:GetUINode(ui, "item")
    local img_chariot = wolf.UnitUIMgr:GetUINode(ui, "img_chariot")
    local anc = img_chariot:GetAnchorPoint()
    local size = img_chariot:GetSize()

    -- if anc.x ~= 0.5 then
    --     img_chariot:SetAnchorPoint(cc.p(0.5,0.5))
        
    -- end

    if hero_def.armyId > 0 then
        RedPointMgr.AddRdEvent("ChariotDevelopMgr",RedPointType.ZhanCheLieBiao, {chariotVid = hero_def.chariotVid}, hero_icon,true)
    end

    local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")

    if root_node then
        local pos = root_node.o_pos or root_node:GetLocalPos()
        root_node.o_pos = pos
        local top_btn = UIicon.GetNodeUserInBtnTopEx(hero_icon, true)
        top_btn:AddChild(root_node)
        root_node:SetLocalPos(cc.p(root_node.o_pos.x, root_node.o_pos.y - 30))
    end
    local top_btn_node = UIicon.GetNodeUserInBtnTopEx(hero_icon, false)

    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg"):SetVisible(hero_def.armyId ~= 0)
    wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg/lbl_army"):SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_army"),hero_def.armyId))
    -- if hero_def.armyId ~= 0 then
    --     local txt_army = string.format(Utils.GetString("hero_avatar_army"), hero_def.armyId)
    --     wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_army_bg/lbl_army"):SetTextStr(txt_army)
    -- end
    -- local txt_lv = string.format(Utils.GetString("hero_avatar_lv"), hero_def.lv)
    -- wolf.UnitUIMgr:GetUINode(top_btn_node, "root/img_lv_bg/lbl_lv"):SetTextStr(txt_lv)


    if self.chariotVid == hero_def.chariotVid then
        img_select:Show()
    else
        img_select:Hide()
    end
    local function SelectItem(requestInfo)
        self:ClearTabRd()
        self:_SelectHero(index,requestInfo)
        -- self.box_switch:SetCurPage(index-1)
    end

    local data = UIicon.ChariotDevelopItemData(hero_def)
    if hero_def.lv > 1 then
        data.name = data.name .. "+" .. hero_def.lv
    end
    UIicon.SetIcon(img_chariot, data.type, data.pic)
    local pos = self.item_pos[img_chariot]
    if not pos then
        self.item_pos[img_chariot] = img_chariot:GetLocalPos()
        pos = self.item_pos[img_chariot]
    end
    if anc.x ~= 0.5 then
        img_chariot:SetAnchorPoint(cc.p(0.5,0.5))
    end
    img_chariot:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    data.pic = ""
    UIicon.SetItem(hero_icon, data, function (requestInfo)
        local chariot_info = ChariotDevelopMgr.GetListDataByIndex(index)
        if self.chariotVid ~= chariot_info.chariotVid then 
            SelectItem(requestInfo)
        end
    end)

    if self.chariotVid == hero_def.chariotVid then
        local playSound = true
        if not self.first_show then
            playSound = false
        end
        self.first_show = false
        self:UpdateLeft(hero_def)
        SelectItem()
    elseif self.chariotVid == HeroMgr.chariotVid_NONE and index == 0 then
        SelectItem()
    else
        UIicon.SelectItem(hero_icon, false)
    end
    -- if hero_def.armyId ~= 0 then
    --     RedPointMgr.AddRdEvent("HeroMgr",RedPointType.YingXiongLieBiao,{heroVid = hero_def.chariotVid},hero_icon)
    -- end
end

function ChariotDevelopView:HideChariot(event)
    local index = event:GetData_int() + 1
    local chariot_def = ChariotDevelopMgr.GetListDataByIndex(index)
    RedPointMgr.ReturnChitRpById(RedPointType.ZhanCheLieBiao,chariot_def.chariotVid)
end


function ChariotDevelopView:_SelectHero( idx,requestInfo )
    -- self:JudgeLockStatus(chariotVid)
    local chariot_info = ChariotDevelopMgr.GetListDataByIndex(idx)
    if self.chariotVid == chariot_info.chariotVid then return end
    -- RedPointMgr.ClearPageRp("HeroMgr")
    self.chariotVid = chariot_info.chariotVid
    self:UpdateLeft(chariot_info)
    -- local hero_def = HeroMgr.heroCtrl:GetHeroDefByVid(chariotVid)
    -- if chariot_info.armyId ~= 0 then
    --     self:RegistTabRp()
    -- end
    -- local scr = self.box:GetCurScroll()
    self.box:RefreshItem()
    -- self.box:SetCurScroll(scr,false)
    if requestInfo then
        self:SwitchView()
    else
        self:RefreshTabRd()
    end
    -- PageMgr.SetMgrStartArags("HeroMgr",Common.Pack(self.chariotVid, self.tab_index))
end

function ChariotDevelopView:SwitchTab( evt )
    local idx = evt:GetData_int()
    if self.tab_index == idx then
        return
    end
    self:ClearTabRd()
    self.tab_index = idx
    self:SwitchView(idx)
end

function ChariotDevelopView:SwitchView( idx )
    idx = idx or self.tab_index
    if self.cur_view then
        self.cur_view:Over()
    end
    self.cur_view = self.views[idx + 1]
    ChariotDevelopMgr.TryToLoadSubViewInfo(self.chariotVid,idx + 1)
    -- local img_bg1 = wolf.UnitUIMgr:GetUINode(self.panel_right,"img_bg1")
    -- if idx > 0 then
    --     img_bg1:Hide()
    -- else
    --     img_bg1:Show()
    -- end
end

function ChariotDevelopView:RefreshSubView( viewInfo )
    self.cur_view:ClearDirty()
    self.cur_view:Start(viewInfo)
    local con_panel = wolf.UnitUIMgr:GetUINode(self.panel_right,"con_panel")
    con_panel:SetIndex(self.tab_index)
    self:RefreshTabRd()
end

function ChariotDevelopView:ShowChariotDatailView( )
    self.cur_view:ShowChariotDatailView()
end

function ChariotDevelopView:RemoveAllSubView(  )
    if self.cur_view then
        self.cur_view:Over()
    end

    for i=1,#self.views do
        local view = self.views[i]
        view:Destory()
    end
    self.views = {}
end

function ChariotDevelopView:ShowFightChange( change )
    local total = ValueModify.GetValue(ValueModify.type.player_fight)
    local tiptable = {
        title = "",     -- title，如强化成功等
        sub_title = "", -- 如：提升6级等
        fightPower = total,
        fp_add = change,     -- 战力增量
        attrs = {       -- 属性变化
            att = 0,
            def = 0,
            maxHp = 0,
        },

        --
        onlyfp = true, -- 只显示战力
        TipsType = 1,   -- 飘字类型（1：普通  2：大师、连锁达成等）

        -- 
        attr_pos = "fp_mid_pt",
        fp_pos  = "fp_mid_pt",
        sp_disapear = false, -- 属性是否播特定动画
        sp_target_pos = cc.p(0, 0), -- 属性目标世界坐标
        callback = function() end,
    }

    TipsMgr.AddTips(tiptable)
end

function ChariotDevelopView:ShowTip( data )
    
    local total = ValueModify.GetValue(ValueModify.type.player_fight)
    local tiptable = {
        title = data.title,     -- title，如强化成功等
        sub_title = data.sub_title or " ", -- 如：提升6级等
        fightPower = total,
        fp_add = data.change or 0,     -- 战力增量
        attrs = {       -- 属性变化
            att = data.att,
            def = data.def,
            maxHp = data.maxHp,
        },

        --
        onlyfp = false, -- 只显示战力
        TipsType = 1,   -- 飘字类型（1：普通  2：大师、连锁达成等）

        -- 
        attr_pos  = "attr_mid_pt",
        fp_pos  = "fp_mid_pt",
        sp_disapear = false, -- 属性是否播特定动画
        sp_target_pos = cc.p(0, 0), -- 属性目标世界坐标
        callback = data.back,
    }
    TipsMgr.AddTips(tiptable)
end

function ChariotDevelopView:ShowTipsByStatue( statue,diamonds,extern,times )
    -- self:HideRewards()
    local func = nil
    local tips  = nil
    local extern_tips = nil
    local btnStr = nil
    local idx = WorkShopMgr.GetCastIdx()
    if statue == 2 then
        tips = Utils.GenerateHtmlStr({"sacrifice_tip_charge", "new_common", 35})
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_charge")
        PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips))
    elseif statue == 1 then
        local cost = diamonds
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
        func = function ( ... )
            WorkShopMgr.SetDefaultBuyType(true)
            WorkShopMgr.TryToCasting(idx,times)

            -- 引导强制关闭
            if GuideMgr.curpid == GuideRes.JsClick or GuideMgr.curpid == GuideRes.JsComfirm then
                GuideMgr.CheckClose(true)
            end
        end
        tips = Common.DialogBox_Str(
                "chariot_cast_tip_front", 
                Common.DialogBox_pic(12, cost))
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("  ", tips, nil--[[txt2]], btnStr, func))
    else
        local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
        btnStr = wolf.TranslateMgr:GetInstance():GetText("sacrifice_show_vip")
        func = function (  )
            wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
                PageMgr.OpenMgr("ChargeMgr",{ChargeMgr.types.Vip})
            end, 0.25, true)
            -- self:HideTips()
        end
        local titles = {"chariot_cast_normal_title","chariot_cast_supper_title"}
        if vipLevel < 7 then

            local title = titles[idx]

            tips = Utils.GenerateHtmlStr(
                {"chariot_cast_vip_tip_1","new_common",25},
                {"chariot_cast_vip","new_ts4",25},
                {tostring(vipLevel), "new_ts4", 25},
                {"，"..wolf.TranslateMgr:GetInstance():GetText(title), "new_common", 25},
                {"chariot_cast_vip_tip_2", "new_common", 25},
                {tostring(extern.cur), "new_ts4", 25},
                {"sacrifice_vip_tip_3", "new_common", 25}
            )

            extern_tips = Utils.GenerateHtmlStr(
                {"chariot_cast_vip_tip_4", "new_common", 25},
                {"chariot_cast_vip", "new_ts2", 25},
                {tostring(vipLevel + 1), "new_ts2", 25},
                {"chariot_cast_vip_tip_5", "new_common", 25},
                {tostring(extern.next),"new_ts2", 25},
                {"chariot_cast_vip_tip_3", "new_common", 25}
                )
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack(title, tips, extern_tips--[[txt2]], btnStr, func))
        else
            tips = Utils.GenerateHtmlStr(
                {title, "new_common", 35},
                {"sacrifice_vip_limit_tip", "new_common", 35}
                )
            btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("  ", tips, nil--[[txt2]]))
        end
    end
end


function ChariotDevelopView:RefreshTabRd()
    RedPointMgr.AddRdEvent("ChariotDevelopMgr",RedPointType.ZhanCheShengJi, {chariotVid = self.cur_chariot_info.chariotVid}, self.tab:GetTabControl(0),true)
    RedPointMgr.AddRdEvent("ChariotDevelopMgr",RedPointType.ZhanCheShengPin, {chariotVid = self.cur_chariot_info.chariotVid}, self.tab:GetTabControl(1),true)
end

function ChariotDevelopView:ClearTabRd()
    print('self.cur_chariot_info.chariotVid'..self.cur_chariot_info.chariotVid)
    RedPointMgr.ReturnChitRpById(RedPointType.ZhanCheShengJi, self.cur_chariot_info.chariotVid)
    RedPointMgr.ReturnChitRpById(RedPointType.ZhanCheShengPin, self.cur_chariot_info.chariotVid)
end

return ChariotDevelopView