; Copyright 2026 Paclora Corporation. Licensed under the Apache License, Version 2.0.

; 主题样式。
; 包含修改应用样式的功能。


; ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----


#Requires AutoHotkey v2 ; 最低限制。


; ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----


; themes.ahk\Themes
thm := Themes


; ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----   ---- ---- ---- ----


; 用作模块或命名空间：thm。
class Themes {
	; 设置菜单主题，包括弹出式菜单与托盘菜单。此函数设置程序的所有后续菜单。
	; - `mode`：预期主题模式，接受`"Default"`（同`0`，意为默认）、`"AllowDark"`（同`1`，意为跟随系统设置）、`"ForceDark"`（同`2`，意为强制深色模式）、`"ForceLight"`（同`3`，意为强制浅色模式）；
	; - 返回值：设置成功时返回`true`，失败时返回`false`。
	; 实现参考：https://www.autohotkey.com/boards/viewtopic.php?t=133886#p588184 。
	; 有关具体接口，详见：https://learn.microsoft.com/zh-cn/windows/win32/api/libloaderapi/nf-libloaderapi-getmodulehandlew 、https://learn.microsoft.com/zh-cn/windows/win32/api/libloaderapi/nf-libloaderapi-getprocaddress ；
	; 有关平台调用，详见：https://wyagd001.github.io/v2/docs/lib/DllCall.htm ，另见：https://learn.microsoft.com/en-us/windows/win32/winprog/windows-data-types 。
	static set_menu_theme_global(mode := 0) {
		finres := false

		; 若系统版本低于支持范围则提前返回。
		if (VerCompare(A_OSVersion, "10.0.18362") < 0) {
			goto FINRES
		}

		; 声明枚举，若 mode 对应属性名则转换为具体值，否则检查类型及范围，若不在枚举值范围内则提前返回。
		static optional_mode := { Default: 0, AllowDark: 1, ForceDark: 2, ForceLight: 3, Max: 4 }
		if optional_mode.hasProp(mode) == true {
			mode := optional_mode.%mode%
		} else if IsInteger(mode) == false or mode < 0 or mode > 4 {
			goto FINRES
		}

		; 获取指定模块的勾柄，失败时返回 NULL（0）。
		static uxtheme                :=                 dllCall("Kernel32.dll\GetModuleHandle",
			"Str", "uxtheme", ; [in, optional] LPCWSTR lpModuleName
			"Ptr"             ;                HMODULE
		)

		; 获取指定函数地址，失败时返回 NULL（0）。
		static set_preferred_app_mode := (uxtheme != 0 ? dllCall("Kernel32.dll\GetProcAddress",
			"Ptr", uxtheme, ; [in] HMODULE hModule
			"Ptr", 135,     ; [in] LPCSTR  lpProcName
			"Ptr"           ;      FARPROC
		) : 0)
		static flush_menu_themes      := (uxtheme != 0 ? dllCall("Kernel32.dll\GetProcAddress",
			"Ptr", uxtheme, ; [in] HMODULE hModule
			"Ptr", 136,     ; [in] LPCSTR  lpProcName
			"Ptr"           ;      FARPROC
		) : 0)

		; 若两函数均有地址则分别调用，其中 set_preferred_app_mode 调用成功时返回 0，失败时通常返回 -1。
		if set_preferred_app_mode != 0 and flush_menu_themes != 0 {
			finres := dllCall(set_preferred_app_mode, "Int", mode) >= 0 ? true : false
			dllCall(flush_menu_themes)
		}

		FINRES:
		return finres
	} ; func set_menu_theme_global
} ; class Themes

