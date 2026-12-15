local GMView = class("GMView")

local gmParam = {
    {name = "gm_command_info_1", argsCnt = 1, command = "playerExp %s", tips = ""},         --经验
    {name = "gm_command_info_2", argsCnt = 1, command = "gold %s", tips = ""},              --金币
    {name = "gm_command_info_3", argsCnt = 1, command = "sDiamond %s", tips = ""},           --元宝
    {name = "gm_command_info_4", argsCnt = 1, command = "item food,%s", tips = ""},         --粮食
    {name = "gm_command_info_5", argsCnt = 1, command = "honor %s", tips = ""},             --功勋
    {name = "gm_command_info_6", argsCnt = 1, command = "item tech,%s", tips = ""},         --科技点
    {name = "gm_command_info_7", argsCnt = 1, command = "item tumulusNum,%s", tips = ""},   --兵器冢
    {name = "gm_command_info_8", argsCnt = 1, command = "item lumber,%s", tips = ""},       --木材
    {name = "gm_command_info_9", argsCnt = 2, command = "itemWT %s,%s", tips = ""},            --发道具
    {name = "gm_command_info_10", argsCnt = 2, command = "passDungeons 2 %s %s", tips = ""},     --逆转三国
    {name = "gm_command_info_11", argsCnt = 2, command = "passEndless %s %s", tips = ""},      --乱世英杰
    {name = "gm_command_info_12", argsCnt = 1, command = "itemWT 19,%s", tips = ""},        --宝物精炼丹
    {name = "gm_command_info_13", argsCnt = 1, command = "itemWT 15,%s,", tips = ""},        --绿色精炼石
    {name = "gm_command_info_53", argsCnt = 1, command = "itemWT 16,%s,", tips = ""},        --蓝色精炼石
    {name = "gm_command_info_54", argsCnt = 1, command = "itemWT 17,%s,", tips = ""},        --紫色精炼石
    {name = "gm_command_info_55", argsCnt = 1, command = "itemWT 18,%s,", tips = ""},        --橙色精炼石
    {name = "gm_command_info_14", argsCnt = 0, command = "allHero", tips = ""},                  --发全部英雄
    {name = "gm_command_info_15", argsCnt = 1, command = "item hero,%s", tips = ""},                  --发指定英雄
    {name = "gm_command_info_16", argsCnt = 1, command = "itemWT 20,%s", tips = ""},        --突破令
    -- {name = "gm_command_info_17", argsCnt = 1, command = "", tips = ""},                  --神兵令
    -- {name = "gm_command_info_18", argsCnt = 1, command = "", tips = ""},                  --征召令
    -- {name = "gm_command_info_19", argsCnt = 1, command = "", tips = ""},                  --发全部装备碎片
    {name = "gm_command_info_20", argsCnt = 1, command = "guide %s", tips = ""},                  --引导
    {name = "gm_command_info_21", argsCnt = 1, command = "setLv %s", tips = ""},                  --玩家等级
    {name = "gm_command_info_22", argsCnt = 0, command = "allTreasure", tips = ""},                  --所有品质宝物
    {name = "gm_command_info_23", argsCnt = 0, command = "expTreasure", tips = ""},                  --经验宝物*10
    {name = "gm_command_info_24", argsCnt = 1, command = "item treasure,%s,1", tips = ""},                  --发指定宝物
    {name = "gm_command_info_25", argsCnt = 3, command = "addNpcToArea %s,%s,%s", tips = ""},                  --添加NPC
    {name = "gm_command_info_26", argsCnt = 1, command = "honorLevel %s", tips = ""},                  --功勋宝箱等级
    {name = "gm_command_info_27", argsCnt = 1, command = "changeOfficial %s", tips = ""},                  --皇城官职
    {name = "gm_command_info_28", argsCnt = 0, command = "nationTask 1", tips = ""},                  --开启攻守城池
    {name = "gm_command_info_29", argsCnt = 0, command = "nationTask 3", tips = ""},                  --开启蛮族入侵
    {name = "gm_command_info_30", argsCnt = 0, command = "nationTask 2", tips = ""},                  --开启开疆拓土
    {name = "gm_command_info_31", argsCnt = 0, command = "nationTask 4", tips = ""},                  --开启天降祥瑞
    {name = "gm_command_info_32", argsCnt = 0, command = "closeNationTask", tips = ""},                  --关闭国家任务
    {name = "gm_command_info_33", argsCnt = 1, command = "pay %s", tips = ""},                  --充值
    -- {name = "gm_command_info_34", argsCnt = 1, command = "", tips = ""},                  --发公告
    {name = "gm_command_info_35", argsCnt = 0, command = "expedForce 2", tips = ""},                  --蜀国远征军
    {name = "gm_command_info_36", argsCnt = 0, command = "expedForce 3", tips = ""},                  --吴国远征军
    {name = "gm_command_info_37", argsCnt = 0, command = "expedForce 1", tips = ""},                  --魏国远征军
    {name = "gm_command_info_38", argsCnt = 0, command = "item token,1", tips = ""},                  --守军征募
    {name = "gm_command_info_39", argsCnt = 0, command = "item token,4", tips = ""},                  --调虎离山
    {name = "gm_command_info_40", argsCnt = 0, command = "item token,10", tips = ""},                  --行军令
    {name = "gm_command_info_41", argsCnt = 0, command = "item token,11", tips = ""},                  --杀敌令
    {name = "gm_command_info_42", argsCnt = 0, command = "item token,12", tips = ""},                  --出击令
    {name = "gm_command_info_43", argsCnt = 0, command = "item token,13", tips = ""},                  --征兵令
    {name = "gm_command_info_44", argsCnt = 0, command = "strengthenHeros ", tips = ""},                  --增强上阵英雄
    -- {name = "gm_command_info_45", argsCnt = 1, command = "", tips = ""},                  --新功能UI开关
    -- {name = "gm_command_info_46", argsCnt = 1, command = "", tips = ""},                  --背景音乐
    {name = "gm_command_info_47", argsCnt = 1, command = "item contendTimes,%s", tips = ""},                  --三国争霸次数
    {name = "gm_command_info_48", argsCnt = 0, command = "sanguozhengba ", tips = ""},                  --重开三国争霸
    {name = "gm_command_info_49", argsCnt = 1, command = "ngaNum %s", tips = ""},                  --议政厅
    {name = "gm_command_info_50", argsCnt = 0, command = "clearFog", tips = ""},                  --清除迷雾
    {name = "gm_command_info_51", argsCnt = 0, command = function() PageMgr.EnterScene("BattleScene", Common.Pack(nil, nil, nil, BattleConstants.BattleType.Sim)) end, tips = ""}, --战斗模拟器
    {name = "gm_command_info_52", argsCnt = 2, command = function(args) Network.Send_A("test@smallMoniBattle1", {mode = tonumber(args[1]), count = tonumber(args[2])}) end, tips = ""}, --战斗模拟器2
    {name = "gm_command_info_56", argsCnt = 2, command = function(args) PageMgr.CloseMgr() PageMgr.OpenMgr("BattleSimEnterMgr") end, tips = ""}, --战斗模拟器2
    {name = "开启世界boss", argsCnt = 0, command = "startWorldBoss", tips = ""},
    {name = "关闭世界boss", argsCnt = 0, command = "endWorldBoss ", tips = ""},
}

function GMView:ctor()
    self.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/gmSystem.layout", true)
    self.root = wolf.UnitUIMgr:GetUINode(self.layout, "gm_system")
    self.box = wolf.UnitUIMgr:GetUINode(self.root, "box")
    self.args1 = wolf.UnitUIMgr:GetUINode(self.root, "args/1")
    self.args2 = wolf.UnitUIMgr:GetUINode(self.root, "args/2")
    self.args3 = wolf.UnitUIMgr:GetUINode(self.root, "args/3")
    self.lbl_tips = wolf.UnitUIMgr:GetUINode(self.root, "lbl_tips")
    self.btn_close = wolf.UnitUIMgr:GetUINode(self.root, "btn_close")
    --
    self.args1:SetText(1000)
    self.args2:SetText(1)
    self.args3:SetText(1)
    --
    self.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt)
        self:SetBoxItem(evt)
    end)
    self.btn_close:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
end

function GMView:Start()
    self.box:SetItemNum(#gmParam)
end

function GMView:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/gmSystem.layout")
end

function GMView:SetBoxItem(event)
    local item = event:GetData_object()
    local ui = item:GetUIControl()
    local index = item:GetIndex() + 1
    --
    local data = gmParam[index]

    UIbtn.MakeBtn(ui, data.name, function()
        self.lbl_tips:SetTextStr(data.tips)
        if "function" == type(data.command) then
            local _t = {}
            for i = 1, data.argsCnt do
                local args = wolf.UnitUIMgr:GetUINode(self.root, "args/"..i)
                if type(tonumber(args:GetText())) ~= "number" then
                    MessageInfo.ShowMsgError("请输入正确的参数~")
                    return
                end
                table.insert(_t, tonumber(args:GetText()))
            end
            data.command(_t)
        else
            self:SendCommand(data.command, data.argsCnt)
        end
    end)
end

function GMView:SendCommand(command, argsCnt)
    local _t = {}
    for i = 1, argsCnt do
        local args = wolf.UnitUIMgr:GetUINode(self.root, "args/"..i)
        if type(tonumber(args:GetText())) ~= "number" then
            MessageInfo.ShowMsgError("请输入正确的参数~")
            return
        end
        table.insert(_t, tonumber(args:GetText()))
    end
    print("------------SendCommand-------------")
    print(command)
    print(_t)
    print("------------SendCommand-------------")
    if 0 == argsCnt then
        Network.Send_A("gmCommand", {command = command})
    elseif 1 == argsCnt then
        Network.Send_A("gmCommand", {command = string.format(command, _t[1])})
    elseif 2 == argsCnt then
        Network.Send_A("gmCommand", {command = string.format(command, _t[1], _t[2])})
    elseif 3 == argsCnt then
        Network.Send_A("gmCommand", {command = string.format(command, _t[1], _t[2], _t[3])})
    end
end

return GMView