/* ==========================================================
   $File: win32_handmade.cpp $
   $Date: 2026-11-30 $
   $Revision: $
   $Creator: mango $
   $Notice: (C) Copyright (c) 2026 by Mango Software, Inc. All Rights Reserved.
   ========================================================== */

#include <windows.h>

int CALLBACK
WinMain(HINSTANCE hInstance,
        HINSTANCE hPrevInstance,
        LPSTR lpCmdLine,
        int nShowCmd)
{
    MessageBoxA(0,
                "This is Handmade Hero",
                "Handmade Hero",
                MB_OK | MB_ICONINFORMATION);

    return 0;
}
