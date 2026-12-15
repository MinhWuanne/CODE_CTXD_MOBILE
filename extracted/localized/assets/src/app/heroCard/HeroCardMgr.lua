HeroCardMgr = tableEx("HeroCardMgr", HeroCardMgr)

HeroCardMgr.RECRUIT_TYPE = {Recruit = 0, NoRecruit = 1}

function HeroCardMgr.Init()
end

function HeroCardMgr.Free()
end

function HeroCardMgr.Alloc()
	HeroCardMgr.layout_main = nil
    HeroCardMgr.isOver = true

    HeroCardMgr.hero_recruit = {}
    HeroCardMgr.hero_unrecruit = {}
end

function HeroCardMgr.Start(show_tab)
	HeroCardMgr.Alloc()
    HeroCardMgr.layout_main = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/hero_card.layout")
    wolf.UnitUIMgr:GetInstance():ToTop(HeroCardMgr.layout_main)    
    wolf.UnitUIMgr:GetInstance():ShowUI(HeroCardMgr.layout_main)

    HeroCardMgr.ui_hero_card = wolf.UnitUIMgr:GetUINode(HeroCardMgr.layout_main, "Layout_hero_card/panel_hero_card")
    HeroCardMgr.ui_hero_card:Hide()
    --
    HeroCardMgr.isOver = false

    HeroCardMgr.ShowHeroCardView(show_tab)
end

function HeroCardMgr.Over()
	wolf.UnitUIMgr:GetInstance():RemoveUI(HeroCardMgr.layout_main)
    HeroCardMgr.last_cnt = HeroCardMgr.GetHeroBattleCnt()
    HeroCardMgr.hero_recruit = {}
    HeroCardMgr.hero_unrecruit = {}
	HeroCardMgr.Alloc()
    PageMgr.CloseMgrViews("HeroCardMgr")
end

function HeroCardMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/hero_card.layout")
    HeroCardMgr.Alloc()
end

function HeroCardMgr.ShowHeroCardView(show_tab)
    HeroCardMgr.hero_card = (require "src.app.heroCard.view.HeroCardView").new(HeroCardMgr.ui_hero_card)
    HeroCardMgr.hero_card:Start(show_tab)
    
    UITitle.SetTitle("HeroCardMgr", "hero_card.layout", 0, "title_zhenrong")
end

--------------------------------------------------------------------------------------------

local function SortHeroArray(a, b)
    if a.armyId ~= 0 and b.armyId == 0 then
        return true
    else
        if a.qualLv > b.qualLv then
            return true
        else
            if a.fightPower > b.fightPower then
                return true
            else
                return false
            end
        end
    end
end

function HeroCardMgr.GetAllHeros(recruit_type, callback)
    if (1 == recruit_type and #HeroCardMgr.hero_recruit ~= 0) or
        (0 == recruit_type and #HeroCardMgr.hero_unrecruit ~= 0) then
        if callback then
            callback()
        end
        return
    end
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if not HeroCardMgr.isOver then
                if 1 == recruit_type then
                    HeroCardMgr.hero_recruit = recv_data.data
                else
                    HeroCardMgr.hero_unrecruit = recv_data.data
                end
                if nil ~= callback then
                    callback()
                end
                GuideMgr.CheckShow()
            end
        end
    end
    Network.Send_A("hero@getPlayerHeroInfoByType", {type = recruit_type}, Recv)  
end

function HeroCardMgr.GetHeroBattleCnt()
    local cnt = 0
    for _, v in pairs(HeroCardMgr.hero_recruit) do
        if v.armyId ~= 0 then
            cnt = cnt + 1
            HeroCardMgr.last_cnt = 0
        end
    end
    if cnt == 0 then
        cnt = HeroCardMgr.last_cnt or 0
    end
    return cnt
end

function HeroCardMgr.RecruitHero(champid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local idx = nil
            for k, hero_info in ipairs(HeroCardMgr.hero_unrecruit) do
                if champid == hero_info.champId then
                    idx = k
                    hero_info = nil
                    break
                end
            end
            table.remove(HeroCardMgr.hero_unrecruit, idx)
            HeroCardMgr.hero_recruit = {}
            if callback then
                callback()
            end
        end
    end
    Network.Send_A("hero@recruit", {champId = champid}, Recv)
end

--获取蔡文姬的UI的按钮
function HeroCardMgr.GetCWJFrameBtn()
    --
    HeroCardMgr.hero_card.box_card:LockScroll()
    --
    return HeroCardMgr.CWJBtn 
end
--获取关平的UI的按钮
function HeroCardMgr.GetGPFrameBtn()
    --
    HeroCardMgr.hero_card.box_card:LockScroll()
    --
    return HeroCardMgr.GPBtn 
end
--设置蔡文姬的UI的按钮
function HeroCardMgr.SetCWJFrameBtn(btn)
    HeroCardMgr.CWJBtn = btn
    GuideMgr.CheckShow()
end
--设置关平的UI的按钮
function HeroCardMgr.SetGPFrameBtn(btn)
    HeroCardMgr.GPBtn = btn
    GuideMgr.CheckShow()
end

function HeroCardMgr.GetFirstHeroBtn()
    --
    HeroCardMgr.hero_card.box_card:LockScroll()
    --
    return HeroCardMgr.herobtn 
end

function HeroCardMgr.SetFirstHeroBtn(btn)
    HeroCardMgr.herobtn = btn
end

function HeroCardMgr.GetFirstCSHeroBtn()
    --
    HeroCardMgr.hero_card.box_card:LockScroll()
    --
    return HeroCardMgr.specialherobtn 
end

function HeroCardMgr.SetFirstCSHeroBtn(btn)
    HeroCardMgr.specialherobtn = btn
end

function HeroCardMgr.SetBoxCurScroll(champId)
    if HeroCardMgr.hero_card then
        HeroCardMgr.hero_card:SetBoxCurScroll(champId)
    end
end