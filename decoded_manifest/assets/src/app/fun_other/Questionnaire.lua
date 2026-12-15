local Questionnaire = {}
local url_front = "complete"
--http://sojump.com/wjx/join/complete.aspx?q=11696385&JoinID=668341028&jidx=7&tv=4&s=&hjfb=1&sa=40&ge=2&edu=5
--https://sojump.com/wjx/join/completemobile2.aspx?activity=9778489
--https://sojump.com/wjx/join/completemobile2.aspx?activity=9778489&joinactivity=642589482&jidx=14&ea=15
--https://sojump.com/wjx/join/completemobile2.aspx?activity=9778489&joinactivity=642552063&jidx=13&sa=15&ea=25
function Questionnaire.Start( data )
    Questionnaire.data = data
    Questionnaire.count = 0
    Questionnaire.Enter()
end

function Questionnaire.Over( )
    print("Questionnaire.Over")
    Questionnaire.count = 0
    PageMgr.CloseView()
    MainUI.CloseMainWeb()
end

function Questionnaire.Enter( )
    Questionnaire.Jump()
end

function Questionnaire.Jump( )
    print(Questionnaire.data.questionUrl)
    Utils.OpenUrl(Questionnaire.data.questionUrl,false,Questionnaire,Questionnaire.CheckUrl,Questionnaire.ReLoad,nil,Questionnaire.Over)
end

function Questionnaire.ReLoad( )
    Questionnaire.web:ReLoad()
end
--09-23 19:14:50.076: D/cocos2d-x debug info(27907): 00:43 [lua] -- StartLoadinghttps://www.wjx.cn/m/16750135.aspx
--[[
09-23 19:16:30.936: D/cocos2d-x debug info(27907): 02:20 [lua] -- Questionnaire.CheckUrlhttps://www.wjx.cn/wjx/join/completemobile2.aspx?activity=16750135&joinactivity=101034150455&jidx=343&sa=15&ea=25&ge=2&jpm=5

]]
function Questionnaire.CheckUrl( url )
    print("Questionnaire.CheckUrl" .. url)
    local pos = string.find(url,url_front)
    print(pos)
    Questionnaire.count = Questionnaire.count + 1
    print(Questionnaire.count)
    if pos and Questionnaire.count > 1 then
        Questionnaire.RequsetReward()
        return false
    end
    return true
end

local function TimeOut(  )
    Questionnaire.RequsetReward()
end

function Questionnaire.RequsetReward( )
    --
    local recv = function ( evt_data )
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            MainUI.RemoveActivety(Questionnaire.data.id)
            Questionnaire.Over()
        else
            print(recv_data.data.msg)
        end
        SacrificeMgr.NetWorkDidOver()
    end

    local ret = Network.Send_A_2("question@receiveRewards",nil,recv,TimeOut)
    if ret == -1 then
        TimeOut()
    end
end

return Questionnaire
