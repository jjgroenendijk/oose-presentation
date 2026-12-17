---
marp: true
theme: default
paginate: true
lang: en
title: Reverse engineering a Windows .exe
description: Kennisdeling session for OOSE students. Take a Windows program apart, and make it run on macOS.
date: 2026-12-17
duration: 15 min
audience: OOSE students who study object-oriented programming, English as a second language
format: presentation with live demo
demo: demo/README.md
---

# Reverse engineering
## From a Windows .exe to a Mac program

<!--
Time: 0:00 to 0:30.
Say: Normally you write code and the compiler makes a program. Today we go the other way:
we start with a program, and we find the code.
-->

---

# Learning goals

After this session you can:

1. Explain what reverse engineering is, and when it is legal.
2. Explain why a Windows .exe does not run on a Mac.
3. Name the steps to reverse engineer a program, and a tool for each step.
4. Explain what is lost when code is compiled.

At the end there is a short quiz. Then we check these goals together.

<!--
Time: 0:30 to 1:00.
-->

---

# Words we use today

| Word | Meaning |
|------|---------|
| Binary | A compiled program: machine code, not text. |
| Executable | A binary you can start. On Windows: `.exe`. |
| Disassemble | Turn machine code into assembly, which humans can read (slowly). |
| Decompile | Turn machine code into code that looks like C. |
| Static analysis | Study the program without running it. |
| Dynamic analysis | Run the program and watch what it does. |

<!--
Time: 1:00 to 1:45.
-->

---

# What is reverse engineering?

Find out how something works, when you only have the finished product.

Why software engineers do it:

- Legacy software: the source code is lost, the company is gone.
- Interoperability: make your program work with another program.
- Security: find bugs, and understand malware.
- Debugging: find out what a library without source really does.

<!--
Time: 1:45 to 2:30.
Say: Today's story: an old Windows tool makes customer codes. The vendor is gone.
Our team moved to Macs. We need the tool on macOS.
-->

---

# Is it legal?

In the EU: yes, but only within limits.

- EU Directive 2009/24/EC, article 6. In Dutch law: Auteurswet, article 45m.
- You may decompile to make programs work together (interoperability), when:
  - you have a legal copy,
  - the information is not available in another way,
  - you only decompile the parts you need.
- You may not use it to copy and sell the program.
- A license agreement (EULA) can add rules. Read it.

Today we only use a program we wrote ourselves.

<!--
Time: 2:30 to 3:30.
Say: Our story is exactly the legal case: we need interoperability.
This is not legal advice. When in doubt, ask a lawyer.
-->

---

# Why does an .exe not run on a Mac?

Three walls:

| Wall | Windows | macOS |
|------|---------|-------|
| File format | PE (Portable Executable) | Mach-O |
| Operating system API | Win32: `kernel32.dll`, `user32.dll` | Darwin: `libSystem` |
| CPU | Often x86-64 (Intel, AMD) | ARM64 (Apple Silicon) |

Two ways over the walls:

- Translate: run the .exe as it is, with Wine (and Rosetta 2 for the CPU).
- Rebuild: find out what it does, write it again, compile it for the Mac.

<!--
Time: 3:30 to 5:00.
Say: Linux uses a third format: ELF. Each operating system expects its own format.
Wine is a translator: it pretends to be Windows. It does not emulate a full computer.
Rosetta 2 translates Intel instructions to ARM instructions.
-->

---

# The steps

1. Identify: what kind of file is it? `file`
2. Look for text: messages, names, URLs. `strings`
3. Check the imports: which system functions does it call? `objdump`, Ghidra
4. Decompile: read the logic as C-like code. Ghidra
5. Run and observe: try inputs, write down outputs. Wine
6. Rebuild: write new code, compile it, compare outputs. `clang`

Steps 1 to 4 are static analysis. Step 5 is dynamic analysis.

<!--
Time: 5:00 to 5:45.
Say: Ghidra is free and open source. The American NSA made it, and published it in 2019.
-->

---

# Demo

`legacy-encoder.exe`: a Windows tool without source code.

1. Try to run it on the Mac.
2. `file`, `strings`, imports.
3. Ghidra: find the secret logic.
4. Route A: run it with Wine.
5. Route B: rewrite it, compile it for the Mac.
6. Same input, same output.

<!--
Time: 5:45 to 10:45. Follow demo/README.md.
Large font. If the demo fails, play the backup video.
-->

---

# What did the compiler throw away?

| Before compiling | After compiling |
|------------------|-----------------|
| Function and variable names | `FUN_140001450`, `local_18` (when stripped) |
| Comments | Gone |
| Types | Guessed by the decompiler |
| `for` and `while` loops | Jumps: `goto` |
| `h * 33` | Maybe `(h << 5) + h`: the optimizer changed it |

Decompiled code is a good guess, not the original code.

<!--
Time: 10:45 to 11:45.
Say: This is why good names matter. Names are for humans. The CPU does not need them.
-->

---

# Where did my classes go?

The CPU knows nothing about classes. In compiled C++:

- An object is a block of memory with its fields.
- A method is a normal function. It gets the object as a hidden first argument: `this`.
- A virtual method uses a vtable: a table of function pointers.
  Each object points to the table of its class.

In Ghidra you recognise a class by these patterns, not by its name.

<!--
Time: 11:45 to 12:45.
Say: Polymorphism, which you learn in OOP, becomes "look up a function in a table,
then jump to it". That is all the CPU sees.
-->

---

# Good to know

- Only reverse engineer software you own, or have permission for.
- Use a virtual machine for programs you do not trust.
- Rebuild is more work than translate, but you get real source code you can maintain.
- Always prove the rebuild: same inputs, same outputs. Write tests.

<!--
Time: 12:45 to 13:15.
-->

---

# Quiz

1. Name the file format of a Windows program, and of a Mac program.
2. Name the three walls that stop an .exe on a Mac.
3. You run `strings` on a program. Is that static or dynamic analysis?
4. Name two things the compiler throws away.
5. In the EU, may you decompile a program to make your app work with it?

<!--
Time: 13:15 to 14:30. Hands up, or a Kahoot with the same questions.
Question 1 and 2 check goal 2. Question 3 checks goal 3. Question 4 checks goal 4.
Question 5 checks goal 1.
-->

---

# Answers

1. Windows: PE. Mac: Mach-O.
2. File format, operating system API, CPU.
3. Static. The program does not run.
4. Names, comments, types, loop structure.
5. Yes, for interoperability, within limits: legal copy, information not available
   elsewhere, only the needed parts.

<!--
Time: 14:30 to 15:00.
Ask: Did we reach the goals? Quick thumbs up or down.
-->

---

# Sources

- Microsoft. PE Format. https://learn.microsoft.com/en-us/windows/win32/debug/pe-format
- National Security Agency. Ghidra. https://github.com/NationalSecurityAgency/ghidra
- Eilam, E. (2005). Reversing: Secrets of Reverse Engineering. Wiley.
- Andriesse, D. (2018). Practical Binary Analysis. No Starch Press.
- Sikorski, M., and Honig, A. (2012). Practical Malware Analysis. No Starch Press.
- WineHQ. https://www.winehq.org
- Apple. About the Rosetta translation environment.
  https://developer.apple.com/documentation/apple-silicon/about-the-rosetta-translation-environment
- Directive 2009/24/EC, article 6. https://eur-lex.europa.eu/eli/dir/2009/24/oj
- Auteurswet, article 45m. https://wetten.overheid.nl/BWBR0001886

Questions?
