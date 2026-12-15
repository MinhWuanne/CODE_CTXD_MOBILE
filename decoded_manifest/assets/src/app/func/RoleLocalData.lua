RoleLocalData = RoleLocalData or {}

function RoleLocalData.Init()
    --
    RoleLocalData.data_file = "role.txt"
    RoleLocalData.role_info = {}
    --
    RoleLocalData.LoadInfo()
end

function RoleLocalData.Free()
    --
    RoleLocalData.role_info = {}
end

function RoleLocalData.SetValueForKey(key, value)
    if key == nil or value == nil then
        print("RoleLocalData SetValueForKey(" .. tostring(key) .. "," .. tostring(value) .. ") was error!!!!!!!!!!!!!!!!!!!")
        return
    end 
    --
    local data = {
        var_key   = tostring(key),
        var_type  = type(value),
        var_value = tostring(value),
    }
    --
    local exist = false
    for k, v in pairs(RoleLocalData.role_info) do
        if v.var_key == data.var_key then
            RoleLocalData.role_info[k] = data
            exist = true
            break
        end
    end

    if not exist then
        table.insert(RoleLocalData.role_info, data)
    end
    RoleLocalData.SaveInfo()
end

function RoleLocalData.GetValueForKey(key, default_value)
    local data = nil
    for k, v in pairs(RoleLocalData.role_info) do
        if v.var_key == tostring(key) then
            data = v
            break
        end
    end
    --
    if data == nil then
        return default_value
    else
        local value = data.var_value
        if     data.var_type == "boolean" then
            if value == "true" then
                return true
            else
                return false
            end
        elseif data.var_type == "number" then
            return tonumber(value)
        else
            return value
        end
    end
end

-- 加载信息
function RoleLocalData.LoadInfo()
    local file_name = wolf.Utility:GetUserSaveDirectory() .. RoleLocalData.data_file

    if cc.FileUtils:getInstance():isFileExist(file_name) == true then
        local userInfo = cc.FileUtils:getInstance():getStringFromFile(file_name)
        AppUser.DoSafeFunc(function ( ... )
            local f_str = loadstring(userInfo)
            for key, value in pairs(f_str()) do
                table.insert(RoleLocalData.role_info, value)
            end
        end)
        if AppUser.GetLuaError() ~= nil then
            RoleLocalData.ClearUserInfo()
        end
    end
end

-- 保存信息
function RoleLocalData.SaveInfo()
    local file_info = "local role_info = {\n"

    for key, value in pairs(RoleLocalData.role_info) do
        file_info = file_info .. "{"
        for k, v in pairs(value) do
            file_info = file_info .. k .. " = \"" .. tostring(v) .. "\","
        end
        file_info = file_info .. "},\n"
    end
    file_info = file_info .. "} return role_info"

    local file_name = wolf.Utility:GetUserSaveDirectory() .. RoleLocalData.data_file
    cc.FileUtils:getInstance():writeStringToFile(file_info, file_name)
end

-- 清除用户信息
function RoleLocalData.ClearUserInfo()
    RoleLocalData.role_info = {}
    RoleLocalData.SaveInfo()
end
