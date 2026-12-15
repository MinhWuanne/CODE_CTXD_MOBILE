cc.FileUtils:getInstance():setPopupNotify(false)
--cc.FileUtils:getInstance():addSearchPath("src/")
--cc.FileUtils:getInstance():addSearchPath("res/")

-- 1:正常版本
-- 2:特殊代码在InitScene中
-- 3:特殊代码在LoginScene中
DEBUG_MODE_CC = 1

require "src.config"
require "src.constant_config"
require "src.cocos.init"
require "src.wolf.init"
require "src.san_slgConstants"
require "src.app.func.FuncMgr"
require "src.san_slgGlobal"
require "src.san_slgLocal"
require "src.app.common.config.ProductLine"
require "src.app.common.utility.Utils"

local function main()
    math.newrandomseed()
    --
    if ClientLocalData.Init() == true then
        AppSystem.AppInit()
        Network.RegistNet()
        AppSystem.App = require("src.app.MyApp"):create()
        AppSystem.App:run("InitScene")
    end
end

local status, msg = xpcall(main, __G__TRACKBACK__)
if not status then
    print(msg)
end
