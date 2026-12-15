local appid  = "1106114049"
local appkey = "Pne1OwwQbMU5L4FC"
local VipGift = {}
local QQVipGift = {}
local url_front = "sojump.com/wjx/join/complete"

function VipGift.Start( )
    if ProductLine.efunXM then
        Utils.OpenUrl("https://www.facebook.com/1754667184842306",false)
    elseif ProductLine.UseMainland then
        QQVipGift.Start()
    end

end

function QQVipGift.Start( )
    local url = ""
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform  then
        print("IOS")
        local dsid = PlayerData.serverId
        local drid = PlayerData.uniqueId
        local uid = SdkMgr.gid
        local values = {["appid"] = appid,["dsid"] = dsid,["drid"] = drid, ["uid"] = uid}  
        local sign = QQVipGift.GetSignIos(values)
        --http://mq.vip.qq.com/m/game/comembed?appid=xx&dsid=xx&drid=xx&uid=xx&signature=xx
        url = "http://mq.vip.qq.com/m/game/comembed?"
        url = url.."appid="..appid.."&dsid="..dsid.."&drid="..drid.."&uid="..uid.."&signature="..sign
    else
        print("Andriod")
        local open_id = SdkMgr.gid
        local open_key = SdkMgr.token or "null"
        local role_id = PlayerData.uniqueId
        local partition = string.sub(PlayerData.uniqueId,0,2)
        local plaform = SdkMgr.logintype
        local values = {["appid"] = appid,["openid"] = open_id,["openkey"] = open_key, ["roleid"] = role_id, ["partition"] = partition, ["appkey"] = appkey}  
        local sign = QQVipGift.GetSignAndro(values)
        if plaform == "qq" then
            url = "https://mq.vip.qq.com/m/game/embed?"
        else
            url = "https://mq.vip.qq.com/m/game/embedwx?"
        end
        url = url.."appid="..appid.."&openid="..open_id.."&openkey="..open_key.."&roleid="..role_id.."&partition="..partition.."&signature="..sign
    end  
    Utils.OpenUrl(url,false,QQVipGift,QQVipGift.CheckUrl,QQVipGift.ReLoad,nil,QQVipGift.Over)
end

function QQVipGift.Over( )
    print("QQVipGift.Over")
    PageMgr.CloseView()
    MainUI.CloseMainWeb()
end

function QQVipGift.ReLoad( )
    QQVipGift.web:ReLoad()
end

function QQVipGift.CheckUrl( url )
    print("QQVipGift.CheckUrl:  " .. url)
    return true
end

--[[
    将请求地址除了_开头的参数(如_f 等)和signature 之外的参数按照字典顺序，依次拼接
参数名和值，最后加上appkey 进行md5 加密，参数可能会有调整，故每次收到请求必须
]]
function QQVipGift.GetSignIos( values )
    local keys = {"appid","dsid","drid", "uid"}
    local dic_sort = function ( t1,t2 )
        return t1 < t2
    end
    table.sort( keys,  dic_sort)

    local target = ""

    for i=1,#keys do
        local key = keys[i]
        local value = values[key]
        if i ~= #keys then
            target = target .. key .. "=" .. value .. "&"
        else
            target = target .. key .. "=" .. value 
        end
    end
    local md5 = wolf.Downloader:GetMd5OfString(target)
    return md5
end

function QQVipGift.GetSignAndro( values )
    local keys = {"appid","openid","openkey", "roleid","partition"}--"appkey"
    local dic_sort = function ( t1,t2 )
        return t1 < t2
    end
    table.sort( keys,  dic_sort)

    local target = ""
    for i=1,#keys do
        local key = keys[i]
        local value = values[key]
        target = target .. key .. "=" .. value .. "&"
    end

    target = target.."appkey".."="..values["appkey"]

    local md5 = wolf.Downloader:GetMd5OfString(target)
    return md5
end

return VipGift
