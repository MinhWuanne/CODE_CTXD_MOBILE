local UIMainMore = class("UIMainMore")

local array_btns = {}

function UIMainMore:ctor(ui)
    self.panel_more    = wolf.UnitUIMgr:GetUINode(ui, "Layout_bottom_right_more/panel/panel_more")
    self.panel_more_bg = wolf.UnitUIMgr:GetUINode(self.panel_more, "image_bg")
    self.panel_box_btn = wolf.UnitUIMgr:GetUINode(self.panel_more, "Box_Btn")
    self.panel_more_ex = wolf.UnitUIMgr:GetUINode(ui, "Layout_bottom_right/panel/panel_more")
    self.btn_more      = wolf.UnitUIMgr:GetUINode(ui, "Layout_bottom_right/panel/panel_btn/img_notch_2/btn_more")
    --
    self.type = nil
    --
    TouchEffect.AddTouchFunc(Touch.press, "UIMainMore", function (x, y)
        self:_OnTouchPress(x, y)
    end)
end

function UIMainMore:CheckBtns( )
    array_btns = {}
    local temp = {
        {
            unlock = UnLock.BAG,
            level = nil,
            red_point = RedPointType.BeiBao,
            name = "title_beibao",
            img = "btn_shijie_beibao",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("BagMgr", Common.Pack(BagMgr.TabType.Type_All, nil)) end
        },
        {
            unlock = nil,
            level = 11,
            red_point = nil,
            name = "title_paihangbang",
            img = "btn_shijie_paihang",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("PlayerRankMgr", Common.Pack(nil)) end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "title_powerUp",
            img = "btn_icon_woyaobianqiang",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("PowerAccessMgr", Common.Pack(0, 0)) end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "kirin_court",
            img = "btn_icon_qilinge",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("KirinCourtMgr", Common.Pack(nil)) end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "arena_kf_fight_shop",
            img = "icon_shengji_shangdian",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().CrossServiceArena})) end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "nation_task_title",
            img = "btn_icon_guojiazhanbao",
            enable = true,
            func = function ( ... ) MainUI.ShowTaskView() end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "arena_fight_shop",
            img = "icon_shengji_shangdian",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().GloryStore})) end
        },
        {
            unlock = nil,
            level = 1,
            red_point = nil,
            name = "arenaCelebrate_detail_btn_info_3",
            img = "icon_shengji_shangdian",
            enable = true,
            func = function ( ... ) PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().ArenaCelebrateStore})) end
        },
        {
            unlock = nil,
            level = 55,
            red_point = nil,
            name = "uncharted_store",
            img = "icon_shengji_shangdian",
            enable = VersionMgr.IsEnable(VersionMgr.FuncEnum.MINGGE),
            func = function ( ... ) PageMgr.OpenMgr("StoreMgr", Common.Pack({StoreMgr.GetAllStoreType().GreenSuits})) end
        },
    }

    for i=1,#temp do
        local item = temp[i]
        if item.enable then
            array_btns[#array_btns + 1] = item
        end
    end
    self:_SetButtonBox()
end

function UIMainMore:Start(mgr_type)
    self:CheckBtns()
    if mgr_type == "WorldMgr" or mgr_type == "CapitalMgr" or mgr_type == "EptMgr" or "CFTMgr" == mgr_type or "QMXMgr" == mgr_type then
        self.panel_box_btn:SetItemNum(#array_btns)
    end
    self.type = mgr_type
end

function UIMainMore:Over()
    TouchEffect.RemoveTouchFunc(Touch.press, "UIMainMore")
end

function UIMainMore:Intent()
    self.panel_box_btn:SetItemNum(#array_btns)
end

function UIMainMore:TryShow()
    if self.panel_more:IsVisible() then
        self.panel_more:Hide()
        self.panel_more_ex:Hide()
    else
        self.panel_more:Show()
        self.panel_more_ex:Show()
    end
end

function UIMainMore:_OnTouchPress(x, y)
    if self.panel_more:IsVisible() then
        local rect_more = self.panel_more_bg:GetAABBRect()
        local rect_btn = self.btn_more:GetAABBRect()
        if  (x >= rect_more.x and x <= (rect_more.x + rect_more.w) and y >= rect_more.y and y <= (rect_more.y + rect_more.h))
         or (x >= rect_btn.x and x <= (rect_btn.x + rect_btn.w)  and y >= rect_btn.y and y <= (rect_btn.y + rect_btn.h)) then
            -- do nothing.
        else
            self.panel_more:Hide()
            self.panel_more_ex:Hide()
        end
    end
end

function UIMainMore:_SetButtonBox()
    local array_btn_count = #array_btns
    local box_size = {w =  116,  h = 106}
    local box_pos  = {x1 = -550, x2 = -570, y1 = 158, y2 = 143}
    --
    if     array_btn_count <= 1 then
        box_size.w = box_size.w
        box_size.h = box_size.h
        box_pos.x1 = -173
        box_pos.x2 = -192
    elseif array_btn_count <= 5 then
        box_size.w = box_size.w * array_btn_count
        box_size.h = box_size.h
        box_pos.x1 = box_pos.x1 + 580 - box_size.w
        box_pos.x2 = box_pos.x1 - 20
    elseif array_btn_count <= 10 then
        if array_btn_count%2 == 0 then
            box_size.w = box_size.w * math.floor(array_btn_count / 2)
        else
            box_size.w = box_size.w * (math.floor(array_btn_count / 2) + 1)
        end
        box_size.h = box_size.h * 2
        box_pos.x1 = box_pos.x1 + 580 - box_size.w
        box_pos.x2 = box_pos.x1 - 20
    else
        box_size.w = box_size.w * 5
        if array_btn_count%5 == 0 then
            box_size.h = box_size.h * math.floor(array_btn_count / 5)
        else
            box_size.h = box_size.h * (math.floor(array_btn_count / 5) + 1)
        end
        box_pos.x1 = box_pos.x1
        box_pos.x2 = box_pos.x2
    end
    --
    UIHelper.SetUISize(self.panel_box_btn, box_size.w,      box_size.h)
    self.panel_box_btn:SetLocalPos(cc.p(box_pos.x1, box_pos.y1))

    UIHelper.SetUISize(self.panel_more_bg, box_size.w + 42, box_size.h + 24)
    self.panel_more_bg:SetLocalPos(cc.p(box_pos.x2, box_pos.y2))
    --
    self.panel_box_btn:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local objectData = event:GetData_object()
        local index = objectData:GetIndex() + 1
        local item = objectData:GetUIControl()

        self:_UpdateButtonItem(item, index)
    end)
end

function UIMainMore:_UpdateButtonItem(item, index)
    local info = array_btns[index]

    if info ~= nil then
        local function DoClickBtn( ... )
            if info.level ~= nil and ValueModify.GetValue(ValueModify.type.player_lv) < info.level then
                local tips_text = string.format(wolf.TranslateMgr:GetInstance():GetText("func_locked_by_level"), tostring(info.level)) 
                MessageInfo.ShowMsgError(tips_text)
            else
                self.panel_more:Hide()
                self.panel_more_ex:Hide()
                info.func()
            end
        end
        wolf.UnitUIMgr:GetUINode(item, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, DoClickBtn)
        wolf.UnitUIMgr:GetUINode(item, "btn/name"):SetTextStr(info.name)
        wolf.UnitUIMgr:GetUINode(item, "btn/img"):SetImageInfo(info.img)
        --
        if info.unlock ~= nil then
            UnLockMgr.AddBtnEventLua(wolf.UnitUIMgr:GetUINode(item, "btn"), info.unlock, DoClickBtn, UnLockMgr.CR, false)
        end
        --
        if info.red_point ~= nil then
            RedPointMgr.AddRdEvent(self.type, info.red_point, {}, item,true)
        end
    end
end

return UIMainMore
