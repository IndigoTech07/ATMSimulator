# ATM Machine Simulator

A simulated ATM banking system with a C# (Windows Forms) frontend and an x86 assembly (MASM) backend, connected via a Windows DLL.

## Project structure

- `mainproject/` — C# frontend (Windows Forms), built in Visual Studio
- `codeforcoal/` — x86 assembly backend (MASM), built as a Visual Studio assembly project

## Test credentials

| User    | ID   | PIN  | Starting balance |
|---------|------|------|-------------------|
| User 1  | 1001 | 1234 | 5000 |
| User 2  | 1002 | 5678 | 3000 |
| User 3  | 1003 | 9012 | 7500 |
| Admin   | 9999 | 0000 | - |

## Building from source

Frontend (C#):*
Open `mainproject.sln` in Visual Studio, set configuration to Release x86, and build.

Backend (assembly):
Open `codeforcoal.sln` in Visual Studio and build in Release mode, or compile manually:
```
ml /c /coff ATMBackend.asm
link /DLL /SUBSYSTEM:WINDOWS /DEF:ATMBackend.def ATMBackend.obj
```

## Tech stack

- Frontend: C#, Windows Forms
- Backend: x86 Assembly (MASM), compiled as a DLL
- Connected via P/Invoke (DllImport)
