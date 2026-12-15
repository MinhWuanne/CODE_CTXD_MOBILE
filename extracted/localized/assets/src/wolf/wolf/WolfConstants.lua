require "src.wolf.wolf.wolf"

Evt = Evt or {}

local higher = HighWolfVer
if not HighWolfVer then
    higher = WolfVerHigh
end

local evt_count = -1
local function Evt_Count(ver)
    if ver then
        if higher(ver) then
            evt_count = evt_count+1
        else
            return -1
        end
    else
        evt_count = evt_count+1
    end
    return evt_count
end

Evt.Evt_NONE                                    = Evt_Count()
Evt.Evt_Event                                   = Evt_Count()
Evt.Evt_Core_Event                              = Evt_Count()
Evt.Evt_Core_Reset_Touchs                       = Evt_Count()
Evt.Evt_Core_Process_Chlid_Event                = Evt_Count()
Evt.Evt_Core_Loading_Enter                      = Evt_Count()
Evt.Evt_Core_Loading_Exit                       = Evt_Count()
Evt.Evt_Core_Loading_Finish                     = Evt_Count()
Evt.Evt_Core_Condition_Success                  = Evt_Count()
Evt.Evt_Core_Condition_Failed                   = Evt_Count()
Evt.Evt_Core_Timer_Trigger                      = Evt_Count()
Evt.Evt_Core_Thread_Run                         = Evt_Count()
Evt.Evt_Core_Thread_Over                        = Evt_Count()
Evt.Evt_Core_Value_Modify                       = Evt_Count()
Evt.Evt_Core_Net_Server                         = Evt_Count()
Evt.Evt_Core_Net_Recv                           = Evt_Count()
Evt.Evt_Core_Net_Timeout                        = Evt_Count()
Evt.Evt_Core_NetLua_Connect_Wait                = Evt_Count()
Evt.Evt_Core_NetLua_Connect_Result              = Evt_Count()
Evt.Evt_Core_NetLua_Connect                     = Evt_Count()
Evt.Evt_Core_NetLua_DisConnect                  = Evt_Count()
Evt.Evt_Core_NetLua_Error                       = Evt_Count()
Evt.Evt_Core_NetLua_Send                        = Evt_Count()
Evt.Evt_Core_NetLua_Recv                        = Evt_Count()
Evt.Evt_Core_Entity_Delete                      = Evt_Count()
Evt.Evt_Core_Entity_Visible_Changed             = Evt_Count()
Evt.Evt_Core_Entity_Transform_Changed           = Evt_Count()
Evt.Evt_Core_Entity_Color_Changed               = Evt_Count()
Evt.Evt_Core_DoAction_Over                      = Evt_Count()
Evt.Evt_Core_DoCallFunc_Call                    = Evt_Count("1.0.18")
Evt.Evt_Core_Typer_Finish                       = Evt_Count()
Evt.Evt_Core_Data_Frame_Image_Wait              = Evt_Count("1.0.12")
Evt.Evt_Core_Data_Frame_Image_Finish            = Evt_Count()
Evt.Evt_Core_Data_Frame_Finish                  = Evt_Count()
Evt.Evt_Core_Data_DragonBones_Finish            = Evt_Count()
Evt.Evt_Core_Data_Creature_Finish               = Evt_Count()
Evt.Evt_Core_Data_Frame_Download                = Evt_Count("1.0.12")
Evt.Evt_Core_Data_DragonBones_Download          = Evt_Count("1.0.12")
Evt.Evt_Core_Data_Creature_Download             = Evt_Count("1.0.12")
Evt.Evt_Core_Effect_LightningBolt_Over          = Evt_Count()
Evt.Evt_Core_Effect_Shatter_Over                = Evt_Count()
Evt.Evt_Core_Action_Play                        = Evt_Count()
Evt.Evt_Core_Action_Pause                       = Evt_Count()
Evt.Evt_Core_Action_Resume                      = Evt_Count()
Evt.Evt_Core_Action_Stop                        = Evt_Count()
Evt.Evt_Core_Action_Over                        = Evt_Count()
Evt.Evt_Core_Action_Loop                        = Evt_Count()
Evt.Evt_Core_Action_Key_Event                   = Evt_Count()
Evt.Evt_Core_UI_Action_Start                    = Evt_Count()
Evt.Evt_Core_UI_Action_Over                     = Evt_Count()
Evt.Evt_Core_UI_Action_Break                    = Evt_Count()
Evt.Evt_Core_UI_Show_Start                      = Evt_Count()
Evt.Evt_Core_UI_Show_Over                       = Evt_Count()
Evt.Evt_Core_UI_Show_Break                      = Evt_Count()
Evt.Evt_Core_UI_Hide_Start                      = Evt_Count()
Evt.Evt_Core_UI_Hide_Over                       = Evt_Count()
Evt.Evt_Core_UI_Hide_Break                      = Evt_Count()
Evt.Evt_Core_UI_Window_Click                    = Evt_Count()
Evt.Evt_Core_UI_PushButton_Press                = Evt_Count()
Evt.Evt_Core_UI_PushButton_Release              = Evt_Count()
Evt.Evt_Core_UI_PushButton_In                   = Evt_Count()
Evt.Evt_Core_UI_PushButton_Out                  = Evt_Count()
Evt.Evt_Core_UI_PushButton_Click                = Evt_Count()
Evt.Evt_Core_UI_PushButton_Hold                 = Evt_Count()
Evt.Evt_Core_UI_ToggleButton_0                  = Evt_Count()
Evt.Evt_Core_UI_ToggleButton_1                  = Evt_Count()
Evt.Evt_Core_UI_SwitchButton_0                  = Evt_Count()
Evt.Evt_Core_UI_SwitchButton_1                  = Evt_Count()
Evt.Evt_Core_UI_Controller_Stop                 = Evt_Count()
Evt.Evt_Core_UI_Controller_Move                 = Evt_Count()
Evt.Evt_Core_UI_Controller_Up                   = Evt_Count()
Evt.Evt_Core_UI_Controller_Down                 = Evt_Count()
Evt.Evt_Core_UI_Controller_Left                 = Evt_Count()
Evt.Evt_Core_UI_Controller_Right                = Evt_Count()
Evt.Evt_Core_UI_Controller_Left_Up              = Evt_Count()
Evt.Evt_Core_UI_Controller_Right_Up             = Evt_Count()
Evt.Evt_Core_UI_Controller_Left_Down            = Evt_Count()
Evt.Evt_Core_UI_Controller_Right_Down           = Evt_Count()
Evt.Evt_Core_UI_Scroll_Change                   = Evt_Count()
Evt.Evt_Core_UI_Scroll_Change_Timer             = Evt_Count()
Evt.Evt_Core_UI_Scroll_Num_Change               = Evt_Count()
Evt.Evt_Core_UI_Scroll_Num_Change_Timer         = Evt_Count()
Evt.Evt_Core_UI_ProgressBar_Change_Start        = Evt_Count()
Evt.Evt_Core_UI_ProgressBar_Change_End          = Evt_Count()
Evt.Evt_Core_UI_Box_Head                        = Evt_Count()
Evt.Evt_Core_UI_Box_Tail                        = Evt_Count()
Evt.Evt_Core_UI_Box_Item_Show                   = Evt_Count()
Evt.Evt_Core_UI_Box_Item_Hide                   = Evt_Count()
Evt.Evt_Core_UI_Box_Page_Active                 = Evt_Count()
Evt.Evt_Core_UI_Box_Page_UnActive               = Evt_Count()
Evt.Evt_Core_UI_Box_Page_Show                   = Evt_Count()
Evt.Evt_Core_UI_Box_Page_Hide                   = Evt_Count()
Evt.Evt_Core_UI_Tab_Change                      = Evt_Count()
Evt.Evt_Core_UI_Tab_On                          = Evt_Count()
Evt.Evt_Core_UI_Tab_Off                         = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_Active          = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_UnActive        = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_Show_C          = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_Show_NC         = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_Hide_C          = Evt_Count()
Evt.Evt_Core_UI_RotaryCard_Item_Hide_NC         = Evt_Count()
Evt.Evt_Core_UI_Move_Press                      = Evt_Count()
Evt.Evt_Core_UI_Move_Release                    = Evt_Count()
Evt.Evt_Core_UI_Move_Move                       = Evt_Count()
Evt.Evt_Core_UI_TouchArea_Pos                   = Evt_Count()
Evt.Evt_Core_UI_TouchArea_Rect                  = Evt_Count()
Evt.Evt_Core_UI_EditBox_Edit_Start              = Evt_Count()
Evt.Evt_Core_UI_EditBox_Edit_End                = Evt_Count()
Evt.Evt_Core_UI_EditBox_Text_Changed            = Evt_Count()
Evt.Evt_Core_DB_Z_ORDER_UPDATED                 = Evt_Count()
Evt.Evt_Core_DB_ANIMATION_FRAME_EVENT           = Evt_Count()
Evt.Evt_Core_DB_BONE_FRAME_EVENT                = Evt_Count()
Evt.Evt_Core_DB_SOUND                           = Evt_Count()
Evt.Evt_Core_DB_FADE_IN                         = Evt_Count()
Evt.Evt_Core_DB_FADE_OUT                        = Evt_Count()
Evt.Evt_Core_DB_START                           = Evt_Count()
Evt.Evt_Core_DB_COMPLETE                        = Evt_Count()
Evt.Evt_Core_DB_LOOP_COMPLETE                   = Evt_Count()
Evt.Evt_Core_DB_FADE_IN_COMPLETE                = Evt_Count()
Evt.Evt_Core_DB_FADE_OUT_COMPLETE               = Evt_Count()
Evt.Evt_Core_DB_ERRORE                          = Evt_Count()
Evt.Evt_Event_Core                              = Evt_Count()

Evt.Evt_Snow_Event                              = 5000
Evt.Evt_Snow_Voice_Init_Success                 = 5001
Evt.Evt_Snow_Voice_Init_Error                   = 5002
Evt.Evt_Snow_Voice_Record_End                   = 5003
Evt.Evt_Snow_Voice_Record_Error                 = 5004
Evt.Evt_Snow_Voice_Recognize_Results            = 5005
Evt.Evt_Snow_Voice_Not_Recognized               = 5006
Evt.Evt_Snow_Voice_Network_Error                = 5007
Evt.Evt_Snow_Voice_Play_End                     = 5008
Evt.Evt_Snow_Voice_Upload_Progress              = 5009
Evt.Evt_Snow_Voice_Upload_Success               = 5010
Evt.Evt_Snow_Voice_Upload_Error                 = 5011
Evt.Evt_Snow_Voice_Download_Progress            = 5012
Evt.Evt_Snow_Voice_Download_Success             = 5013
Evt.Evt_Snow_Voice_Download_Error               = 5014
Evt.Evt_Snow_Voice_Record_Volume                = 5015

Evt.Evt_Snow_Update_Start						= 5016
Evt.Evt_Snow_Update_Noneed						= 5017 -- 不需要更新
Evt.Evt_Snow_Update_Finish						= 5018 -- 不需要更新
Evt.Evt_Snow_Update_Total_Size		        	= 5019 -- 下载文件的总大小, 用于询问和显示
Evt.Evt_Snow_Update_Down_Precent		   		= 5020 -- 下载文件的进度百分比
Evt.Evt_Snow_Update_Down_Finish			    	= 5021 -- 下载完成,提示开始校验
Evt.Evt_Snow_Update_Error_Net		        	= 5022 -- 网络错误,请检查网络
Evt.Evt_Snow_Update_Error_File		        	= 5023 -- 文件写入错误,检查存储

Evt.Evt_Event_Snow                              = 5025

--

FileType = FileType or {}

FileType.user           = -2
FileType.null           = -1
FileType.frame          = 0
FileType.image          = 1
FileType.module         = 2
FileType.action         = 3
FileType.particle       = 4
FileType.layout         = 5
FileType.num            = 6

--

UIAct = UIAct or {}

UIAct.show              = 0
UIAct.hide              = 1
UIAct.error             = 2
UIAct.user_0            = 3
UIAct.user_1            = 4
UIAct.user_2            = 5

--

HorAligment = HorAligment or {}

HorAligment.left        = 0
HorAligment.center      = 1
HorAligment.right       = 2

--

VerAligment = VerAligment or {}

VerAligment.top         = 0
VerAligment.center      = 1
VerAligment.bottom      = 2

--

-- cc.blendFunc
BlendFuncType = BlendFuncType or {}

BlendFuncType.ZERO                = 0
BlendFuncType.ONE                 = 1
BlendFuncType.SRC_COLOR           = 2
BlendFuncType.ONE_MINUS_SRC_COLOR = 3
BlendFuncType.SRC_ALPHA           = 4
BlendFuncType.ONE_MINUS_SRC_ALPHA = 5
BlendFuncType.DST_ALPHA           = 6
BlendFuncType.ONE_MINUS_DST_ALPHA = 7

BlendFunc = BlendFunc or {}

BlendFunc.DISABLE                   = {src=BlendFuncType.ONE, dst=BlendFuncType.ZERO}
BlendFunc.ALPHA_PREMULTIPLIED       = {src=BlendFuncType.ONE, dst=BlendFuncType.GL_ONE_MINUS_SRC_ALPHA}
BlendFunc.ALPHA_NON_PREMULTIPLIED   = {src=BlendFuncType.GL_SRC_ALPHA, dst=BlendFuncType.GL_ONE_MINUS_SRC_ALPHA}
BlendFunc.ADDITIVE                  = {src=BlendFuncType.GL_SRC_ALPHA, dst=BlendFuncType.GL_ONE}

--

ShaderType = ShaderType or {}

ShaderType.null         = 0
ShaderType.blur         = 1
ShaderType.glow         = 2
ShaderType.grey         = 3
ShaderType.outline      = 4
ShaderType.to_color     = 5

--

EffectType = EffectType or {}

EffectType.none         = 0
EffectType.lightning_bolt = 1
EffectType.laser        = 2
EffectType.shatter      = 3
EffectType.break_img    = 4
EffectType.ripple_img   = 5
