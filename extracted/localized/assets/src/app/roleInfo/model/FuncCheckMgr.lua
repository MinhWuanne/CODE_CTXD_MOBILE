FuncCheckMgr = FuncCheckMgr or {}

FuncCheckMgr.TP = {}
FuncCheckMgr.TP.GAMESTORY = 1   --游戏开场剧情秀

FuncCheckMgr.RT = {}
FuncCheckMgr.RT.SUC       = "1" --成功
FuncCheckMgr.RT.FAL       = "0" --失败

function FuncCheckMgr.Init()

end

function FuncCheckMgr.Free()

end

function FuncCheckMgr.Start()

end

function FuncCheckMgr.Over()

end

--区分内外网
function FuncCheckMgr.SetUserId(userid)
	FuncCheckMgr.userid = userid
end

--获取此功能是否已经完成
--funcid:账号Id_类型Id
function FuncCheckMgr.GetFuncIsDone(funcid,cb)
	local key = FuncCheckMgr.userid.."_"..funcid
	Network.Send_A("remote@get",{key = key}, function ( eventData )
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
        	if cb then cb(recvData.data.value == FuncCheckMgr.RT.SUC) end
        else
            print("remote@get error: "..recvData.data.msg)
        end
    end)
end

--设置此功能已经完成
function FuncCheckMgr.SetFuncIsDone(funcid,cb)
	local key = FuncCheckMgr.userid.."_"..funcid
	Network.Send_A("remote@set",{key = key,value = FuncCheckMgr.RT.SUC}, function ( eventData )
        local recvData = Network.RecvEvt(eventData)
        if UserDefine.MsgRecvOK == recvData.state then
        	if cb then cb() end
        else
            print("remote@get error: "..recvData.data.msg)
        end
    end)
end