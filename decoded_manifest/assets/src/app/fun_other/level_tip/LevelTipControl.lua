local LevelTipControl = {}

local function TSort( table,compare_func )

    if not table or not compare_func then
        return
    end
    local temp = nil
    local ele_1 = nil
    local ele_2 = nil
    for i=1,#table do
        ele_1 = table[i]
        for j=i + 1,#table do
            ele_2 = table[j]
            if not compare_func(ele_1,ele_2) then
                table[i] = ele_2
                table[j] = ele_1
                ele_1 = ele_2
            end
        end
        -- Utils.DebugLog("Seven","选定"..i)
        -- Utils.DebugLog("Seven",ele_1.intro)
    end
end

local function sort( data )
    local lv = ValueModify.GetValue(ValueModify.type.player_lv)
    TSort(data, function(a, b)
                    if a.opened == b.opened then

                        if lv == a.showLv and a.opened == false  then
                            return true
                        end

                        if lv == b.showLv and b.opened == false  then
                            return false
                        end

                        if a.showLv <= b.showLv then
                            return true
                        end
                        return false
                    end

                    if a.opened then
                        return true
                    else

                        return false
                    end
                end)
    return data
end

function LevelTipControl.BindBtn( btn )
    LevelTipControl.btn = btn
    LevelTipControl.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,LevelTipControl.OpenLevelTipView)

    -- local name = " "
    -- local level = " "
    -- local label_name = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "label_name") 
    -- label_name:SetTextStr(name)

    -- local label_level = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "label_level")
    -- label_level:SetTextStr(level)
end

function LevelTipControl.SetBtnLevelTip( datas )
    if LevelTipControl.btn and datas then
        local data = nil
        sort(datas)
        for i=1,#datas do
            data = datas[i]
            if not data.opened then
                break
            end
            data = nil
        end

        local reason = nil
        local name = " "
        local level = " "
        local label_name = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "label_name")
        local label_level = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "label_level")
        local img_label_bg = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "img_label_bg")
        if data then
            reason = data.notOpenedReason
            name  = data.name

            if reason:len() > 12 then
                level = "level_tip_title"
            else
                level = reason
            end

            img_label_bg:Show()
            local img_icon = wolf.UnitUIMgr:GetUINode(LevelTipControl.btn, "img_icon")
            img_icon:SetImageInfo(data.pic)
        else
            img_label_bg:Hide()
            LevelTipControl.btn:Hide()
        end

        label_name:SetTextStr(name)
        label_level:SetTextStr(level)
    end
end

function LevelTipControl.RequestTip( calBack )
    
    --没有回调默认开启等级预告界面
    calBack = calBack or function ( data )
        if data then
            data = sort(data)
            PageMgr.OpenView("src.app.fun_other.level_tip.LevelTipView",Common.Pack(data))
        end
    end

    local function recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        local data = nil
        if UserDefine.MsgRecvOK == recv_data.state then
            data = recv_data.data
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
        calBack(data)
    end

    local ret = Network.Send_A_2("world@unlockPreview",nil,recv,function ( ... )
        calBack()
    end)
    if ret == -1 then
        calBack()
    end
end

function LevelTipControl.OpenLevelTipView( )
    LevelTipControl.RequestTip()
end

function LevelTipControl.Clear( )
   LevelTipControl.btn = nil
end

return LevelTipControl