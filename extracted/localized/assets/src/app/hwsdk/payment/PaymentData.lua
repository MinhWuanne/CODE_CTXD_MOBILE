PaymentData = PaymentData or {}

PaymentData.localfile = "pay.txt"
PaymentData.cache = {}

local function _LoadCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PaymentData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            PaymentData.cache[key] = value
        end

        print("PaymentData-badorder")
        print(PaymentData.cache)

    end)

    if AppUser.GetLuaError() ~= nil then
        print("PaymentData: 出错 GetLuaError -- ClearCache")
        PaymentData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PaymentData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function PaymentData.Init()
    if _IsFirstInstall() == true then
        PaymentData.cache = {}
        PaymentData.SaveCache()
    else
        _LoadCache()
    end
end

function PaymentData.Free()
end

function PaymentData.Start()
end

function PaymentData.Over()
end

function PaymentData.ClearCache()
    PaymentData.cache = {}
    PaymentData.SaveCache()
end

function PaymentData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PaymentData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(PaymentData.cache) do
        file_info = file_info .. key .. " = "
        file_info = file_info .. "{\"" .. value[1] .."\",\""..value[2].."\"}" .. ",   \n"
    end
    file_info = file_info .. "} return cache"
    print(file_info)
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

function PaymentData.RecordOrder(orderId,recepit,transId)
    print("order:RecordOrder orderId:"..orderId.."  "..table.nums(PaymentData.cache))
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        if orderId ~= "" and orderId ~= nil then
            if PaymentData.cache[orderId] == nil then
                PaymentData.cache[orderId] = {recepit,os.time(),transId}
                PaymentData.SaveCache()
            end
            WLog("PayCache:",PaymentData.cache)
        end
    end
end

function PaymentData.RemoveOrder(orderId)
    print("order:RemoveOrder orderId:"..orderId.."  "..table.nums(PaymentData.cache))
    if cc.PLATFORM_OS_IPHONE == TargetPlatform or cc.PLATFORM_OS_IPAD == TargetPlatform then
        if orderId ~= "" and orderId ~= nil then
            PaymentData.cache[orderId] = nil
            PaymentData.SaveCache()
        end
        WLog("PayCache:",PaymentData.cache)
    end
end


function PaymentData.IsHaveBadOrder()
    return table.nums(PaymentData.cache) > 0
end


function PaymentData.GetBadOrder()
    return PaymentData.cache
end

