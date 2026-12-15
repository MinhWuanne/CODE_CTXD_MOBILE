local flag_color = {"lv","zi","cheng","lan","lanlv","hong"}
local text_color = {"green","purple","orange","blue","lanlv","red"}
local SacrificeView = class("SacrificeView")

-- function crateSacrificeView(  )
-- 	return SacrificeView.new()
-- end

local cost_num = nil

function SacrificeView:ctor(is_sky)
    Utils.DebugLog("Sacrifice","SacrificeView:ctor()")
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/sacrifice.layout",true)
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
	local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
	layout:Hide()
    self.effects_configs = require "src.app.sacrifice.model.SacrificeEffectsConfig"
	local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")

    rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Active, function(...)
    	self:ShowSacrificeItem(...)
    end)
    rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_UnActive, function(evt)
        self:HideBottomTips()
        self:HideBoxEffects(evt:GetData_object():GetUIControl())
    end)

    local function PanelShow( evt )
        local obj   = evt:GetData_object()
        local index = obj:GetIndex()
        local key   = obj:GetKey()
        local item  = obj:GetUIControl()
        self:ShowItem(item, index, key)
    end

    rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_C, PanelShow)
    rotary:AddEventLua(Evt.Evt_Core_UI_RotaryCard_Item_Show_NC, PanelShow)

    local tip_label = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    tip_label:Hide()
    local btn = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice")
    UIbtn.MakeBtn(btn, "sacrifice_pray_btn_label", function ( ... )
        SacrificeMgr.TryToPray()
    end)

    local btn = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice_five")
    local btn_str = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_btn_five_label"),Utils.GetNumTexts( 5 ))
    UIbtn.MakeBtn(btn, btn_str, function ( ... )
        SacrificeMgr.TryToPray(5)
    end)
    btn:Hide()
    wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_five_bg"):Hide()
    wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice/panel_reward"):Hide()
    self:HideRewardEffects()
    self.left_times = 5

    if is_sky then
        local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg")
        local img_bg_sky = wolf.UnitUIMgr:GetUINode(layout, "img_bg_sky")
        img_bg_sky:Show()
        local img_bg_earth = wolf.UnitUIMgr:GetUINode(layout, "img_bg_earth")
        img_bg_earth:Hide()
    end

end

function SacrificeView:Destory(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.tip_ui)
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function SacrificeView:TurnToPrayByIdx( type )
    local idx = SacrificeMgr.dataMgr:GetIdxByPrayType(type) - 1
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    local count = rotary:GetLogicNum()
    rotary:SetActiveItem(idx,true)
    -- if is_turn then
    --     rotary:SetActiveItem(count,true)
    --     rotary:SetActiveItem(3,true)
    -- end
end
                


function SacrificeView:RefreshViewByDatas( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    self:ResetSacrificeItem(true,datas)
    
    layout:Show()
end

function SacrificeView:ResetSacrificeItem( isSetNum ,datas)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    local item_num = math.min(6,#datas)
    rotary:SetItemNum(item_num)
    if isSetNum then
        rotary:SetLogicNum(#datas)
    else
        for idx=0,item_num - 1 do
            item = rotary:GetItem(idx)
            self:ShowItem(item,idx)
        end
    end
end

function SacrificeView:ShowItem(ui, idx, key)
    local data = SacrificeMgr.GetDataByIdx( idx + 1 )
    local img = nil
    local label_name = nil
    local item = nil
    local label = nil

    local real_idx = 0
    local img_name = nil
    local pos = nil
    local size = nil
    local btn = nil
    local flag_name = nil
    local text_type = nil
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    item = ui
    size = item:GetSize()
    img = wolf.UnitUIMgr:GetUINode(item,"img_box")
    label_name = wolf.UnitUIMgr:GetUINode(item,"label_name")
    img_name = "pray_btn_"..data.type
    local scale = 1.0

    if idx == 6 then
        scale = 0.8
    end

    label_name:SetTextStr("sacrifice_pray_type_name_"..data.type)
    img:SetImageInfo(img_name)
    img:SetLocalScale(cc.p(scale,scale))
    img:SetLocalPos(cc.p(size.x / 2 - img:GetSize().x / 2 * img:GetLocalScale().x, img:GetLocalPos().y))

    -- label = wolf.UnitUIMgr:GetUINode(item,"img_name")
    -- label:SetImageInfo(names[idx + 1])

    self:HideBoxEffects(item)

    btn = wolf.UnitUIMgr:GetUINode(item,"btn_click")
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function(...)
        local cur_idx, cur_key = SacrificeMgr.GetPrayIdx()
        if not key or cur_key == key then
            return
        end
        rotary:SetActiveItem(key)
        self:HideBottomTips()
    end)

    local limit = SacrificeMgr.CheckIsOpen(idx + 1)
    if not limit then
        item:SetUIState(true)
    else
        item:SetUIState(false)
    end


    local img_red = wolf.UnitUIMgr:GetUINode(item,"img_red")
    img_red:Show()
    if SacrificeMgr.GetCostByIdx( idx + 1 ) > 0 or not SacrificeMgr.CheckIsOpen( idx + 1) then
        img_red:Hide()
    end
end

function SacrificeView:RefreshRed( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    local item_num = rotary:GetItemNum()
    for idx=0,item_num - 1 do
        local item = rotary:GetItem(idx)
        local img_red = wolf.UnitUIMgr:GetUINode(item,"img_red")
        img_red:Show()
        if SacrificeMgr.GetCostByIdx( idx + 1 ) > 0 or not SacrificeMgr.CheckIsOpen( idx + 1) then
            img_red:Hide()
        end
    end
end

function SacrificeView:ShowSacrificeItem( event)
    
    
    local index = nil
    local key = nil
    if event then
        local objectData = event:GetData_object()
        index = objectData:GetIndex() + 1
        key = objectData:GetKey()
    else
        index,key = SacrificeMgr.GetPrayIdx()
    end
    if index < 1 then
        return
    end
    -- print(index)
    Utils.DebugLog("Sacrifice","SacrificeView:ShowSacrificeItem")
    Utils.DebugLog("Sacrifice",index)
    print("@@@@@@@@@@@@@ShowSacrificeItem@@@@@@@@@@@@@@@@@@@@@@")
    print(index)
    SacrificeMgr.SetPrayIdx(index,key)

    -- self:ResetSacrificeItem()
    --改变对应item的titleBg的图片
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    local item = rotary:GetItem(key)

    self:ShowBoxEffects(item)

    local datas  = SacrificeMgr.dataMgr:GetListDatas()
    local data = datas[index]

    local panel_tips = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    local tip_label = wolf.UnitUIMgr:GetUINode(layout,"panel_tips/label_tips")
    --"今日"..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)).."剩余"..(data.vipMaxNum + data.freeNum - data.prayNum).."次"
    self.left_times = data.vipMaxNum + data.freeNum - data.prayNum
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_tip"),wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..data.type),tostring(self.left_times))
    tip_label:SetTextStr(texts)
    panel_tips:Show()

    local pos = panel_tips:GetLocalPos()
    local panel_btn = wolf.UnitUIMgr:GetUINode(layout,"panel_btn")
    local panal_limit = wolf.UnitUIMgr:GetUINode(layout,"panel_limit")
    local limit = SacrificeMgr.CheckIsOpen()
    if not limit then
        panal_limit:Hide()
        pos.y = -360
        panel_btn:Show()
    else
        local label = wolf.UnitUIMgr:GetUINode(panal_limit,"label")
        label:SetTextStr(limit)
        panal_limit:Show()
        pos.y = -350
        panel_btn:Hide()
    end
    --所需的元宝花费提示
    self:ChangeCostTip()
    panel_tips:SetLocalPos(pos)
end

function SacrificeView:ChangeCostTip( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local cost,freeNum = SacrificeMgr.GetCostByIdx()
    local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
    local img_diamond_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_bg")
    img_diamond_bg:SetLocalPos(cc.p(594,img_diamond_bg:GetLocalPos().y))
    local btns_sacrifice = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice")
    btns_sacrifice:SetLocalPos(cc.p(605,btns_sacrifice:GetLocalPos().y))
    local img_diamond = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_bg/img_diamond")
    local label = nil
    if cost == 0 then
        label = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_bg/label_free")
        label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1") .." "..tostring(freeNum))
        label:Show()
        img_diamond:Hide()
    else
        label = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_bg/img_diamond/label_value")
        label:SetTextStr(tostring(cost))

        if cost > ValueModify.GetValue(ValueModify.type.diamond) then
            label:SetTextColor(cc.c4b(255, 10, 10, 255))
        else
            label:SetTextColor(cc.c4b(255, 255, 255, 255))
        end

        img_diamond:Show()
        label = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_bg/label_free")
        label:Hide()
    end

    local times = math.min(5,self.left_times)
    if vipLevel > 5 and times > 1 then
        
        img_diamond_bg:SetLocalPos(cc.p(514,img_diamond_bg:GetLocalPos().y))
        btns_sacrifice:SetLocalPos(cc.p(520,btns_sacrifice:GetLocalPos().y)) 
        img_diamond_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_five_bg")
        img_diamond_bg:Show()
        btns_sacrifice = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice_five")
        btns_sacrifice:Show()
        img_diamond = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"img_diamond")
        cost,freeNum = SacrificeMgr.GetCostByIdx(nil,times)

        if cost == 0 then
            label = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"label_free")
            label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1") .." "..tostring(freeNum))
            label:Show()
            img_diamond:Hide()
        else
            label = wolf.UnitUIMgr:GetUINode(img_diamond,"label_value")
            label:SetTextStr(tostring(cost))

            if cost > ValueModify.GetValue(ValueModify.type.diamond) then
                label:SetTextColor(cc.c4b(255, 10, 10, 255))
            else
                label:SetTextColor(cc.c4b(255, 255, 255, 255))
            end

            img_diamond:Show()
            label = wolf.UnitUIMgr:GetUINode(img_diamond_bg,"label_free")
            label:Hide()
        end

        local btn = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice_five")
        local btn_str = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_btn_five_label"),Utils.GetNumTexts( times ))
        UIbtn.MakeBtn(btn, btn_str, function ( ... )
            SacrificeMgr.TryToPray(times)
        end)
    else
        img_diamond_bg = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/img_diamond_five_bg")
        img_diamond_bg:Hide()
        btns_sacrifice = wolf.UnitUIMgr:GetUINode(layout,"panel_btn/btns_sacrifice_five")
        btns_sacrifice:Hide()
    end

end
--80
function SacrificeView:PlayRewardEffects( datas )
    AudioMgr.PlaySound("jisi")
    local idx,key = SacrificeMgr.GetPrayIdx()
    local data = SacrificeMgr.GetDataByIdx( idx )
    local names = "pray_btn_"..data.type
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local img_top_effects = wolf.UnitUIMgr:GetUINode(layout,"img_top_effects")
    local img_box_effects = wolf.UnitUIMgr:GetUINode(layout,"img_box_effects")
    local config = self.effects_configs[idx]
    local rotary = wolf.UnitUIMgr:GetUINode(layout,"rotarycard_sacrifice")
    local item = rotary:GetItem(key)
    local img_box = wolf.UnitUIMgr:GetUINode(item,"img_box")
    local pos = img_box:GetWorldPos()
    img_box_effects:SetImageInfo(names)
    pos.x = pos.x + img_box:GetSize().x / 2 * img_box:GetWorldScale().x
    pos.y = pos.y + img_box:GetSize().y / 2 * img_box:GetWorldScale().y
    img_box_effects:SetWorldPos(pos)
    local function ShowReward( )
        self:ShowReward(datas)
        self:ChangeCostTip()
        self:RefreshRed()
        
        -- img_box_effects:Hide()
    end

    if not config then
        ShowReward()
        return
    end

    local matter_effects = wolf.UnitUIMgr:GetUINode(layout,"matter_effects")
    matter_effects:Show()

    local layout_bg = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_bg")
    -- local shaker = require "src.app.common.Shaker".new(layout_bg)
    -- shaker:Start()
    local durtion = 0
    local lucky_level = datas.level_lucky

    if lucky_level == 4 then
        durtion = 0.7
    end

    local function openBoxEffects(  )
        img_box_effects:Hide()
        local top_over_cal = nil
        Utils.Delay(function ( ... )
            item:Show()
            -- UIHelper.SetImageDB(img_top_effects,config.top.files[1],config.top.names[1])

            local effect_pos = cc.p(pos.x - img_top_effects:GetSize().x / 2 * img_top_effects:GetWorldScale().x,pos.y + img_box_effects:GetSize().y / 2 * img_box_effects:GetWorldScale().y * config.top.offset - img_top_effects:GetSize().y / 2 * img_top_effects:GetWorldScale().y)
            img_top_effects:SetWorldPos(effect_pos)

            UIHelper.RunImageDB(img_top_effects,top_over_cal)
        end,durtion)
        -- --设置位置
        -- local effect_pos = cc.p(pos.x - img_box_effects:GetSize().x / 2 * img_box_effects:GetWorldScale().x,pos.y - img_box_effects:GetSize().y / 2 * img_box_effects:GetWorldScale().y)
        -- img_box_effects:SetWorldPos(effect_pos)

        if config.box.files then
            UIHelper.SetImageDB(img_box_effects,config.box.files[2],config.box.names[2])
            UIHelper.RunImageDB(img_box_effects,ShowReward)
        else
            top_over_cal = function ( ... )
                self:HideRewardEffects()
            end
            ShowReward()
            matter_effects:Hide()
        end
    end

    if config.box.files then
        UIHelper.SetImageDB(img_box_effects,config.box.files[1],config.box.names[1])
        -- UIHelper.RunImageDB(img_box_effects)
    end


    img_box_effects:Show()

    -- --设置位置
    -- local effect_pos = cc.p(pos.x - img_box_effects:GetSize().x / 2 * img_box_effects:GetWorldScale().x,pos.y - img_box_effects:GetSize().y / 2 * img_box_effects:GetWorldScale().y)
    -- img_box_effects:SetWorldPos(effect_pos)

    -- item:Hide()
    -- box_effects:Hide()
    self:RotaryAction(img_box_effects,openBoxEffects)
    -- Utils.Delay(openBoxEffects,config.times[1])

    -- if config.box.shake then
    --     shaker = require "src.app.common.Shaker".new(item)
    --     shaker:Start()
    -- end

end

function SacrificeView:RotaryAction( box,calback )

    local anch_point = box:GetAnchorPoint()

    if anch_point.x ~= 0.5 then
        -- local size = box:GetSize()
        -- local pos = box:GetLocalPos()
        box:SetAnchorPoint(cc.p(0.5,0.5))
        -- box:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
    end

    

    local o_scale = cc.p(1.0,1.0)
    local o_pos   = box:GetLocalPos()
    local actions = {}
    local rotation = 5
    local scale = 55
    scale = scale / 100
    scale = scale * o_scale.x

    local durtion = 0.2

    local rotary_up = wolf.DoRotateBy:Create(durtion , rotation)
    local scale_up = wolf.DoScaleTo:Create(durtion , scale)
    local spawn_up = wolf.DoSpawn:Create(rotary_up, scale_up)
    actions[#actions + 1] = spawn_up


    durtion = 0.4
    scale = 120
    scale = scale / 100
    scale = scale * o_scale.x
    local scale_max = wolf.DoScaleTo:Create(durtion, scale)
    actions[#actions + 1] = scale_max

    durtion = 0.2
    local rotary_down = wolf.DoRotateBy:Create(durtion , -rotation)
    local scale_down = wolf.DoScaleTo:Create(durtion ,0.6)
    local spawn_down = wolf.DoSpawn:Create(rotary_down, scale_down)
    actions[#actions + 1] = spawn_down

    -- local delay = wolf.DoDelayTime:Create(0.1)
    -- actions[#actions + 1] = delay

    local calfunc = wolf.DoCallFunc:Create(function()
        if calback then
            calback()
        end
    end)

    actions[#actions + 1] = calfunc

    local action = wolf.DoSequence:Create(unpack(actions))
    box:RunAction(action)
end

function SacrificeView:HideRewardEffects( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local  img_top_effects = wolf.UnitUIMgr:GetUINode(layout,"img_top_effects")
    img_top_effects:Hide()
    local img_box_effects = wolf.UnitUIMgr:GetUINode(layout,"img_box_effects")
    img_box_effects:Hide()
    local matter_effects = wolf.UnitUIMgr:GetUINode(layout,"matter_effects")
    matter_effects:Hide()
    -- local img = img_box_effects:GetImage()
    -- if img then
    --     local db = img:GetDragonBones()
    --     db:SetFileInfo("Data/Art/DragonBones/zhuangbeijisi/zhuangbeijisi.xml")
    --     db:SetDragonBones("action-baoxiang/zhuangbeijisi")
    -- end

end

function SacrificeView:ShowReward( rewards,isLucky )

    local index = SacrificeMgr.GetPrayIdx()
    local datas  = SacrificeMgr.dataMgr:GetListDatas()
    local data = datas[index]

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local panel_tips = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    local tip_label = wolf.UnitUIMgr:GetUINode(layout,"panel_tips/label_tips")
    --"今日"..wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(index)).."剩余"..(data.vipMaxNum + data.freeNum - data.prayNum).."次"
    self.left_times = data.vipMaxNum + data.freeNum - data.prayNum
    local texts = string.format(wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_tip"),wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..data.type),self.left_times)
    tip_label:SetTextStr(texts)

    local function btn_fuc( times , force )
        SacrificeMgr.TryToPray(times,force)
    end
    local function cost_func( idx,times )
        return SacrificeMgr.GetCostByIdx(idx,times)
    end

    local panel = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice/panel_reward")
    PageMgr.OpenView("src.app.sacrifice.view.SacrificeRewardsView",{rewards,btn_fuc,self.left_times,cost_func},{panel})
end


function SacrificeView:HideRewards( )
    UpgradeMgr.SetLevelUpState(true)
    self:HideTips()
end

function SacrificeView:ShowTipsByStatue( statue,diamonds,extern,times )
    -- self:HideRewards()
    local func = nil
    local tips  = nil
    local extern_tips = nil
    local btnStr = nil
    if statue == 2 then
        tips = Utils.GenerateHtmlStr({"sacrifice_tip_charge", "new_common", 35})
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_charge")
        PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips))
    elseif statue == 1 then
        local cost = diamonds
        btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
        func = function ( ... )
            SacrificeMgr.SetDefaultBuyType(true)
            SacrificeMgr.Pray(times)

            -- 引导强制关闭
            if GuideMgr.curpid == GuideRes.JsClick or GuideMgr.curpid == GuideRes.JsComfirm then
                GuideMgr.CheckClose(true)
            end
        end
        tips = Common.DialogBox_Str(
                "sacrifice_tip_front", 
                Common.DialogBox_pic(12, cost))
        PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack("  ", tips, nil--[[txt2]], btnStr, func))
    else
        local vipLevel = ValueModify.GetValue(ValueModify.type.player_vip)
        btnStr = wolf.TranslateMgr:GetInstance():GetText("sacrifice_show_vip")
        func = function (  )
            SacrificeMgr.ShowVIPView()
            -- self:HideTips()
        end

        if vipLevel < 7 then
            local title = wolf.TranslateMgr:GetInstance():GetText("sacrifice_pray_type_name_"..(SacrificeMgr.GetPrayIdx()))
            tips = Utils.CombinationRichText("sacrifice_vip_tip1",{temp = "new_common",size = 24},
                Utils.CombinationRichText(tostring(vipLevel),{temp = "new_ts4",size = 24}),
                Utils.CombinationRichText(title,{temp = "new_common",size = 24}),
                Utils.CombinationRichText(extern.cur,{temp = "new_ts4",size = 24})
                )

            extern_tips = Utils.CombinationRichText("sacrifice_vip_tip2",{temp = "new_common",size = 24},
                Utils.CombinationRichText(tostring(vipLevel + 1),{temp = "new_ts2",size = 24}),
                Utils.CombinationRichText(extern.next,{temp = "new_ts2",size = 24})
                )

            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack(title, tips, extern_tips--[[txt2]], btnStr, func))
        else
            tips = Utils.GenerateHtmlStr(
                {"sacrifice_pray_type_name_"..(SacrificeMgr.GetPrayIdx()), "new_common", 35},
                {"sacrifice_vip_limit_tip", "new_common", 35}
                )
            btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_ok")
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
            Common.Pack("  ", tips, nil--[[txt2]]))
        end

    end

    -- local label_tip = wolf.UnitUIMgr:GetUINode(panal,"rich_tips")
    -- local btn = wolf.UnitUIMgr:GetUINode(panal,"btn_confirm")
    -- local btn_label = wolf.UnitUIMgr:GetUINode(btn,"label")

    -- label_tip:SetTextStr(tips)

    -- if extern_tips then
    --     label_tip = wolf.UnitUIMgr:GetUINode(panal,"rich_tips_ext")
    --     label_tip:SetTextStr(extern_tips)
    -- end

    -- btn_label:SetTextStr(btnStr)
    -- btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,func)
    -- layout_tip:Show()
    -- wolf.UnitUIMgr:GetInstance():ShowUI(self.tip_ui)
    -- wolf.UnitUIMgr:GetInstance():ToTop(self.tip_ui)
end

function SacrificeView:HideTips(  )
    local layout_tip = wolf.UnitUIMgr:GetUINode(self.tip_ui, "Layout_cost_tips")
    layout_tip:Hide()
    layout_tip = wolf.UnitUIMgr:GetUINode(self.tip_ui, "Layout_vip_tips")
    layout_tip:Hide()
    layout_tip = wolf.UnitUIMgr:GetUINode(self.tip_ui, "Layout_reward_tips")
    layout_tip:Hide()
    wolf.UnitUIMgr:GetInstance():HideUI(self.tip_ui)

    local matte = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice/matte_reward_bg")
    matte:Hide()
end

function SacrificeView:ShowBoxEffects( item )
    local effects = wolf.UnitUIMgr:GetUINode(item, "img_box_effects")
    effects:Show()
end

function SacrificeView:HideBoxEffects( item )
    local effects = wolf.UnitUIMgr:GetUINode(item, "img_box_effects")
    effects:Hide()
end

function SacrificeView:HideBottomTips(  )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_sacrifice")
    local panel_btn = wolf.UnitUIMgr:GetUINode(layout,"panel_btn")
    local panel_tips = wolf.UnitUIMgr:GetUINode(layout,"panel_tips")
    -- tip_label:SetTextStr("")
    local panal_limit = wolf.UnitUIMgr:GetUINode(layout,"panel_limit")
    panel_tips:Hide()
    panel_btn:Hide()
    panal_limit:Hide()
end

return SacrificeView
