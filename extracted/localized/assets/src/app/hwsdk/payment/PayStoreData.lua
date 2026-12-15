PayStoreData = PayStoreData or {}

PayStoreData.localfile = "store.txt"
PayStoreData.cache = {}

local function _LoadCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PayStoreData.localfile
    local file_info = cc.FileUtils:getInstance():getStringFromFile(file_name)
    
    AppUser.DoSafeFunc(function()
        local f = loadstring(file_info)
        for key, value in pairs(f()) do
            PayStoreData.cache[key] = value
        end

        print("StoreCahce-pricelist")
        print(PayStoreData.cache)

    end)

    if AppUser.GetLuaError() ~= nil then
        print("StoreCahce: 出错 GetLuaError -- ClearCache")
        PayStoreData.ClearCache()
    end
end

local function _IsFirstInstall()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PayStoreData.localfile
    return not cc.FileUtils:getInstance():isFileExist(file_name)
end

function PayStoreData.Init()
    if _IsFirstInstall() == true then
        PayStoreData.cache = {}
        PayStoreData.SaveCache()
    else
        _LoadCache()
    end
    print("PayStoreData.Init")
end

function PayStoreData.Free()
    print("PayStoreData.Free")
end

function PayStoreData.Start()
end

function PayStoreData.Over()
end

function PayStoreData.ClearCache()
    PayStoreData.cache = {}
    PayStoreData.SaveCache()
end

function PayStoreData.SaveCache()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. PayStoreData.localfile
    local file_info = "local cache = {\n"

    for key, value in pairs(PayStoreData.cache) do
        file_info = file_info .."["..key.."] = "
        file_info = file_info .. "\"" .. value .. "\"" .. ",   \n"
    end
    file_info = file_info .. "} return cache"
    print(file_info)
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end


function PayStoreData.IsStorePricelistNull()
    return table.nums(PayStoreData.cache) > 0
end


function PayStoreData.GetStorePricelist()
    return PayStoreData.cache
end


function PayStoreData.SetStorePricelist(pricelist)
    PayStoreData.cache = pricelist
    PayStoreData.SaveCache()
end
