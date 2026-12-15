
UIRank = UIRank or {}

local rank_data = {
    -- self?
    myself          = false,-- 是不是玩家自己
    bg_type         = 1,    -- 底条样式(1;2;3可选)
    img_select      = false,-- 选中外框(默认没有)
    -- part 1
    rank            = -1,   -- 排名(-1:不显示排名，显示官位)
    rank_range      = 0,    -- 排名的范围(0表明不显示)
    officer         = "",   -- 官位
    -- part 2
    icon_data       = nil,  -- 玩家头像(UIicon item_data)
    icon_fun        = nil,  -- 点击玩家头像的回调
    name            = "",   -- 玩家名字
    level           = -1,   -- 等级
    force           = -1,   -- 所属阵营(-1:不显示阵营，显示玩家)
    force_pos       = -1,   -- 阵营icon位置
    force_intro     = nil,  -- 阵营额外描述
    -- part 3
    number          = 0,    -- 排名数值
    number_pos      = 3,    -- 数值位置(默认放第三个)
    number_font     = nil,  -- 数值字体
    -- part 4
    time_num        = -1,   -- 特殊数值(-1:不显示该数值，显示奖励)
    reward_data_1   = nil,  -- 奖励1(UIicon item_data)
    reward_data_2   = nil,  -- 奖励2(UIicon item_data)
    rewards         = nil,
    search_func     = nil   -- 点击查询按钮回调
}
local function _RankData()
    return clone(rank_data)
end

-- 获得一个默认的排行填充数据结构rank_data
function UIRank.CreateRankData()
    return _RankData()
end

local function RankItem(ui, data, func,idx)
    -- btn
    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    if func and "function" == type(func) then
        btn:Show()
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, func)
    else
        btn:Hide()
        btn:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
    end
    -- self
    local bg = wolf.UnitUIMgr:GetUINode(ui, "bg")
    if data.myself then
        if 1 == data.bg_type then
            bg:SetImageInfo("common_guojiarenwu_paimingtiao_lv")
        elseif 2 == data.bg_type then
            bg:SetImageInfo("huangcheng_paihangbang_ziji_bg")
        elseif 3 == data.bg_type then
            bg:SetImageInfo("sanguo_paihang_ziji")
        end
        local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")
        if data.img_select and img_select then
            img_select:Show()
        end
    else
        if 1 == data.bg_type then
            bg:SetImageInfo("common_guojiarenwu_paimingtiao_lan")
        elseif 2 == data.bg_type then
            bg:SetImageInfo("huangcheng_paihangbang_wanjia_bg")
        elseif 3 == data.bg_type then
            bg:SetImageInfo("sanguo_paihang_wanjia")
        end
        local img_select = wolf.UnitUIMgr:GetUINode(ui, "img_select")
        if data.img_select and img_select then
            img_select:Hide()
        end
    end
    -- part 1
    local rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local officer = wolf.UnitUIMgr:GetUINode(rank, "CC_officer")
    local num     = wolf.UnitUIMgr:GetUINode(rank, "num")
    local num_img = wolf.UnitUIMgr:GetUINode(rank, "img")
    local no_list = wolf.UnitUIMgr:GetUINode(rank, "no_list")
    local no_list_rang = wolf.UnitUIMgr:GetUINode(rank, "no_list_rang")
    if not officer then
        wolf.UnitUIMgr:GetUINode(rank, "officer"):Hide()
    end
    -- officer:Hide()
    num    :Hide()
    num_img:Hide()
    no_list:Hide()
    no_list_rang:Hide()
    if data.rank_range > 0 then
        no_list_rang:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("feat_no_rank_rang"),data.rank_range))
    else
        no_list_rang:SetTextStr("")
    end

    if -1 == data.rank then
        officer:Show()
        if data.officer_name ~= nil then
            officer:SetIndex(1)
            wolf.UnitUIMgr:GetUINode(officer, "officer_2"):SetTextStr(data.officer)
            wolf.UnitUIMgr:GetUINode(officer, "officer_2/name"):SetTextStr(data.officer_name)
        else
            officer:SetIndex(0)
            wolf.UnitUIMgr:GetUINode(officer, "officer_1"):SetTextStr(data.officer)
        end
    else
        if 0 == data.rank then
            no_list:Show()
            no_list_rang:Show()
        elseif data.rank >= 1 and data.rank <= 3 then
            num_img:Show()
            num_img:SetIndex(data.rank - 1)
        elseif data.rank == 99999 then
            num_img:Show()
            num_img:SetIndex(3)
        else
            num:Show()
            num:SetTextStr(data.rank)
        end
    end
    -- part 2
    local player = wolf.UnitUIMgr:GetUINode(ui, "player")
    local icon  = wolf.UnitUIMgr:GetUINode(player, "icon")
    local name  = wolf.UnitUIMgr:GetUINode(player, "name")
    local level = wolf.UnitUIMgr:GetUINode(player, "level")
    local force = wolf.UnitUIMgr:GetUINode(player, "force")
    icon :Hide()
    name :Hide()
    level:Hide()
    force:Hide()
    print("0-0")
    print(data.force)
    print(data.force_pos)
    if -1 == data.force or data.force_pos ~= 2 then
        icon :Show()
        name :Show()
        level:Show()
        local func = nil
        if data.icon_fun then
            func = function ( ... )
                data.icon_fun(idx,icon)
            end
        end
        icon:SetVisible(data.icon_data ~= nil)
        if data.icon_data then
            data.icon_data.btn = true -- 强制设置为true来响应点击事件
            UIicon.SetItem(icon, data.icon_data,func)
            name :SetTextStr(data.name)
            -- level:SetTextStr(data.level .. wolf.TranslateMgr:GetInstance():GetText("san_slg_common_lv_2"))
            level:SetTextStr(string.format(Utils.GetString("hero_avatar_lv"), data.level))
        end
    elseif data.force_pos == 2 then
        force:Show()
        force:SetImageInfo("common_zhenying_" .. Utils.GetAreaType(data.force))
        Utils.GetNationAlias(force, data.force)
        if data.force_intro and string.len(data.force_intro) > 1 then
            local pos = cc.p(icon:GetLocalPos().x + icon:GetSize().x / 2,force:GetLocalPos().y)
            force:SetLocalPos(pos)
            local size = force:GetSize()
            name:SetTextStr(data.force_intro)
            name:SetLocalPos(cc.p(pos.x + size.x + 5, pos.y + size.y / 2 - name:GetSize().y / 2))
            name:Show()
        end
    end
    -- part 3
    local num = wolf.UnitUIMgr:GetUINode(ui, "num/num")
    if type(data.number) == "number" then
        num:SetTextStr(Utils.NumberFormat(data.number))
    else
        num:SetTextStr(data.number)
    end

    force = wolf.UnitUIMgr:GetUINode(ui, "force")
    if data.force_pos == 3 then
        force:SetImageInfo("common_zhenying_" .. Utils.GetAreaType(data.force))
        Utils.GetNationAlias(force, data.force)
        force:Show()
    else
        force:Hide()
    end

    -- part 4
    local reward = wolf.UnitUIMgr:GetUINode(ui, "reward")
    local time   = wolf.UnitUIMgr:GetUINode(reward, "time")
    local icon_1 = wolf.UnitUIMgr:GetUINode(reward, "icon_1")
    local icon_2 = wolf.UnitUIMgr:GetUINode(reward, "icon_2")
    local icon_3 = wolf.UnitUIMgr:GetUINode(reward, "icon_3")
    time  :Hide()
    icon_1:Hide()
    icon_2:Hide()
    icon_3:Hide()
    local reward_1 = reward:GetChildByName("reward_1", true)
    local reward_2 = reward:GetChildByName("reward_2", true)
    reward_1:Hide()
    reward_2:Hide()

    local function ShowReward( evt )
        local item = evt:GetData_object()
        local idx = item:GetIndex() + 1
        local ui = item:GetUIControl()
        local reward = data.rewards[idx]
        reward = UIicon.SacrificeRwdData(reward)
        reward.usename = false
        UIicon.SetItem(ui, reward)
    end

    local reward_box = wolf.UnitUIMgr:GetUINode(reward, "reward_box")
    if reward_box then 
        reward_box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show,ShowReward)
        reward_box:Hide()
    end
    if -1 == data.time_num then
        if data.reward_data_1 then
            if data.reward_data_2 then
                icon_1:Show()
                icon_2:Show()
                reward_1:Show()
                reward_2:Show()
                icon_1:AddChild(reward_1)
                icon_2:AddChild(reward_2)
                UIicon.SetItem(reward_1, data.reward_data_1)
                UIicon.SetItem(reward_2, data.reward_data_2)
            else
                icon_3:Show()
                reward_1:Show()
                icon_3:AddChild(reward_1)
                UIicon.SetItem(reward_1, data.reward_data_1)
            end
        elseif data.rewards and #data.rewards > 1 then
            reward_box:SetItemNum(#data.rewards)
            reward_box:Show()
        end
    else
        time:Show()
        time:SetTextStr(data.time_num)
    end

    if data.number_pos == 3 then
        local num = wolf.UnitUIMgr:GetUINode(ui, "num")
        num:SetLocalPos(cc.p(500,num:GetLocalPos().y))
    elseif data.number_pos == 4 then
        local num = wolf.UnitUIMgr:GetUINode(ui, "num")
        num:SetLocalPos(cc.p(reward:GetLocalPos().x + reward:GetSize().x / 2 - num:GetSize().x / 2,num:GetLocalPos().y))
    end

    if data.number_font then
        num:SetTextTemplate(data.number_font)
    else
        num:SetTextTemplate("new_common_18")
    end

    local searcg_btn_bg = wolf.UnitUIMgr:GetUINode(ui, "searcg_btn_bg")
    -- searcg_btn_bg:Hide()
    if data.search_func and "function" == type(data.search_func) then
        local btn = wolf.UnitUIMgr:GetUINode(searcg_btn_bg, "btn")
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
            data.search_func(idx)
        end)
        searcg_btn_bg:Show()
    else

        searcg_btn_bg:Hide()
    end
end

-- ui       (模板节点)
-- height   (高度)
-- num      (总数量)
-- func     (取数据的接口，接受index做为参数，返回rank_data结构)
-- title_1  (第一段标题)
-- title_2  (第二段标题)
-- title_3  (第三段标题)
-- title_4  (第四段标题)
-- on_head  (到头回调)
-- on_tail  (到尾回调)
-- func_btn (点击条后回调，接受index做为参数)
-- rank_data_self (自己固定显示在最上面且不可滑动时，传入该数据(rank_data))
function UIRank.InitUI(ui, height, num, func, title_1, title_2, title_3, title_4, on_head, on_tail, func_btn, rank_data_self,ignoreTemp)
    --
    DownloadMgr.DeleteAllDownload("UIRank")
    --
    if not ui then
        print("UIRank.InitUI nil ui")
        return
    end
    -- if not num or (num < 1  and not rank_data_self)then
    --     print("UIRank.InitUI nil num")
    --     return
    -- end
    if not func or "function" ~= type(func) then
        print("UIRank.InitUI nil func")
        return
    end
    if not height  then height  = 480 end
    if not title_1 then title_1 = ""  end
    if not title_2 then title_2 = ""  end
    if not title_3 then title_3 = ""  end
    if not title_4 then title_4 = ""  end
    --
    local title     = wolf.UnitUIMgr:GetUINode(ui, "title")
    local rank      = wolf.UnitUIMgr:GetUINode(ui, "rank")
    local scroll_bg = wolf.UnitUIMgr:GetUINode(ui, "scroll_bg")
    --
    local ui_type = ui:GetTemplateName()
    if "common_rank" == ui_type then
        title:SetLocalPos(cc.p(title:GetLocalPos().x, height-45))
        UIHelper.SetUISize(rank, rank:GetSize().w, height-50)
        UIHelper.SetUISize(scroll_bg, scroll_bg:GetSize().w, height-50)
    elseif "common_rank_self" == ui_type then
        local rank_self = wolf.UnitUIMgr:GetUINode(ui, "rank_self")
        rank_self:SetLocalPos(cc.p(title:GetLocalPos().x + 10, height-80))
        title:SetLocalPos(cc.p(title:GetLocalPos().x, height-125))
        UIHelper.SetUISize(rank, rank:GetSize().w, height-130)
        UIHelper.SetUISize(scroll_bg, scroll_bg:GetSize().w, height-130)
        --
        if rank_data_self then
            RankItem(rank_self, rank_data_self)
            --
            if rank_data_self.icon_data ~= nil then
                local player = wolf.UnitUIMgr:GetUINode(rank_self, "player")
                local icon  = wolf.UnitUIMgr:GetUINode(player, "icon")
                DownloadMgr.AddDownloadPic("UIRank", rank_data_self.icon_data.pic, icon, 0)
            end
            rank_self:Show()
        else
            rank_self:Hide()
        end
    elseif ignoreTemp then
        
    else
        print("UIRank.InitUI ui is not common_rank or common_rank_self")
        return
    end
    --
    local rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    --
    local function ShowItem(evt)
        local item = evt:GetData_object()
        local btn = nil
        if func_btn and "function" == type(func_btn) then
            btn = function() func_btn(item:GetIndex()) end
        end
        local data = func(item:GetIndex())
        RankItem(item:GetUIControl(), data, btn, item:GetIndex())
        --
        if data.icon_data ~= nil then
            local player = wolf.UnitUIMgr:GetUINode(item:GetUIControl(), "player")
            local icon  = wolf.UnitUIMgr:GetUINode(player, "icon")
            DownloadMgr.AddDownloadPic("UIRank", data.icon_data.pic, icon, item:GetIndex() + 1)
        end
    end
    local function HideItem(evt)
        DownloadMgr.DeleteDownloadPic("UIRank", evt:GetData_int() + 1)
    end
    rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, ShowItem)
    rank:AddEventLua(Evt.Evt_Core_UI_Box_Item_Hide, HideItem)
    --
    rank:SetItemNum(num)
    --
    scroll_bg:SetVisible(rank:GetScrollLength() > 0)
    --
    local ui_title_1 = wolf.UnitUIMgr:GetUINode(title, "rank")
    local ui_title_2 = wolf.UnitUIMgr:GetUINode(title, "player")
    local ui_title_3 = wolf.UnitUIMgr:GetUINode(title, "num")
    local ui_title_4 = wolf.UnitUIMgr:GetUINode(title, "reward")
    ui_title_1:SetTextStr(title_1)
    ui_title_2:SetTextStr(title_2)
    ui_title_3:SetTextStr(title_3)
    ui_title_4:SetTextStr(title_4)
    --
    local function Head()
        if on_head and "function" == type(on_head) then
            on_head()
        end
    end
    local function Tail()
        if on_tail and "function" == type(on_tail) then
            on_tail()
        end
    end
    rank:AddEventLua(Evt.Evt_Core_UI_Box_Head, Head)
    rank:AddEventLua(Evt.Evt_Core_UI_Box_Tail, Tail)
end

-- 用于中途增加元素数量
-- ui       (模板节点)
-- num      (总数量)
-- before   (是否在前面添加，不填时默认往后)
function UIRank.RefreshUI(ui, num, before)
    if not ui then
        print("UIRank.RefreshUI nil ui")
        return
    end
    if not num or num < 1 then
        print("UIRank.RefreshUI nil num")
        return
    end
    if not before then before = false end
    --
    local ui_type = ui:GetTemplateName()
    if ui_type ~= "common_rank" and ui_type ~= "common_rank_self" then
        print("UIRank.RefreshUI ui is not common_rank or common_rank_self")
        return
    end
    --
    local rank = wolf.UnitUIMgr:GetUINode(ui, "rank")
    if num <= rank:GetItemNum() then
        print("UIRank.RefreshUI num <= rank:GetItemNum()")
        return
    end
    local num_add = num - rank:GetItemNum()
    local cur_scroll = rank:GetCurScroll()
    rank:SetItemNum(num)
    if before then
        rank:SetCurScroll(cur_scroll + num_add*(rank:GetItemLength()+rank:GetSpaceLength()), true)
    else
        rank:SetCurScroll(cur_scroll, true)
    end
end
