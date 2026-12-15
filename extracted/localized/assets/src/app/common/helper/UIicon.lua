
UIicon = UIicon or {}

UIicon.TYPE_TOKEN = 18 --军令特殊TIP显示(UITokenTip)

local icon_list = {}

local item_data = {
    -- 通用
    mode    = 0,    -- 模式(0:方框;1:圆框)
    type    = 0,    -- 类型(一般来自配置;武将:102;武将大图:300;武将长图:301;技能:200;buff:201)
    id      = 0,    -- id
    name    = "",   -- 名字
    pic     = "",   -- 资源名
    quality = 0,    -- 品质(影响颜色)
    star    = 0,    -- 星级(下方的星星)
    -- 方形资源
    num     = -1,   -- 数量(num>=0时显示)
    need    = -1,   -- 需求数量(need>0时配合num显示)
    level   = -1,   -- 等级(复用num)
    sign    = 0,    -- 标记(0:不显示;1:显示碎片;)
    -- 圆形头像
    qual    = 0,    -- 品级(上方的方块)
    -- 功能
    point   = false,-- 是否显示红点
    usename = false,-- 是否显示名字
    tip     = false,-- 是否显示tip
    btn     = true, -- 是否可以点击
    only    = false,-- 是否只显示资源图片
    rare    = false,-- 是否显示品质DB
    -- 无效值
    nation  = -1,   -- 国家(-1:不显示;1:魏;2:蜀;3:吴;4:群;)
    army    = -1,   -- 武将类型(-1:不显示;1:攻;2:防;3:辅;)

    headframe = ""  --头像框
}
local function _ItemData()
    return clone(item_data)
end

local function _IsItemChip(type)
    local chip_type = {
                        SanItemType.TYPE_CHIP,
                        SanItemType.TYPE_CHIP_CHARIOT,
                        SanItemType.TYPE_TREASURE_CHIP,
                        SanItemType.TYPE_EQUIPMENT_MATERIAL,
                        SanItemType.TYPE_CHIP_HEROSTAR,
                        SanItemType.TYPE_DECO_CHIP,
                        SanItemType.TYPE_DIVINE_WEAPON_CHIP,
                    }
    if table.indexof(chip_type, type) == false then
        return 0
    else
        return 1
    end
end

local function _GetChestRewards( id,cb,_type )
    local chestType = _type or SanItemType.TYPE_DYN_CHEST
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        local datas = nil
        if UserDefine.MsgRecvOK == recv_data.state then
            datas = recv_data.data
        else

        end

        if cb then
            cb(datas)
        end
    end
    local ret = nil
    local params = {itemId = id,type = _type}

    ret = Network.Send_A_2("getOptionalChestRewardInfo",params,recv)
end

-- 获得一个默认的icon填充数据结构item_data
function UIicon.CreateItemData()
    return _ItemData()
end

-- 辅助函数
local function _GetCommonIcon(ui)
    if not ui then
        print("UIicon._GetCommonIcon nil ui!!")
        return nil
    end
    --
    local ui_type = ui:GetTemplateName()
    if ui_type == "common_icon" then
        --
    elseif ui_type == "common_icon_180" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "icon/common_icon")
    elseif ui_type == "common_icon_240" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "icon/common_icon")
    else
        ui = nil
    end
    --
    return ui
end

local function _GetCommonItem(ui)
    if not ui then
        print("UIicon._GetCommonItem nil ui!!")
        return nil
    end
    --
    local ui_type = ui:GetTemplateName()
    if ui_type == "common_item" then
        return ui, 1.0
    elseif ui_type == "common_item_50" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item")
    elseif ui_type == "common_item_65" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item")
    elseif ui_type == "common_item_72" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item")
    elseif ui_type == "common_item_90" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item")
    elseif ui_type == "common_item_120" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item")
    else
        return nil, 1.0
    end
    --
    if ui then
        return wolf.UnitUIMgr:GetUINode(ui, "common_item"), ui:GetLocalScale().x
    else
        return nil, 1.0
    end
end

local function _GetCommonHero(ui)
    if not ui then
        print("UIicon._GetCommonHero nil ui!!")
        return nil
    end
    --
    local ui_type = ui:GetTemplateName()
    if ui_type == "common_hero" then
        --
    elseif ui_type == "common_hero_57" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_64" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_72" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_90" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_102" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_120" or 
        ui_type == "common_hero_120_new" or 
        ui_type == "panel_final_god_hero_icon" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    elseif ui_type == "common_hero_ex" then
        ui = wolf.UnitUIMgr:GetUINode(ui, "item/common_hero")
    else
        ui = nil
    end
    --
    return ui, 1.0
end

local function _GetCommonUI(ui)
    if not ui then
        print("UIicon._GetCommonUI nil ui!!")
        return nil
    end
    --
    local _ui   = nil
    local scale = 1.0
    _ui, scale = _GetCommonItem(ui)
    if not _ui then
        _ui, scale = _GetCommonHero(ui)
    end
    return _ui, scale
end

-- 找图
function UIicon.Init()
    icon_list = {}
    pic_list = {}
    --
    local xml = Config.GetData("resources_pic")
    for __, data in pairs(xml) do
        local icon = {}
        icon["type"]    = tonumber(data["type"])
        icon["pic"]     = tostring(data["pic"])
        icon["quality"] = tonumber(data["quality"])
        icon["file"]    = tostring(data["file"])
        icon["size"]    = tonumber(data["ssize"])/100
        icon["name"]    = tostring(data["name"])
        icon_list[icon["type"]] = icon
        pic_list[Utils.GetString(icon["name"])] = icon
    end
end

function UIicon.GetFile(type)
    local icon = icon_list[tonumber(type)]
    if not icon then
        return ""
    end
    return icon["file"]
end

function UIicon.GetIcon(type)
    local icon = icon_list[tonumber(type)]
    if not icon then
        return ""
    end
    return icon["pic"]
end

function UIicon.GetQuality(type)
    local icon = icon_list[tonumber(type)]
    if not icon then
        return nil
    end
    return icon["quality"]
end

function UIicon.GetScale(type, size)
    local icon = icon_list[tonumber(type)]
    if not icon then
        return ""
    end
    return size/100/icon["size"]
end

function UIicon.GetName(type)
    local icon = icon_list[tonumber(type)]
    if not icon then
        return ""
    end
    return icon["name"]
end

-- 设置icon
function UIicon.SetIcon(ui, type, pic)
    local icon = icon_list[tonumber(type)]
    if not icon then
        print("UIicon.SetIcon error type: " .. type)
        return false
    end
    --
    if not pic or "" == pic then
        pic = icon["pic"]
    end
    --
    print("UIicon.SetIcon  data, file: " .. icon["file"] .. " data: " .. pic)
    if not wolf.Utility:IsDataExist(icon["file"], pic) then
        if string.find(pic, "http") ~= nil then
            --URL图片预显示
            pic = "caiwenji"
        else
            print("UIicon.SetIcon no data, file: " .. icon["file"] .. " data: " .. pic)
            return false
        end
    end
    --
    local ui_icon = _GetCommonIcon(ui)
    if ui_icon then
        ui = wolf.UnitUIMgr:GetUINode(ui_icon, "icon")
    end
    ui:SetImageFileInfo(icon["file"])
    ui:SetImageInfo(pic)
    local size = ui:GetSize().x/100
    ui:SetImageScale(size/icon["size"])
    --
    return true
end

--获得icon的pic
function UIicon.GetPic( name )
    if not name then
        return
    end
    local pic_info = pic_list[name]
    return pic_info and pic_info["pic"] or nil
end

function UIicon.CheckQuality( data )
    local icon_resources_pic = icon_list[tonumber(data.type)]
    if icon_resources_pic then
        if not data.quality or icon_resources_pic["quality"] > data.quality then
            data.quality = tonumber(icon_resources_pic["quality"])
        end
    end
end

-- @ ui: item节点
-- @ vivible: 是否显示品质DB
-- @ frame_type: 品质框类型（putong/hexin）
-- @ quality: 品质
function UIicon.SetQualityFrameDB(ui, visible, frame_type, quality)
    local user_top = UIicon.GetNodeUserInBtnTop(ui, false)
    local frameDB = user_top:GetChildByName("QUALFRAME")
    if not frameDB and visible then
        frameDB = display.newDragonBones()
        frameDB:SetFileInfo("Data/Art/DragonBones/icon-kuang/icon-kuang.xml")
        local color = Utils.GetQuality(quality)
        frameDB:SetDragonBones(string.format("export/%s-%s/%s-%s", frame_type, color, frame_type, color))
        frameDB:Play()
        frameDB:SetLocalPos(cc.p(2, 119))
        user_top:AddChild(frameDB)
        frameDB:SetNodeName("QUALFRAME")
    elseif frameDB then
        frameDB:SetVisible(visible)

        if visible then
            local color = Utils.GetQuality(quality)
            frameDB:SetDragonBones(string.format("export/%s-%s/%s-%s", frame_type, color, frame_type, color))
            frameDB:Play()
        end
    end
end

-- 返回在btn之上的一个user节点
function UIicon.GetNodeUserOnBtn(ui, clear)
    ui = _GetCommonUI(ui)
    if not ui then
        return nil
    end
    ui = wolf.UnitUIMgr:GetUINode(ui, "user_on_btn")
    if clear then
        ui:ClearChild()
    end
    return ui
end


--添加用户头像
function UIicon.SetHeadframe(name, parent, node)

    if (name == "hf_default" and not node ) or name == "" then
        name = nil
    end

    local panel_headframe = node
    if not panel_headframe and parent then
        panel_headframe = parent:GetChildByName("HEADFRAME")
        if name and not panel_headframe then
            panel_headframe = wolf.UnitUIMgr:CreateUITemplate("panel_headframe", true)
            parent:AddChild(panel_headframe)
            panel_headframe:SetNodeName("HEADFRAME")
        end
    end

    if not name and panel_headframe then
        panel_headframe:Hide()
    elseif name and panel_headframe then
        panel_headframe:Show()

        local image_headframe = wolf.UnitUIMgr:GetUINode(panel_headframe, "panel/image_headframe")
        image_headframe:SetImageInfo(name)
        UIHelper.SetToParentCenterPos(parent, panel_headframe)
    end
end

local function _NodeItemScale(ui)
    local scale = 1
    if ui then
        local item = wolf.UnitUIMgr:GetUINode(ui, "item")
        if item then
            scale = 1 / item:GetLocalScale().x
        end
    end
    return scale
end

function UIicon.GetNodeUserOnBtnEx(ui, clear)
    local node = UIicon.GetNodeUserOnBtn(ui, clear)
    if node then
        node:SetLocalScale(_NodeItemScale(ui))
    end
    return node
end

-- 返回在btn之中顶部的一个user节点
function UIicon.GetNodeUserInBtnTop(ui, clear)
    ui = _GetCommonUI(ui)
    if not ui then
        return nil
    end
    ui = wolf.UnitUIMgr:GetUINode(ui, "btn/user_in_btn_top")
    if clear then
        ui:ClearChild()
    end
    return ui
end

function UIicon.GetNodeUserInBtnTopEx(ui, clear)
    local node = UIicon.GetNodeUserInBtnTop(ui, clear)
    if node then
        node:SetLocalScale(_NodeItemScale(ui))
    end
    return node
end

-- 返回在btn之中底部的一个user节点
function UIicon.GetNodeUserInBtnBottom(ui, clear)
    ui = _GetCommonUI(ui)
    if not ui then
        return nil
    end
    ui = wolf.UnitUIMgr:GetUINode(ui, "btn/user_in_btn_bottom")
    if clear then
        ui:ClearChild()
    end
    return ui
end

function UIicon.GetNodeUserInBtnBottomEx(ui, clear)
    local node = UIicon.GetNodeUserInBtnBottom(ui, clear)
    if node then
        node:SetLocalScale(_NodeItemScale(ui))
    end
    return node
end

-- 返回btn节点
function UIicon.GetNodeBtn(ui)
    ui = _GetCommonUI(ui)
    if not ui then
        return nil
    end
    ui = wolf.UnitUIMgr:GetUINode(ui, "btn")
    return ui
end

-- 设置item
function UIicon.SelectItem(ui, select)
    ui = _GetCommonUI(ui)
    if not ui then
        return
    end
    ui = wolf.UnitUIMgr:GetUINode(ui, "select")
    if ui then
        ui:SetVisible(select)
    end
end

-- 刷新头像
function UIicon.RefreshItemPic(ui, file_name)
    ui = _GetCommonUI(ui)
    if not ui then
        return
    end
    --
    if file_name ~= nil and ui ~= nil then
        local icon = wolf.UnitUIMgr:GetUINode(ui, "btn/clip/icon")
        icon:SetImage(file_name)
        icon:SetImageScale(icon:GetSize().x / icon:GetImage():GetFrame():GetSprite():getContentSize().width)
    else
        print("do RefreshItemPic nothing.")
    end
end

function UIicon.RefreshItem(ui, data)
    if not data then
        print("UIicon.RefreshItem nil data!!")
        return
    end
    -----
    local scale = 1.0
    ui, scale = _GetCommonUI(ui)
    if not ui then
        return
    end
    -----
    local icon_resources_pic = icon_list[tonumber(data.type)]
    if icon_resources_pic then
        if not data.quality or icon_resources_pic["quality"] > data.quality then
            data.quality = icon_resources_pic["quality"]
        end
    end
    -----
    local btn_ex = wolf.UnitUIMgr:GetUINode(ui, "btn_ex")
    if data.tip and 0 == data.mode then
        btn_ex:AddEventLua(
            Evt.Evt_Core_UI_PushButton_Click, 
            function() 
                local function ShowChestDetail( recv_data )
                    local reward = recv_data.rewardList
                    -- local reward_num = data.rewardNum
                    PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(reward, RewardsState.unavailable, "mission_reward_chest", data.intro, DialogSign.none, nil ,false))
                end

                if data.type == UIicon.TYPE_TOKEN then
                    UITokenTip.ShowTokenTip(data.id)
                elseif UIicon.CheckIcon(data,ShowChestDetail) then

                else
                    UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, ui)) 
                end
            end)
        -- btn_ex:AddEventLua(
        --     Evt.Evt_Core_UI_PushButton_Release, 
        --     function() UIInfoTip.HideItemTip() end)
    end
    btn_ex:SetTouchable(data.tip and not data.btn)
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if data.tip and 0 == data.mode  then
        btn:AddEventLua(
            Evt.Evt_Core_UI_PushButton_Click, 
            function() 
                local function ShowChestDetail( recv_data )
                    local reward = recv_data.rewardList
                    PageMgr.OpenView("src.app.common.view.UIDialogCheckRewards", Common.Pack(reward, RewardsState.unavailable, "mission_reward_chest", data.intro, DialogSign.none, nil ,false))
                end

                if data.type == UIicon.TYPE_TOKEN then
                    UITokenTip.ShowTokenTip(data.id)
                elseif UIicon.CheckIcon(data,ShowChestDetail) then

                else
                    UIInfoTip.ShowItemTip(UIInfoTip.ItemData2TipData(data, ui))
                end
            end)
        -- btn:AddEventLua(
        --     Evt.Evt_Core_UI_PushButton_Release, 
        --     function() UIInfoTip.HideItemTip() end)
    end
    btn:SetTouchable(data.btn)
    --
    local sign = wolf.UnitUIMgr:GetUINode(ui, "btn/sign")
    if sign then
        sign:SetVisible(data.sign > 0)
    end
    --
    UIicon.SetQualityFrameDB(ui, data.rare, "putong", data.quality)

    -- 添加头像框
    UIicon.SetHeadframe(data.headframe, btn)
    --
--    local nation = wolf.UnitUIMgr:GetUINode(ui, "btn/nation")
--    nation:SetImageInfo("common_icon_jiaobiao_" .. Utils.GetNationType(data.nation))
--    nation:SetVisible(data.nation > 0)
    --
--    local army = wolf.UnitUIMgr:GetUINode(ui, "btn/army")
--    army:SetImageInfo("common_icon_jiaobiao_" .. Utils.GetRoleType(data.army))
--    army:SetVisible(data.army > 0)
    --
    local point = wolf.UnitUIMgr:GetUINode(ui, "point")
    if point then
        point:SetVisible(data.point)
    end
    --
    if 0 == data.mode then
        local star = wolf.UnitUIMgr:GetUINode(ui, "btn/star")
        star:SetLocalPos(cc.p(60, -20))
        star:ClearChild()
        for i=1, data.star do
            local tmp = wolf.UnitUIMgr:CreateUITemplate("common_item_star")
            tmp:SetLocalPos(cc.p((i-1)*20, 0))
            star:AddChild(tmp)
        end
        star:SetLocalDeltaPos(cc.p(-(data.star*20)/2, 0))
    elseif 1 == data.mode then
--        local qual = wolf.UnitUIMgr:GetUINode(ui, "btn/qual")
--        qual:ClearChild()
--        if data.quality > 1 then
--            local angle_d = 16
--            local angle_s = (180-(data.qual-1)*angle_d)/2
--            local ridius  = 60
--            for i=1, data.qual do
--                local tmp = wolf.UnitUIMgr:CreateUITemplate("common_item_qual")
--                qual:AddChild(tmp)
--                --
--                local pic = wolf.UnitUIMgr:GetUINode(tmp, "quality")
--                pic:SetImageInfo("wujiang_baoshi_" .. Utils.GetQuality(data.quality))
--                --
--                local angle = math.rad(angle_s+(i-1)*angle_d)
--                tmp:SetLocalPos(cc.p(ridius*math.cos(angle), ridius*math.sin(angle)))
--            end
--        end
--        --
--        local star = wolf.UnitUIMgr:GetUINode(ui, "btn/star")
--        star:ClearChild()
--        if true then
--            local angle_d = 16
--            local angle_s = (180-(data.star-1)*angle_d)/2
--            local ridius  = 45
--            for i=1, data.star do
--                local tmp = wolf.UnitUIMgr:CreateUITemplate("common_item_star_mini")
--                star:AddChild(tmp)
--                --
--                local angle = math.rad(angle_s+(i-1)*angle_d)
--                tmp:SetLocalPos(cc.p(ridius*math.cos(angle), -ridius*math.sin(angle)))
--            end
--        end
    end
    --
    local num = wolf.UnitUIMgr:GetUINode(ui, "btn/num")
    if num then
        num:SetLocalScale(1.0/scale)
        num = wolf.UnitUIMgr:GetUINode(num, "num")
        --
        if data.level > 0 then
            num:SetTextTemplate("new_number")
            num:SetTextStr(tostring(data.level))
        else
            if data.need > 0 then
                -- num:SetTextTemplate(data.num >= data.need and "new_green2" or "new_red2")
                local color = data.num >= data.need and wolf.FontMgr:GetInstance():GetFTColor("new_green2") or wolf.FontMgr:GetInstance():GetFTColor("new_red2")
                num:SetTextColor(color)
                num:SetTextStr(tostring(data.num) .. "/" .. tostring(data.need))
            else
                num:SetTextTemplate("new_number")
                if data.num and data.num > -1 then
                    num:SetTextStr(Utils.GetValueStr(data.num))
                else
                    num:SetTextStr("")
                end
            end
        end
    end
    --
    local name = wolf.UnitUIMgr:GetUINode(ui, "btn/name")
    
    name:SetTextTemplate("new_" .. Utils.GetQuality(data.quality))

    name:SetTextStr(data.name)
    name:SetVisible(data.usename)
    --
    local icon = wolf.UnitUIMgr:GetUINode(ui, "btn/clip/icon")
    icon:SetImage("")
    icon:SetVisible(UIicon.SetIcon(icon, data.type, data.pic))
    --
    local biankuang = wolf.UnitUIMgr:GetUINode(ui, "btn/biankuang")
    if 0 == data.mode then
        if SanItemType.TYPE_HEROSTAR == data.type or SanItemType.TYPE_CHIP_HEROSTAR == data.type then
            biankuang:SetImageInfo("jiangxing_pinzhi_" .. Utils.GetQuality(data.quality))
        else
            biankuang:SetImageInfo("icon_daoju_120_" .. Utils.GetQuality(data.quality))
        end
    elseif 1 == data.mode then
        biankuang:SetImageInfo("wujiang_pinzhi_" .. Utils.GetQuality(data.quality))
    end
    biankuang:SetVisible(not data.only)
    --
    local bg = wolf.UnitUIMgr:GetUINode(ui, "btn/bg")
    bg:SetVisible(not data.only)
    --
    if 0 == data.mode then
        local bg_bg = wolf.UnitUIMgr:GetUINode(ui, "btn/bg/bg")
        bg_bg:SetImageInfo("icon_daoju_120_bg_" .. Utils.GetQuality(data.quality))
    elseif 1 == data.mode then
        --
    end
end

function UIicon.SetItem(ui, data, func_select, func_hold, func_press, func_release)
    if not data then
        print("UIicon.SetItem nil data!!")
        return
    end
    --
    UIicon.RefreshItem(ui, data)
    --
    ui = _GetCommonUI(ui)
    if not ui then
        return
    end
    --
    local select = wolf.UnitUIMgr:GetUINode(ui, "select")
    if select then
        select:Hide()
    end
    --
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")


    if not data.tip and func_select then
        if "function" == type(func_select) then
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func_select)
        end
    end
    if not data.tip then
        if func_hold then
            if "function" == type(func_hold) then
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Hold, func_hold)
            end
        else
            btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Hold)
        end
        if func_press then
            if "function" == type(func_press) then
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, func_press)
            end
        else
            btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Press)
        end
        if func_release then
            if "function" == type(func_release) then
                btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, func_release)
            end
        else
            btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Release)
        end
    end
end

function UIicon.CheckIcon(data, cb)
    if data.type == SanItemType.TYPE_DYN_CHEST or data.type == SanItemType.TYPE_DYN_RANDOM_CHEST then
        _GetChestRewards(data.id , cb,data.type)
        return true
    else
        return false
    end
end

-- 用于数据转换(需要按情况不断增加)
function UIicon.Data2Data_only(recv_data)
    local data = _ItemData()
    data.type    = 100
    data.id      = 3021
    data.pic     = "bailijian"
    data.tip     = true
    data.btn     = false
    data.only    = true
    return data
end

function UIicon.Data2Data_example(recv_data)
    local data = _ItemData()
    data.mode    = 1
    data.type    = 100
    data.id      = 3021
    data.name    = "这是剑这是剑"
    data.pic     = "bailijian"
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = 3
    data.qual    = 5
    data.star    = 7
    data.sign    = 0
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = true
    data.tip     = true
    data.btn     = false
    return data
end

function UIicon.BagItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num or rwd.hasNum or -1
    data.pic     = rwd.pic
    data.name    = rwd.name
    data.quality = rwd.quality or 1
    data.point   = false and rwd.isNew
    data.sign    = _IsItemChip(rwd.type)
    data.usename = false
    data.tip     = false
    data.btn     = true
    data.point   = rwd.canMerge or false
    data.rare    = rwd.rare or false
    return data    
end

--背包物品类
--物品不可点击、无tips
function UIicon.BagItemInfo(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.btn = false
    data.point = false
    return data
end
--物品点击有tips
function UIicon.ItemDataWithTips(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.tip     = true
    return data
end
--物品点击有tips
function UIicon.ItemDataWithName(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.usename = true
    return data
end
--物品点击有tips，有名字
function UIicon.ItemDataWithTipsAName(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.tip     = true
    data.usename = true
    return data
end
--物品点击有tips，有名字
function UIicon.ItemDataWithTipsANeed(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.tip     = true
    data.need    = rwd.needNum or -1
    data.intro   = rwd.intro
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.RwdData3ItemData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.tip     = true
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.ActivityFestivalPropData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.intro = rwd.intro
    data.tip     = true
    return data    
end
--同（UIicon.ItemDataWithTips）
function UIicon.FirstChargeIconData(rwd)
    local data = clone(UIicon.BagItemInfo(rwd))
    data.name = rwd.name
    data.usename = false
    data.point = false
    data.btn = true
    data.tip = true
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.SevenRewardItem(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.usename = false
    data.tip     = true
    data.intro   = rwd.intro
    data.only    = rwd.only
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.BattleResultRwdIcon(rwd)
    local data   = clone(UIicon.SacrificeRwdData(rwd))
    data.sign    = (rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_TREASURE_CHIP or rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    data.id      = rwd.itemId
    data.intro   = rwd.intro
    data.btn     = false
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.ChapterEliteRewData(rwd)
    local data   = clone(UIicon.SacrificeRwdData(rwd))
    data.id      = rwd.itemId
    data.usename = false
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.ChapterSaodangRewData(rwd)
    local data   = clone(UIicon.ChapterEliteRewData(rwd))
    data.usename = false
    return data
end
--同（UIicon.ItemDataWithTips）
function UIicon.VipItem( info )
    -- print("UIicon.EquipmentReplicaData")
    local data = clone(UIicon.BagItemData(info))
    data.id      = info.itemId
    data.type    = info.type
    data.name    = info.name
    data.pic     = info.pic
    data.quality = info.quality or 1
    data.num     = info.num
    data.need    = -1
    data.level   = -1
    data.usename = false
    data.tip     = true
    data.intro   = info.intro
    data.btn     = false
    return data
end
--同（UIicon.BagItemInfo)
function UIicon.TipData2ItemData(tip_data)
    local data = _ItemData()
    data.type    = tip_data.type
    data.id      = tip_data.id or tip_data.itemId
    data.name    = tip_data.name
    data.pic     = tip_data.pic
    data.num     = -1
    data.quality = tip_data.quality
    data.sign    = _IsItemChip(tip_data.type)
    return data
end
--同（UIicon.BagItemInfo）
function UIicon.JewelStoreItem(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.btn = false
    data.point = false
    data.usename = false
    return data
end
--同（UIicon.ItemDataWithTipsAName）
function UIicon.SacrificeRwdData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.usename = true
    data.tip     = true
    data.only    = rwd.only
    data.intro   = rwd.intro
    return data
end
--同（UIicon.ItemDataWithTipsAName）
function UIicon.KindomBattle_Reward(info)
    local data = _ItemData()
    data.type    = info.type
    data.mode    = 0
    data.id      = info.itemId
    data.pic     = info.pic or ""
    data.name    = info.name
    data.num     = info.num
    data.quality = info.quality
    data.intro   = info.intro or ""
    data.usename = true
    data.tip     = true
    data.btn     = true
    return data
end

-- 全名新赛奖励
function UIicon.AllStarGame_Reward(info)
    local data = _ItemData()
    data.type    = info.type
    data.mode    = 0
    data.id      = info.itemId
    data.pic     = info.pic or ""
    data.name    = info.name
    data.num     = info.num
    data.quality = info.quality
    data.intro   = info.intro or ""
    data.sign    = _IsItemChip(info.type)
    data.usename = false
    data.tip     = true
    data.btn     = true
    return data
end

-- 命格经验
function UIicon.SuitExpDecoData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.num = -1
    return data
end

-- 万能碎片兑换武将碎片界面
function UIicon.UniversalPieceItemData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.num = -1
    data.tip = true
    return data
end

--武将技能
function UIicon.SoliderSkillData(rwd)
    local data = _ItemData()
    data.champ_id = rwd.champId
    data.type    = 200
    data.skill_type = rwd.type
    data.id      = rwd.id
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = -1
    data.need    = -1
    data.level   = rwd.lv == 0 and -1 or rwd.lv
    data.skill_level = data.level > 0 and data.level or 0
    data.quality = rwd.quality or 0
    data.sign    = 0
    data.point   = false
    data.usename = false
    data.tip     = true
    data.btn     = false
    data.champ_id = rwd.champ_id
    return data
end
--武将属性技能
function UIicon.SoliderAttrSkillData(rwd)
    local data = clone(UIicon.SoliderSkillData(rwd))
    data.level   = -1
    return data
end

--玩家头像类
function UIicon.ArenaReportAvatar(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.otherPic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end
--三国争霸 战报自己头像
function UIicon.KindomBattle_ReportSelf(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.attPic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end
--三国争霸 战报对方头像
function UIicon.KindomBattle_ReportVs(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.defPic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end
--三国争霸 战报自己头像
function UIicon.SecretArenaRankAvatar(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.pic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--英雄头像类
function UIicon.BattleBeginHeroData(rwd)
    local data   = clone(UIicon.SacrificeRwdData(rwd))
    data.type    =  102
    data.mode    =  1
    data.usename = false
    data.btn     = false
    data.tip     = false
    return data
end
--全军连锁
function UIicon.ChainHeroItem(item)
    local data = _ItemData()
    data.type    = 9
    data.mode    = 1
    data.id      = item.vid
    data.pic     = item.pic
    data.quality = item.quality or 1
    data.num     = -1
    data.usename = false
    data.tip     = false
    return data
end
function UIicon.HeroChapterAvatar(rwd)
    local data   = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.id      = -1
    data.pic     = rwd.pic
    data.name    = rwd.name
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = 0
    data.qual    = 0
    data.sign    = 0
    data.usename = false
    data.tip     = false
    data.btn     = true
    return data
end
function UIicon.JiangxingData(rwd)
    local data   = clone(UIicon.BagItemData(rwd))
    data.mode    = 1
    data.type    = rwd.type
    data.quality = rwd.quality
    return data
end
function UIicon.JiangxingDataWithName(rwd)
    local data   = clone(UIicon.JiangxingData(rwd))
    data.usename = true
    return data
end
function UIicon.RecycleJiangxingData(rwd)
    local data   = clone(UIicon.BagItemData(rwd))
    data.mode    = 0
    data.type    = rwd.type
    data.quality = rwd.quality
    return data
end
--玩家信息的武将头像
function UIicon.PlayerInfoHeroData(info)
    local data      = _ItemData()
    data.mode       = 1
    data.type       = 9
    data.id         = info.heroId
    data.name       = info.name or info.playerName
    data.pic        = info.pic or info.heroPic
    data.quality    = info.quality
    data.usename    = false
    data.num        = -1
    return data
end

function UIicon.PlayerInfoData(info)
    local data  = clone(UIicon.PlayerInfoHeroData(info))
    data.usename = true
    data.btn = false
    return data
end

function UIicon.PlayerInfoDataWName(info)
    local data  = clone(UIicon.PlayerInfoHeroData(info))
    data.usename = true
    data.btn = true
    return data
end




--领取奖励
function UIicon.RwdData2ItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.name    = rwd.name
    data.usename = true
    data.tip     = true
    return data
end

--迷雾领取奖励
function UIicon.FogRwdData2ItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.name    = rwd.name
    if rwd.pic then
        data.pic = rwd.pic
    end
    if rwd.quality then
        data.quality = rwd.quality
    end
    data.sign    = (rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_TREASURE_CHIP or rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    data.usename = false
    data.tip     = true
    data.intro   = rwd.introAdditional
    return data
end

--BoxItem奖励
function UIicon.BoxRwd2ItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.usename = false
    data.tip     = true
    data.quality = rwd.quality or 1
    return data
end

-- 皇城奖励
function UIicon.EmperorBoxRwd2ItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.pic     = rwd.pic
    data.quality = rwd.quality or 1
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

-- 皇城官位奖励
function UIicon.EmperorFristReward(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.name    = rwd.name
    data.usename = false
    data.tip     = true
    return data
end

--奖励没有数量
function UIicon.BoxRwd2ItemData_2(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = -1
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.usename = false
    data.tip     = true
    return data
end

function UIicon.BoxRwd2ItemData_TownHall(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.name    = rwd.name
    data.usename = false
    data.tip     = true
    return data
end

function UIicon.ActivityFestivalData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.num     = rwd.needNum
    data.tip     = true
    return data    
end

function UIicon.UpBuildingItem2ItemData(d)
    local data = _ItemData()
    data.name   = d.name
    data.type   = d.type
    data.id     = d.itemId
    data.num    = -1
    data.pic    = d.pic
    data.usename = false
    data.need = d.num
    return data
end

function UIicon.TreasureHallItemInfo(rwd)
    local data = clone(UIicon.BagItemInfo(rwd))
    data.type = rwd.iconType
    data.name = rwd.name
    data.pic  = rwd.icon
    data.quality = rwd.iconQuality
    data.num = -1
    data.usename = true
    data.point = false
    return data
end

function UIicon.RecycleItemInfo(rwd)
    local data = clone(UIicon.BagItemInfo(rwd))
    data.name = rwd.name
    data.usename = true
    data.point = false
    return data
end

function UIicon.RecycleSoulData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    data.num = -1
    data.point = false
    return data
end

function UIicon.RecycleSoulIconData(rwd)
    local data = clone(UIicon.RecycleItemInfo(rwd))
    data.btn = true
    return data
end

function UIicon.GemStoneInfo(rwd)
    local data = clone(UIicon.RecycleItemInfo(rwd))
    data.num = rwd.lv
    data.btn = true
    return data
end

function UIicon.GemExpStoneData(rwd)
    local data = clone(UIicon.BagItemData(rwd))
    return data
end

function UIicon.RecycleSoulHero(heroDef)
    local data = _ItemData()
    data.mode    = 0
    data.type    = 102
    data.id      = heroDef.heroId
    data.name    = heroDef.name
    data.pic     = heroDef.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = tonumber(Config.tHERO_ID[tostring(heroDef.heroId)].aptitude)
    data.star    = 0
    data.sign    = 0
    data.nation  = heroDef.nation
    data.army    = heroDef.role
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

function UIicon.RecycleAwake(heroDef)
    local data = _ItemData()
    data.mode    = 0
    data.type    = heroDef.type
    data.id      = heroDef.heroId
    data.name    = heroDef.name
    data.pic     = heroDef.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = heroDef.quality
    data.star    = 0
    data.sign    = 0
    data.nation  = heroDef.nation
    data.army    = heroDef.role
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

function UIicon.RecycleChariot(info)
    local data = _ItemData()
    data.mode    = 0
    data.type    = info.picType
    data.id      = info.chariotId
    data.name    = info.name
    data.pic     = info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = info.quality or 1
    data.star    = 0
    data.sign    = 0
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

--布阵界面
function UIicon.HeroFormationAvatar(heroDef)
    local data = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.id      = heroDef.hero_id
    data.name    = heroDef.name
    data.pic     = heroDef.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = heroDef.quality
    data.qual    = heroDef.quality_sub_lv
    data.star    = heroDef.star
    data.sign    = 0
    data.nation  = heroDef.nation
    data.army    = heroDef.role
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

function UIicon.MailPrivAvatar(rwd)
    local data   = _ItemData()
    data.mode    = rwd.mode or 1
    data.type    = 102
    data.id      = rwd.playerId or rwd.senderId or rwd.targetId
    data.pic     = rwd.playerPic or rwd.senderPic or rwd.targetPic
    data.name    = rwd.playerName or rwd.senderName or rwd.targetName
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = 0
    data.qual    = 0
    data.sign    = 0
    data.intro   = rwd.introAdditional
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

function UIicon.HeroCultivateAvatar(heroDef)
    local data   = clone(UIicon.HeroFormationAvatar(heroDef))
    data.mode    = 1
    data.usename = false
    data.btn     = true
    return data
end

function UIicon.HeroFateAvatar(heroDef)
    local data   = clone(UIicon.HeroFormationAvatar(heroDef))
    data.type    = 102
    data.mode    = 1
    data.usename = false
    data.btn     = false
    return data
end

function UIicon.HeroOfficialItem(rwd)
    local data   = _ItemData()
    data.mode    = 0
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.pic     = rwd.num == 0 and "none" or rwd.pic
    data.name    = rwd.name
    data.quality = rwd.quality
    data.usename = false
    data.btn     = true
    data.tip     = false
    return data
end



--武将属性技能
function UIicon.HeroAwakeSkillData(rwd)
    local data = clone(UIicon.SoliderSkillData(rwd))
    data.level = -1
    data.name  = rwd.name
    data.usename = true
    return data
end

--装备、宝物
function UIicon.SoliderEquipData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.pic     = rwd.pic
    data.quality = rwd.quality or 1
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--装备、宝物碎片
function UIicon.SoliderEquipMaterialData(rwd)
    local data   = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId or 0
    data.name    = rwd.name or ""
    data.pic     = rwd.pic
    data.quality = rwd.quality or 1
    data.sign    = 1
    data.num     = rwd.hasNum
    data.need    = rwd.num
    data.level   = -1
    data.usename = false
    data.tip     = true
    data.btn     = true
    return data
end

-- 装备觉醒材料
function UIicon.SoliderEquipMergeData(rwd)
    local data   = clone(UIicon.SoliderEquipMaterialData(rwd))
    data.sign    = -1
    data.usename = true
    return data
end

--装备副本
function UIicon.EquipmentReplicaData( info )
    -- print("UIicon.EquipmentReplicaData")
    local data = _ItemData()
    data.id      = info.itemId
    data.type    = info.type
    data.name    = info.name
    data.pic     = info.pic
    data.quality = info.quality or 1
    data.num     = info.num
    data.need    = -1
    data.level   = -1
    data.usename = false
    data.tip     = true
    data.btn     = false
    data.sign    = (info.type == SanItemType.TYPE_CHIP or info.type == SanItemType.TYPE_TREASURE_CHIP or info.type == SanItemType.TYPE_CHIP or info.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    return data
end

--议政厅 武将头像
function UIicon.TownHall_HeroItem(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.pic
    data.quality = info.aptitude
    data.level   = info.lv
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

-- 议政厅
function UIicon.TownHall_HeroItem2(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.pic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--议政厅 宝箱奖励
function UIicon.TownHall_Reward(rwd)
    -- local data = _ItemData()
    -- data.type    = rwd.type
    -- data.id      = rwd.itemId
    -- data.name    = rwd.name
    -- data.pic     = rwd.pic
    -- data.quality = rwd.quality or 1
    -- data.num     = rwd.num or 1
    -- data.usename = false
    -- data.tip     = true
    local data   = clone(UIicon.BagItemInfo(rwd))
    data.tip     = true
    data.usename = false
    return data
end

--皇城争霸 主界面面板英雄头像
function UIicon.Emperor_MainPanelHero(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.pic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end
--皇城争霸 战报英雄头像
function UIicon.Emperor_ReportHero(info)
    local data = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.pic     = info.pic
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end
function UIicon.Emperor_MovePic(info)
    local data = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.pic     = info.pic
    data.name    = info.name
    data.usename = true
    data.tip     = false
    data.btn     = false
    return data
end
--皇城争霸 规则
function UIicon.Emperor_Rule(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.usename = false
    data.tip     = true
    return data
end

--三国争霸 排名头像
function UIicon.KindomBattle_RankAvatar(info)
    local data = _ItemData()
    data.type    = 102
    data.mode    = 1
    data.pic     = info.pic
    data.name    = info.name
    data.usename = false
    data.tip     = false
    data.btn     = true
    return data
end

-- 选服 玩家头像
function UIicon.ServerSelect_Avatar(info)
    local data = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.pic     = info.rolePic
    data.usename = true
    data.tip     = false
    data.btn     = false
    data.name    = info.roleName
    return data
end

--装备、宝物icon
function UIicon.CultivateEquipIconData(rwd)
    local data = _ItemData()
    data.type    = rwd.current and rwd.current.type or 0
    data.pic     = rwd.current and rwd.current.pic or ""
    data.quality = rwd.current and rwd.current.quality or 0
    data.name    = rwd.current and rwd.current.name or ""
    data.id      = rwd.itemId
    data.num     = -1
    data.need    = -1
    data.level   = rwd.current and rwd.current.lv or -1
    data.star    = rwd.current and rwd.current.star or 0
    data.usename = false
    data.tip     = false
    data.btn     = true
    return data
end

--宝物升星材料
function UIicon.TreasureUpstarMaterialData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    data.id    = rwd.itemId
    data.usename = true
    return data
end

--宝物精炼材料
function UIicon.TreasureRefineMaterialData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.quality = rwd.quality or 1
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.usename = false
    data.tip     = true
    data.btn     = false
    return data
end

--装备icon
function UIicon.CultivateEquipmentData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    return data
end

--宝物icon(没有星级)
function UIicon.CultivateTreasureData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    data.btn   = UnLockMgr.GetUnLockState(UnLock.TREA)
    data.star  = 0
    return data
end

--加号icon
function UIicon.CultivateTreasureAddData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    return data
end

function UIicon.CultivateEquipAddData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    return data
end

--装备icon(重生)
function UIicon.RecycleEquipmentData(rwd)
    local data = clone(UIicon.CultivateEquipIconData(rwd))
    data.point    = false
    data.btn      = false
    data.star     = 0
    data.tip      = true
    return data
end

function UIicon.SoliderUpQualityData(rwd)
    local data = clone(UIicon.HeroFormationAvatar(rwd))
    data.mode    = 1
    data.star    = 0
    data.nation  = -1
    data.army    = -1
    data.usename = false
    return data
end

function UIicon.SoliderUpQualityWithNameData(rwd)
    local data = clone(UIicon.SoliderUpQualityData(rwd))
    data.name = rwd.name .. ((rwd.quality_lv == 1) and "" or ("+" .. rwd.quality_lv-1))
    data.usename = true
    return data
end

function UIicon.SoliderUpStarWithNameData(rwd)
    local data = clone(UIicon.SoliderUpQualityData(rwd))
    data.name = rwd.name .. ((rwd.quality_sub_lv == 0) and "" or ("+" .. rwd.quality_sub_lv))
    data.usename = true
    data.star = rwd.star
    data.qual = 0
    return data
end

function UIicon.SoliderExpColumnData(rwd)
    local data = _ItemData(rwd)
    data.type = rwd.type or 0
    data.id   = rwd.itemId or 0
    data.pic  = rwd.hasNum == 0 and "" or rwd.pic
    data.num  = rwd.hasNum == 0 and -1 or rwd.hasNum
    data.quality = rwd.quality
    data.sign  = -1
    data.usename = false
    data.tip  = false
    data.btn     = true
    return data
end

function UIicon.SoliderUpgradeProp(rwd)
    local data = _ItemData(rwd)
    data.type  = rwd.type
    data.id    = rwd.itemId
    data.name  = rwd.name
    data.pic   = rwd.pic
    data.quality = rwd.quality
    data.usename = false
    data.tip  = true
    data.btn     = true
    return data
end

function UIicon.SoliderUpstarData(rwd)
    local data   = UIicon.SacrificeRwdData(rwd)
    data.sign    = (rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_TREASURE_CHIP or rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    data.id      = rwd.itemId
    data.num     = -1
    return data
end

function UIicon.DrawCardData(rwd)
    local data
    if rwd.heroInfo then
        data = UIicon.TavernHeroData(rwd.heroInfo)
        data.mode = 0
    else
        data = UIicon.SacrificeRwdData(rwd)
        data.sign = (rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_TREASURE_CHIP or rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    end
    return data
end

function UIicon.DrawCardCostData(info)
    local data      = _ItemData()
    data.name       =  info.itemName
    data.type       =  info.itemType
    data.id         =  info.itemId
    return data
end

function UIicon.TavernHeroData(info)
    local data      = _ItemData()
    data.mode       = 1
    data.type       = 9
    data.id         = info.heroId
    data.name       = info.name
    data.pic        = info.pic
    data.quality    = info.aptitude
    data.usename    = true
    data.num        = -1
    return data
end

--武将碎片
function UIicon.SoliderAvatarPiece(heroDef)
    local data = _ItemData(heroDef)
    data.type    = 102
    data.id      = heroDef.hero_id
    data.name    = heroDef.name
    data.pic     = heroDef.pic
    data.num     = heroDef.hasNum
    data.need    = -1
    data.level   = -1
    data.quality = heroDef.quality
    data.sign    = 1
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--武将升品英雄碎片
function UIicon.SoliderUpQualityChip(rwd)
    local data   = UIicon.SoliderAvatarPiece(rwd)
    data.id      = rwd.itemId
    data.need    = rwd.num
    data.quality = rwd.quality
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

--武将升品材料
function UIicon.SoliderUpQualityMaterial(rwd)
    local data = _ItemData(rwd)
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.hasNum
    data.need    = rwd.num
    data.level   = -1
    data.quality = rwd.quality
    data.sign    = -1
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

--武将神兵锻造或突破材料
function UIicon.SoliderDivineWeaponMaterial(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.hasNum
    data.need    = rwd.num
    data.sign    = _IsItemChip(data.type)
    data.quality = rwd.quality or 1
    data.usename = true
    data.tip     = true
    return data
end

--TreasureClear
function UIicon.TreasureClearStoneItemData(rwd)
    local data = _ItemData(rwd)
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.hasNum
    data.need    = rwd.num
    data.level   = -1
    data.quality = rwd.quality
    data.sign    = -1
    data.point   = false
    data.usename = true
    data.tip     = true
    data.btn     = true
    return data
end

function UIicon.UniversalConvertPiece(rwd)
    local data = _ItemData(rwd)
    data.type    = 101
    data.id      = 1000
    data.num     = rwd.hasNum
    data.pic     = "wannengsuipian"
    data.sign    = 0
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--战役奖励
function UIicon.WwarRwd(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.pic     = rwd.pic
    data.num     = -1
    data.usename = false
    data.tip     = true
    return data
end

--我要变强
function UIicon.PowerItemRwd(rwd)
    local data   = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.pic     = rwd.pic
    data.num     = -1
    data.quality = 5
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

-- 用户头像
function UIicon.RolePics( item )
    local data = _ItemData()
    data.mode    = 1
    data.type    = 102
    data.id      = 0
    data.pic     = item.pic or item.playerPic
    data.quality = 1
    data.num     = -1
    data.usename = false
    data.tip     = false
    data.headframe = item.headframe or "hf_default"
    return data
end

-- 用户头像带名字
function UIicon.RolePicsWithName( item )
    local data = UIicon.RolePics(item)
    data.name    = item.name or item.playerName
    data.usename = true
    return data
end

function UIicon.EvtRewardItem(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.point   = false
    data.usename = false
    data.tip     = false
    return data
end

function UIicon.StoreItem(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.sign    = _IsItemChip(data.type)
    data.quality = rwd.quality or 1
    data.usename = false
    data.tip     = false
    return data
end

function UIicon.MysteryStroeItem( rwd )
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.sign    = (rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_TREASURE_CHIP or rwd.type == SanItemType.TYPE_CHIP or rwd.type == SanItemType.TYPE_EQUIPMENT_MATERIAL) and 1 or 0
    data.usename = false
    data.tip     = false
    return data
end

--城池事件
function UIicon.WorldEvtRwdItem(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.usename = false
    data.tip     = false
    return data
end

function UIicon.FeatRankHeroDatas(info)
    local data = _ItemData()
    data.type    = 102
    data.pic     = info.pic
    data.usename = false
    data.tip     = false
    data.btn     = true
    data.mode    = 1
    return data
end

function UIicon.FeatLotteryDatas(info)
    local data = _ItemData()
    data.type    = info.type
    data.id      = info.itemId
    data.name    = info.name
    data.pic     = info.pic
    data.num     = info.num
    data.quality = info.quality or 1
    data.usename = false
    data.tip     = true
    data.btn     = true
    data.mode    = 0
    return data
end

--玩家信息的装备、宝物icon
function UIicon.PlayerInfoEquip(info)
    local data = _ItemData()
    data.type    = info.type or 0
    data.pic     = info.pic
    data.quality = info.quality or 1
    data.num     = -1
    data.need    = -1
    data.level   = info.lv or 0
    data.star    = info.star or 0
    data.usename = false
    data.tip     = false
    data.btn     = true
    return data
end


--玩家信息的武将头像
function UIicon.WorldCatchRwd(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.quality = rwd.quality or 1
    data.num     = rwd.num or 1
    data.usename = false
    data.tip     = true
    return data
end

--事件奖励
function UIicon.WorldEvtRwd(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.usename = false
    data.tip     = true
    return data
end

--宝箱预览
function UIicon.WorldBoxPre(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num or 1
    data.quality = rwd.quality or 1
    data.usename = true
    data.tip     = false
    return data
end

--军令显示
function UIicon.BoxToken2ItemData(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.id
    data.num     = rwd.num
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.usename = true
    data.tip     = true
    return data
end

--战车工房
function UIicon.ChariotCastChipItemData(info)
    local data = _ItemData()
    data.mode    = 0
    data.type    = tonumber(info.type)
    data.id      = 0
    data.name    = " "
    data.pic     = info.chipPic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = info.quality
    data.qual    = 5
    data.star    = 0
    data.sign    = 1
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end


--战车队伍
function UIicon.ChariotQueItemData(info)
    local data = _ItemData()
    data.mode    = 0
    data.type    = tonumber(info.picType)
    data.id      = info.itemId
    data.name    = info.name
    data.pic     = info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = info.quality
    data.qual    = 5
    data.star    = 0
    data.sign    = 1
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = false
    return data
end

--战车布阵
function UIicon.ChariotFormationItemData(info)
    local data = _ItemData()
    data.mode    = 1
    data.type    = tonumber(info.picType)
    data.id      = info.itemId
    data.name    = info.name
    data.pic     = info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = info.quality
    data.qual    = 5
    data.star    = 7
    data.sign    = 1
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = false
    return data
end

--战车养成
function UIicon.ChariotDevelopItemData(info)
    local data = _ItemData()
    data.mode    = 1
    data.type    = tonumber(info.picType)
    data.id      = info.chariotId
    data.name    = info.name
    data.pic     = info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality = info.quality
    data.qual    = 5
    data.star    = 0
    data.sign    = 1
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

function UIicon.ChariotSkillItemData(info)
    local data = _ItemData()
    data.mode    = 0
    data.skill_type = info.type
    data.type    = 200
    data.id      = info.id
    data.name    = info.name
    data.pic     = info.pic
    data.num     = -1
    data.need    = -1
    data.level   = -1
    data.quality =  5
    data.qual    = 5
    data.star    = 0
    data.sign    = 1
    data.nation  = 2
    data.army    = 3
    data.point   = false
    data.usename = false
    data.tip     = true
    data.btn     = false
    return data
end

--战车养成
function UIicon.ChariotDevelopImproveItemData(rwd)
    local data = _ItemData(rwd)
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.hasNum
    data.need    = rwd.num
    data.level   = -1
    data.quality = rwd.quality
    data.sign    = -1
    data.point   = false
    data.usename = true
    data.tip     = false
    data.btn     = true
    return data
end

--国家战报玩家信息的武将头像
function UIicon.NationPlayerInfoHeroData(info)
    local data      = _ItemData()
    data.mode       = 1
    data.type       = 9
    -- data.id         = info.heroId
    -- data.name       = info.name
    data.pic        = info.playerPic
    data.quality    = info.quality or 3
    data.usename    = false
    data.num        = -1
    data.tip        = false
    return data
end

--评价奖励
function UIicon.CommentRwd(rwd)
    local data = _ItemData(rwd)
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.num     = rwd.num
    data.pic     = rwd.pic
    data.quality = rwd.quality
    data.sign    = -1
    data.point   = false
    data.tip     = false
    return data
end

--评价奖励
function UIicon.CelebrityItemData(info)
    local data = _ItemData(info)
    data.type    = info.type
    data.id      = info.itemId
    data.num     = -1
    data.pic     = info.pic
    data.quality = info.quality
    data.name    = info.name
    data.sign    = _IsItemChip(data.type)
    data.point   = false
    data.tip     = true
    data.usename = false
    return data
end

function UIicon.EvtBfmsRwd(rwd)
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.point   = false
    data.usename = false
    data.tip     = false
    return data
end

function UIicon.DynastyTalentData( info )
    local data = _ItemData()
    data.type    = info.type
    data.id      = info.talentId
    data.name    = info.name or ""
    data.pic     = info.pic
    data.num     = -1
    data.quality = 5
    data.point   = false
    data.usename = false
    data.tip     = false
    data.btn     = true
    return data
end

function UIicon.FinalGodExchangeData( info )
    local data = _ItemData()
    data.mode    = 1
    data.type    = 9
    data.id      = info.heroId
    data.name    = info.name or ""
    data.pic     = info.pic
    data.num     = -1
    data.quality = info.quality
    data.usename = true
    data.btn     = info.hasHero
    return data
end

function UIicon.FeatsActivityItem( rwd )
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.name    = rwd.name
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.quality = rwd.quality or 1
    data.point   = false
    data.usename = false
    data.tip     = true
    return data
end

function UIicon.AllStarVoteRewardItem( rwd )
    local data = _ItemData()
    data.type    = rwd.type
    data.id      = rwd.itemId
    data.pic     = rwd.pic
    data.num     = rwd.num
    data.name     = rwd.name
    data.quality = rwd.quality or 1
    data.tip     = true
    data.usename = true
    return data
end