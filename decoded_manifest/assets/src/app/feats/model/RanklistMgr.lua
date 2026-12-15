--require "src.app.chapter.data.ChapterConstants"
require "src.app.feats.view.RanklistView"

RanklistMgr = {}
    
-- state
RanklistMgr.State_UI_None   = 0
RanklistMgr.State_UI_FeatRank   = 1
RanklistMgr.State_UI_OtherRank    = 2

function RanklistMgr.Init()
    RanklistMgr.mFeatRankData = nil
end

function RanklistMgr.Free()
    RanklistMgr.mFeatRankData = nil
end

function RanklistMgr.Start()
    print("RanklistMgr.Start -- ")
    -- RanklistMgr.view = require "src.app.feats.view.RanklistView".new()
    PageMgr.OpenView("src.app.feats.view.RanklistView")
    -- RanklistMgr._InitBackBtn()
    RanklistMgr.view = PageMgr.GetCurPage()
    
    RanklistMgr.GetFeatRankInfo(function ( data )
        RanklistMgr._SetFeatData( data.rankList )
        RanklistMgr.view:Show(data)
    end)
end

function RanklistMgr.Over()
    PageMgr.CloseView()
end

-------------------------------        业务部分        -------------------------------

function RanklistMgr.TransformRankData( data ,is_self )
    local info_rank = UIRank.CreateRankData()
    if nil ~= data then
        info_rank.myself         = is_self
        info_rank.rank           = data.rank
        info_rank.icon_data      = UIicon.FeatRankHeroDatas(data)
        info_rank.name           = data.playerName
        info_rank.level          = data.playerLv
        info_rank.number         = data.honor
        info_rank.reward_data_1  = data.rewardList[1] ~= nil and UIicon.BoxRwd2ItemData(data.rewardList[1]) or nil
        info_rank.reward_data_2  = data.rewardList[2] ~= nil and UIicon.BoxRwd2ItemData(data.rewardList[2]) or nil
    end
    return info_rank
end

function RanklistMgr.GetDatasByIdx( idx )
    local data = nil
    print("GetDatasByIdx")
    if RanklistMgr.mFeatRankData then
        data = RanklistMgr.mFeatRankData[idx + 1]
    end

    data = RanklistMgr.TransformRankData( data )

    return data
end

function RanklistMgr._InitBackBtn()

    -- local function OnBtnBack()
    --     if RanklistMgr.mState == RanklistMgr.State_UI_FeatRank then
    --         PageMgr.OpenMgr(FeatMgr)
    --     end
    -- end
    UITitle.SetTitle("RanklistMgr","ranklist.layout",0,"title_paihangbang")
end

function RanklistMgr.GotoFeatRank()
    -- local function OnGetRankList(data)
    --     RanklistMgr.mFeatRankData = data
    --     UIViewMgr.Start(RanklistMgr)
    -- end
    RanklistMgr.Start()
end

-------------------------------        网络部分        -------------------------------

function RanklistMgr.GetFeatRankInfo(callBack)
    print("RanklistMgr.GetFeatRankInfo --  ")
    local function OnRecvGetFeatRankInfo(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            print("OnRecvGetFeatRankInfo -- ")
            print(recv_data.data)
            if callBack ~= nil then
                callBack(recv_data.data)    
            end
        else
            MessageBox.ShowMsg(recv_data.data.msg)
        end
    end
    local net_msg = {}
    local seq = Network.Send_B("getHonorRankInfo", net_msg, OnRecvGetFeatRankInfo)
    if Network.NET_SEQ_NULL == seq then
        MessageBox.ShowMsg("服务器异常", "")
    end
end

function RanklistMgr._SetFeatData( data )
    RanklistMgr.mFeatRankData = data
end









