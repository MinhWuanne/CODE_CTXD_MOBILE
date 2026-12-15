local TrackerHelper = TrackerHelper or {}

function TrackerHelper._TransformInfo(event, args)
    local time          = os.date()
    local game_version  = ClientLocalData.ClientVersion()
    local wolf_version  = wolf.Utility:WolfVer()
    local channel_id    = SdkMgr.CallGetChannelId()
    local build_channel = ConstantConfig.buildChannel
    local phone_info    = SdkMgr.CallGetPhoneInfo()
    local user_id       = SdkMgr.uid or "null"
    local unique_Id     = "null"

    if PlayerData ~= nil then
        user_id         = PlayerData.userId   or "null"
        unique_Id       = PlayerData.uniqueId or "null" 
    end

    local info_msg = event.."#"..game_version.."#"..wolf_version.."#"..channel_id.."#"..build_channel.."#"..phone_info.."#"..user_id.."#"..unique_Id
    --
    if args ~= nil then
        if type(args) == "table" then
            for idx = 1, #args do 
                info_msg = info_msg .. "#" .. tostring(args[idx])
            end
        else
            info_msg = info_msg .. "#" .. tostring(args)
        end
    end
    --
    return info_msg
end

--事件名#版本号#引擎版本号#渠道号#产品线#(设备号#机型#网络环境,运营商)#玩家号(uid)#玩家号(playerid)
--AppLaunch#2016/1/15 19:00:43#0.0.8.0#1.0.0#111011#01#9876543（device_id）#小米5S#WIFI_电信/null(userid)
function TrackerHelper.SendTrackInfo(event, args)
    -- local msg_info = TrackerHelper._TransformInfo(event, args)

    -- if cc.PLATFORM_OS_WINDOWS == TargetPlatform then
    --     print("TrackerHelper.SendTrackInfo(" .. msg_info .. ")")
    -- else
    --     require "src.app.common.config.GameConfig"
    --     --
    --     local buffer = "log=" .. msg_info
    --     wolf.NetHttp:GetInstance():HttpPost(LoginFileServer.host .. "/root/remoteLog.action", buffer, string.len(buffer), nil, false)
    -- end
end

return TrackerHelper