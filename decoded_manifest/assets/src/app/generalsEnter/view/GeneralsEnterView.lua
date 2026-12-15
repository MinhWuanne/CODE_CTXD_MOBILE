local changeAnchorPointToCenter = nil
changeAnchorPointToCenter = function ( ui,size,p_size )
    local _size = size
    if not size then
        local pos = ui:GetLocalPos()
        pos.x = pos.x - p_size.x / 2
        pos.y = pos.y - p_size.y / 2
        if ui.GetSize then
           size = ui:GetSize()
        else
           size = ui:GetContentSize()
        end
        ui:SetLocalPos(cc.p(pos))
    end

    local count = ui:GetChildNum()
    local child = nil

    if _size then
        for i=1,count do
            child = ui:GetChildAt(i - 1)
            changeAnchorPointToCenter(child,nil,size)
        end
    end
end

local Position = {Left = 1,Right = -1}

local GeneralsEnterView = class("GeneralsEnterView")
function GeneralsEnterView:ctor(type)
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/generals_enter.layout") --加载金将馆 界面
    local Layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    self.box = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/box")
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) self:UpdateEnterItem(evt) end)
    self.platinumEnable = false
    if type == GeneralsEnterMgr.EnterType.Red then
        self.types = {GeneralsEnterMgr.EnterType.Red * Position.Left,GeneralsEnterMgr.EnterType.Red * Position.Right}
    elseif type == GeneralsEnterMgr.EnterType.Gold then
        self.types = {GeneralsEnterMgr.EnterType.Gold * Position.Left,GeneralsEnterMgr.EnterType.Gold * Position.Right}
        self.platinumEnable = VersionMgr.IsEnable(VersionMgr.FuncEnum.Platinum)
        if self.platinumEnable then
            self.types[3] = GeneralsEnterMgr.EnterType.Platinum
            self.types[4] = GeneralsEnterMgr.EnterType.Platinum1   --kzp 增加 一个金转暗金
        end
    elseif type == GeneralsEnterMgr.EnterType.FinalGod then
        self.types = {GeneralsEnterMgr.EnterType.FinalGod * Position.Left,GeneralsEnterMgr.EnterType.FinalGod * Position.Right}
    end

    if self.platinumEnable then 
        local panel_bg_left = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_bg_left")
        panel_bg_left:Hide()
        local panel_bg_right = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_bg_right")
        panel_bg_right:Hide()
    end
    local label_title = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_state/label_title")
    label_title:SetTextStr("generals_enter_exchange"..math.abs(type).."_title")
    local temp = nil
    if math.abs(type) == 1 then
        temp = "new_ts4"
    else
        temp = "new_golden_zhandou"
    end

    label_title:SetTextTemplate(temp)
end

function GeneralsEnterView:Over()
    UICreature.Release("GeneralsEnterView")
    if self.timer then
        self.timer:TimerOver()
        self.timer = nil
    end
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function GeneralsEnterView:ChangeAnchorPoint( pos,node )
    local size = node:GetSize()
    local scale = node:GetLocalScale()
    size.x = size.x * scale.x
    size.y = size.y * scale.y
    node:SetAnchorPoint(cc.p(0.5,0.5))
    node:SetLocalPos(pos)
end

function GeneralsEnterView:UpdateEnterView(datas)
    self.datas = datas

    local panel_state = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_state")
    if GeneralsEnterMgr.type ~= GeneralsEnterMgr.EnterType.FinalGod then
        panel_state:Show()

        local hasTask = datas.taskState == 2
        local limit   = datas.taskState == 3
        local item_info = datas.itemInfo
        local item = wolf.UnitUIMgr:GetUINode(panel_state, "item")
        local label_value = wolf.UnitUIMgr:GetUINode(panel_state, "label_value")
        if hasTask then
            item:Hide()
            label_value:SetTextTemplate("new_touxiang_tishi")
            label_value:SetTextStr("god_generals_recruiting_tip")
            label_value:Show()
        elseif limit then
            item:Hide()
            label_value:SetTextTemplate("new_zhandou_3")
            label_value:SetTextStr("god_generals_recruited_tip")
            label_value:Show()
        else
            local _data = UIicon.SacrificeRwdData(item_info)
            _data.need = datas.needNum
            _data.usename = false
            UIicon.SetItem(item, _data)
            item:Show()
            label_value:Hide()
        end
    else
        panel_state:Hide()
    end

    self.box:SetItemNum(#self.types)
    if #self.types > 3 then
        local offset = self.box:GetCurScroll() + 240
        self.box:SetCurScroll(offset)
    end
end

function GeneralsEnterView:UpdateEnterItem( evt )  --box 监听刷新函数
    local item = evt:GetData_object()
    local ui = item:GetUIControl()
    local idx = item:GetIndex() + 1
    local _type = self.types[idx]
    self:UpdateNodeUI(ui,_type)
end

function GeneralsEnterView:UpdateNodeUI( node,type )
    local img = wolf.UnitUIMgr:GetUINode(node, "img")
    local img_effect = wolf.UnitUIMgr:GetUINode(node, "img_effect")

    local temp = nil
    local img_name = nil
    local file_name = nil
    local action_name = nil
    -- node:SetUIState(true)
    local check = nil
    if type == GeneralsEnterMgr.EnterType.Red * Position.Left then
        temp = "new_red_zhandou"
        img_name = "chengzhuanhong_btn_bg_hong"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/hongjiangzhuanjinjiang.xml"
        action_name = "export/red/red"
    elseif type == GeneralsEnterMgr.EnterType.Red * Position.Right then
        temp = "new_orange_zhandou"
        img_name = "chengzhuanhong_btn_bg_cheng"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/chengse.xml"
        action_name = "export/chengse/chengse"
    elseif type == GeneralsEnterMgr.EnterType.Gold * Position.Left then
        temp = "new_golden_zhandou"
        img_name = "chengzhuanhong_btn_bg_jin"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/hongjiangzhuanjinjiang.xml"
        action_name = "export/glod/glod"
    elseif type == GeneralsEnterMgr.EnterType.Gold * Position.Right then
        temp = "new_red_zhandou"
        img_name = "chengzhuanhong_btn_bg_hong"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/hongjiangzhuanjinjiang.xml"
        action_name = "export/red/red"
    elseif type == GeneralsEnterMgr.EnterType.Platinum then
        temp = "new_golden_zhandou"
        img_name = "anjinjiang_btn_bg_jin"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/hongjiangzhuanjinjiang.xml"
        action_name = "export/glod/glod"
        -- check = UnLockMgr.GetUnLockState(UnLock.AJWJ)
        -- node:SetUIState(check)
    elseif type == GeneralsEnterMgr.EnterType.FinalGod * Position.Left then
        temp = "new_golden_zhandou"
        img_name = "shenjianghuoqu_btn_bg"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/finalshenjiang.xml"
        action_name = "export/chengse/chengse"
    elseif type == GeneralsEnterMgr.EnterType.FinalGod * Position.Right then
        temp = "new_golden_zhandou"
        img_name = "shenjiangjicheng_btn_bg"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/finalshenjiang.xml"
        action_name = "export/chengse/chengse"
    elseif type == GeneralsEnterMgr.EnterType.Platinum1 then   --kzp 
        temp = "new_golden_zhandou"
        img_name = "jinzhuananjiang_btn_bg_anjin"
        file_name = "Data/Art/DragonBones/hongjiangzhuanjinjiang/finalshenjiang.xml"
        action_name = "export/chengse/chengse"    --动画

    end

    local label = nil
    if GeneralsEnterMgr.type == GeneralsEnterMgr.EnterType.FinalGod then
        label = wolf.UnitUIMgr:GetUINode(node, "label_img")
    else
        label = wolf.UnitUIMgr:GetUINode(node, "label")
    end
    label:SetTextTemplate(temp)
    local pos_str = "_right"
    if type < 0 then
        pos_str = "_left"
    end

    local touxiangName = "generals_enter_exchange"..math.abs(type)..pos_str.."_tip" 
    label:SetTextStr(touxiangName)  --设置头顶名字 （如 获取新金将）
    
    img:SetImageInfo(img_name)
    --img:SetImageFileInfo( img_name )
    img_effect:SetImageFileInfo(file_name)
    img_effect:SetImageInfo(action_name)

    --[[
    local anc = img_effect:GetAnchorPoint()
    if anc.x ~= 0.5 then
        local pos = img:GetLocalPos()
        local size = img:GetSize()
        pos.x = pos.x + size.x / 2
        pos.y = pos.y + size.y / 2
        self:ChangeAnchorPoint(pos,img_effect)
    end
    ]]

    --kzp 特殊处理位置（ 这两个特效 的AnchorPoint 不一致 ，特效资源的原始问题 ）
    if( "export/red/red" == action_name ) then --红色特效
        --local pos = img_effect:GetLocalPos()
        img_effect:SetLocalPos( cc.p( 12 , 0 ) )
    elseif ( "export/glod/glod" == action_name ) then  --橙色特效
        --local pos = img_effect:GetLocalPos()
        img_effect:SetLocalPos( cc.p( 0 , -22 ) )
    end



    self:Flush(node)
    local func_ids = {UnLock.CZH,UnLock.HZJ,[6] = UnLock.AJWJ, [7] = UnLock.JZAJ}
    local state = true
    local des = nil

    --print( "--------------------------ddddddddddddddee" )
    --print( type )

    if type < 0 then
        state = UnLockMgr.GetUnLockState(func_ids[math.abs(type)])
        des = UnLockMgr.GetUnLockDesc(func_ids[math.abs(type)])
    elseif type == GeneralsEnterMgr.EnterType.Platinum1 then
        state = UnLockMgr.GetUnLockState(func_ids[math.abs(type)])
        des = UnLockMgr.GetUnLockDesc(func_ids[math.abs(type)])
    end
    
   -- print( "-----------------dddddddddddddddddddddddd  type == " .. type )
   -- print( state )
   -- print( des )


    local btn = wolf.UnitUIMgr:GetUINode(node, "btn")

    if GeneralsEnterMgr.type == GeneralsEnterMgr.EnterType.FinalGod then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            GeneralsEnterMgr.EnterFinalGodGeneralsMgr(type)
        end)
    elseif type < 0 or type == GeneralsEnterMgr.EnterType.Platinum then
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            if not state then
                MessageInfo.ShowMsgError(des)
                return
            end
            GeneralsEnterMgr.EnterExchangeMgr(math.abs(type))
        end)
    elseif type == GeneralsEnterMgr.EnterType.Platinum1 then                        --kzp点击金将转暗金将
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            if not state then
               -- print( "GeneralsEnterMgr.EnterType.Platinum1" )
               -- print( des )
                MessageInfo.ShowMsgError(des)
                return
            end
            --print( "---------------777 type == " .. type )
            GeneralsEnterMgr.EnterExchangeMgr(math.abs(type))
        end)

    else
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            GeneralsEnterMgr.EnterGeneralsMgr()
        end)
    end

    local label_limit = wolf.UnitUIMgr:GetUINode(node, "label_limit")
    label_limit:SetTextStr(des)
    if not state then
        label_limit:Show()
    end
end

function GeneralsEnterView:SetStateLabel( node )
    local hasTask = self.datas == 2
    local limit   = self.datas == 3

    if hasTask then
        if self.datas.storeType == 3 or self.datas.storeType == 4 then
            local label_recruit = wolf.UnitUIMgr:GetUINode(node, "label_recruit")
            label_recruit:SetTextTemplate("new_touxiang_tishi")
            label_recruit:SetTextStr("god_generals_recruiting_tip")
            label_recruit:Show()
        else
            local label_recruit = wolf.UnitUIMgr:GetUINode(node, "label_recruit")
            label_recruit:SetTextTemplate("new_touxiang_tishi")
            label_recruit:SetTextStr("god_generals_recruiting_tip")
            label_recruit:Show()
        end
    elseif limit then
        local label_recruit = wolf.UnitUIMgr:GetUINode(node, "label_recruit")
        label_recruit:SetTextTemplate("new_zhandou_3")
        label_recruit:SetTextStr("god_generals_recruited_tip")
        label_recruit:Show()
    end
end

function GeneralsEnterView:Flush( node )
    node:RemoveAllAction()
    local flush = nil
    local img_flush = wolf.UnitUIMgr:GetUINode(node, "img_flush")
    flush = function (  )
        MainUI.DelayCal( function ( ... )
            UIHelper.RunImageDB(img_flush,flush)
        end, 1, node )
    end
    flush()
end

function GeneralsEnterView:GetScalePos( node,scale )
    local cur_pos = node:GetLocalPos()
    local _scale = node:GetLocalScale().x
    local size = node:GetSize()
    local pos = cc.p(cur_pos.x + size.x * (_scale / 2) - size.x * scale / 2,cur_pos.y + size.y * (_scale / 2) - size.y * scale / 2)
    return pos
end

return GeneralsEnterView