local WorkShopView = class("WorkShopView")

function WorkShopView:ctor( )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/chariot_cast.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_normal = wolf.UnitUIMgr:GetUINode(layout,"panel_normal")

    local panel_btns = wolf.UnitUIMgr:GetUINode(panel_normal,"panel_btns")
    panel_btns:Hide()

    local panel_supper = wolf.UnitUIMgr:GetUINode(layout,"panel_supper")

    local panel_cast_mach = wolf.UnitUIMgr:GetUINode(panel_supper,"panel_cast_mach")
    local img_top = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_top")
    self.top_pos = img_top:GetLocalPos()

    local img_mid = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_mid")
    self.mid_pos = img_mid:GetLocalPos()

    local img_bottom = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_bottom")
    self.btm_pos = img_bottom:GetLocalPos()

    local rich_tip = wolf.UnitUIMgr:GetUINode(panel_supper,"rich_tip")
    local texts = Utils.CombinationRichText("chariot_cast_supper_tip",{temp = "new_common",size = 24},
                Utils.CombinationRichText("chariot_cast_supper_text",{temp = "new_ts1",size = 24})
                )
    rich_tip:SetTextStr(texts)

    local panel_btns = wolf.UnitUIMgr:GetUINode(panel_supper,"panel_btns")
    panel_btns:Hide()
    local btn_que = wolf.UnitUIMgr:GetUINode(layout,"btn_que")
    btn_que:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenMgr("ChariotQueMgr")
    end)
    self.panel_reward = wolf.UnitUIMgr:GetUINode(self.ui,"Layout_red/panel_reward")
    --
    GuideMgr.CheckShow()
end

function WorkShopView:Destory( )
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
	wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function WorkShopView:RefreshView( viewDatas )
    local panels = {}
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_normal = wolf.UnitUIMgr:GetUINode(layout,"panel_normal")
    local panel_btns = wolf.UnitUIMgr:GetUINode(panel_normal,"panel_btns")
    panels[1] = panel_btns
    local panel_supper = wolf.UnitUIMgr:GetUINode(layout,"panel_supper")
    local panel_btns = wolf.UnitUIMgr:GetUINode(panel_supper,"panel_btns")
    panels[2] = panel_btns
    local roots = {panel_normal,panel_supper}
    local panel = nil
    local data = nil
    local texts = {"chariot_cast_normal_left_tip","chariot_cast_supper_left_tip"}
    for i=1,2 do
        data = viewDatas[i]
        panel = panels[i]
        local btn = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_1/btn_cast")
            UIbtn.MakeBtn(btn, "chariot_cast_once_"..i, function()
                WorkShopMgr.TryToCasting(i,1)
        end)

        local img_diamond_bg = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_1/img_diamond_bg")
        local label_free     = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"label_free")
        local img_diamond    = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"img_diamond")
        local label_value    = wolf.UnitUIMgr:GetUINode(img_diamond,"label_value")
        if data.freeNum > 0 then
            label_free:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1") .." "..tostring(data.freeNum))
            label_free:Show()
            img_diamond:Hide()
        else
            label_value:SetTextStr(tostring(data.diamond))
            label_free:Hide()
            img_diamond:Show()
        end
        local left = data.vipMaxNum + data.freeNum - data.buyNum
        local mulit = math.min(left,5)
        local btn_text = string.format(wolf.TranslateMgr:GetInstance():GetText("chariot_cast_multi_"..i),Utils.GetNumTexts(mulit))
        local btn = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_2/btn_cast")
            UIbtn.MakeBtn(btn, btn_text, function()
                WorkShopMgr.TryToCasting(i,mulit)
        end)

        local img_diamond_bg = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_2/img_diamond_bg")
        local label_free     = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"label_free")
        local img_diamond    = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"img_diamond")
        local label_value    = wolf.UnitUIMgr:GetUINode(img_diamond,"label_value")
        label_value:SetTextStr(tostring(data.fivePrayCost))
        label_free:Hide()
        img_diamond:Show()
        self:SetBtns(panel,left)

        local left_text = string.format(wolf.TranslateMgr:GetInstance():GetText(texts[i]),left)
        local label_left = wolf.UnitUIMgr:GetUINode(roots[i],"label_left")
        label_left:SetTextStr(left_text)
    end

    self:ShowSuperNormalAction()
end


function WorkShopView:SetBtns( panel,left )
    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
    local panel_btn_1 = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_1")
    local panel_btn_2 = wolf.UnitUIMgr:GetUINode(panel,"panel_btn_2")
    local size = panel:GetSize()
    if vipLevel > 5 and left > 1 then
        panel_btn_1:SetLocalPos(cc.p(0,panel_btn_1:GetLocalPos().y))
        panel_btn_2:SetLocalPos(cc.p(size.x - panel_btn_2:GetSize().x, panel_btn_1:GetLocalPos().y))
        panel_btn_2:Show()
    else
        panel_btn_1:SetLocalPos(cc.p(size.x / 2 - panel_btn_1:GetSize().x / 2,panel_btn_1:GetLocalPos().y))
        panel_btn_2:Hide()
    end
    panel:Show()
end

function WorkShopView:ShowSuperNormalAction(  )
    self:StopSuperNormalAction()
    local panel_supper = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_supper")
    local panel_cast_mach = wolf.UnitUIMgr:GetUINode(panel_supper,"panel_cast_mach")
    local img_top = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_top")
    self:UpAndDown(img_top,16,4)

    local img_mid = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_mid")
    self:UpAndDown(img_mid,10,1.6)
end

function WorkShopView:UpAndDown( node ,offset,duration )
    local pos = node:GetLocalPos()
    local up = cc.p(pos.x,pos.y + offset)
    local down = cc.p(pos.x,pos.y - offset)

    local move = wolf.DoMoveTo:Create(duration,up)
    local reverse = wolf.DoMoveTo:Create(duration, down)
    local easeMoveAction1 = wolf.DoEaseInOut:Create(move, 2)
    local easeMoveAction2 = wolf.DoEaseInOut:Create(reverse, 2)
    local sequence = wolf.DoSequence:Create(easeMoveAction1, easeMoveAction2)
    local actionRoot = wolf.DoRepeatForever:Create(sequence)
    node:RunAction(actionRoot)
end

function WorkShopView:StopSuperNormalAction(  )
    local panel_supper = wolf.UnitUIMgr:GetUINode(self.ui,"Layout/panel_supper")
    local panel_cast_mach = wolf.UnitUIMgr:GetUINode(panel_supper,"panel_cast_mach")
    local img_top = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_top")
    img_top:SetLocalPos(cc.p(self.top_pos))
    img_top:RemoveAllAction()

    local img_mid = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_mid")
    img_mid:SetLocalPos(cc.p(self.mid_pos))
    img_mid:RemoveAllAction()

    local img_bottom = wolf.UnitUIMgr:GetUINode(panel_cast_mach,"img_bottom")
    img_bottom:SetLocalPos(cc.p(self.btm_pos))
    img_bottom:RemoveAllAction()
end

function WorkShopView:OpenSelectsView( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_chariot = wolf.UnitUIMgr:GetUINode(layout, "panel_chariot")
    datas = datas.list
    local _datas = {}
    for i=1,#datas do
        local data = datas[i].groupInfo
        data.notOpenedReason = datas[i].notOpenedReason
        data.needNum = datas[i].needNum
        _datas[#_datas + 1] = data
    end
    
    local function calBack ( selects )
        if not selects[1] then
            return
        end
        local idx = selects[1] + 1
        local chip_id = datas[idx].id
        WorkShopMgr.TryToChangeChip( chip_id )
    end

    PageMgr.OpenView("src.app.workshop.view.WorkShopSelectView", Common.Pack(_datas, 1, nil,calBack,"chariot_cast_select_title","chariot_cast_select_view_tip","chariot_cast_select_tip"))

    -- PageMgr.OpenView("src.app.workshop.view.WorkShopSelectView", {datas,nil,1}, Common.Pack(panel_chariot))
end

function WorkShopView:ShowRewards( rewards )
    -- local index = SacrificeMgr.GetPrayIdx()
    -- local datas  = SacrificeMgr.dataMgr:GetListDatas()
    -- local data = datas[index]

    -- local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    -- local panel_tips = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    -- local tip_label = wolf.UnitUIMgr:GetUINode(layout,"panel_tips/label_tips")
    -- --"今日"..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)).."剩余"..(data.vipMaxNum + data.freeNum - data.prayNum).."次"
    -- self.left_times = data.vipMaxNum + data.freeNum - data.prayNum
    -- local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_tip"),wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)),self.left_times)
    -- tip_label:SetTextStr(texts)
    local function btn_fuc( times , force )
        WorkShopMgr.TryToCasting(nil,times)
    end
    local function cost_func( idx,times )
        times = times or 1
        local _,cost,freeNum = WorkShopMgr.CheckCost(idx,times,true)
        return cost,freeNum
    end
    local left = WorkShopMgr.GetLeftTimes()
    PageMgr.OpenView("src.app.sacrifice.view.SacrificeRewardsView",{rewards,btn_fuc,left,cost_func},{self.panel_reward})
end

function WorkShopView:ShowTipsByStatue( statue,diamonds,extern,times,idx )
    -- self:HideRewards()
    print("WorkShopView")
    print(statue)
    local func = nil
    local tips  = nil
    local extern_tips = nil
    local btnStr = nil
    local idx = WorkShopMgr.GetCastIdx()
    if statue == 2 then
        func = WorkShopMgr.ShowVIPView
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
        if extern.next ~= extern.cur then
            local title = titles[idx]
            print("ShowTipsByStatue")
            print(extern)
            -- tips = Utils.GenerateHtmlStr(
            --     {"chariot_cast_vip_tip_1","new_common",25},
            --     {"chariot_cast_vip","new_ts4",25},
            --     {tostring(vipLevel), "new_ts4", 25},
            --     {"，"..wolf.TranslateMgr:GetInstance():GetText(title), "new_common", 25},
            --     {"chariot_cast_vip_tip_2", "new_common", 25},
            --     {tostring(extern.cur), "new_ts4", 25},
            --     {"sacrifice_vip_tip_3", "new_common", 25}
            -- )

            -- extern_tips = Utils.GenerateHtmlStr(
            --     {"chariot_cast_vip_tip_4", "new_common", 25},
            --     {"chariot_cast_vip", "new_ts2", 25},
            --     {tostring(extern.next_lv), "new_ts2", 25},
            --     {"chariot_cast_vip_tip_5", "new_common", 25},
            --     {title, "new_common", 25},
            --     {tostring(extern.next),"new_ts2", 25},
            --     {"chariot_cast_vip_tip_3", "new_common", 25}
            --     )
            tips = Utils.CombinationRichText("chariot_cast_vip1",{temp = "new_common",size = 24},
                Utils.CombinationRichText(tostring(vipLevel),{temp = "new_ts4",size = 24}),
                Utils.CombinationRichText(title,{temp = "new_common",size = 24}),
                Utils.CombinationRichText(extern.cur,{temp = "new_ts4",size = 24})
                )

            extern_tips = Utils.CombinationRichText("chariot_cast_vip2",{temp = "new_common",size = 24},
                Utils.CombinationRichText(extern.next_lv,{temp = "new_ts2",size = 24}),
                Utils.CombinationRichText(title,{temp = "new_common",size = 24}),
                Utils.CombinationRichText(extern.next,{temp = "new_ts2",size = 24})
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

return WorkShopView