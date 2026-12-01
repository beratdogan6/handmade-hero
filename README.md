<div align="center">

# 🎮 Handmade

**A game engine from scratch, with no libraries.**
Following Casey Muratori's [Handmade Hero](https://handmadehero.org) series, line by line.

![C++](https://img.shields.io/badge/C++-00599C?style=flat-square&logo=cplusplus&logoColor=white)
![Windows](https://img.shields.io/badge/Win32-0078D6?style=flat-square&logo=windows&logoColor=white)
![MSVC](https://img.shields.io/badge/MSVC-5C2D91?style=flat-square&logo=visualstudio&logoColor=white)
![Day](https://img.shields.io/badge/day-001-orange?style=flat-square)

</div>

---

## 📖 About

A personal study repository for learning how a game is built without an off-the-shelf engine or library. Everything, from opening a window to playing sound, reading input and rendering, is written by hand directly on top of the Win32 API.

> 💡 The videos date back to 2014; this repository follows the series with modern tools (current MSVC, clangd, Neovim).

## 📂 Project Structure

```
handmade/
├── code/
│   ├── build.bat            # build script
│   └── win32_handmade.cpp   # Win32 platform layer
├── misc/                    # editor and helper settings
├── build/                   # build output (not in git)
└── .clang-format            # code style
```

## 🔨 Building

**Requirements:** Windows, x64 MSVC (`cl`) and the Windows SDK. The `cl`, `INCLUDE` and `LIB` environment variables must be set (run `vcvarsall.bat x64` first if needed).

```bat
cd code
build
```

Output goes to the `build/` folder:

```bat
..\build\win32_handmade.exe
```

## 📅 Progress

| Day | Title | Status |
|:---:|-------|:------:|
| 001 | Setting Up the Windows Build | ✅ |
| 002 | Opening a Win32 Window | ⏳ |

## 🎨 Code Style

Close to Casey's style, enforced automatically by `.clang-format`:

```cpp
int CALLBACK
WinMain(HINSTANCE hInstance,
        HINSTANCE hPrevInstance,
        LPSTR lpCmdLine,
        int nShowCmd)
{
    return 0;
}
```

- 4-space indentation
- Braces on their own line (Allman)
- Return type on its own line in function definitions

---

<div align="center">
<sub>Handmade Hero is a series by Molly Rocket. This repository is for learning purposes only.</sub>
</div>
