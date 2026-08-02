# Getting Started with Awesome AI Workflows - Complete Beginner's Guide

Welcome! This guide assumes you have **never used Python, Git, VS Code, a terminal, or an API before**. Follow every step in order and you'll be up and running.

> **Important - what this project actually is:** `awesome-ai-workflows` is a **documentation and reference library**, not a single app with a login screen or a button you click. It contains:
> - 📄 Markdown "blueprint" documents describing how to build AI features (chatbots, RAG, agents, etc.)
> - 🐍 Three small Python **example scripts** in `examples/` that show working code for a few of those blueprints
>
> There is no server to start and no website to open. What you *can* do is run the three example scripts to see working AI code in action. This guide walks you through that.

---

## Table of Contents
1. [Installing Python](#1-installing-python)
2. [Installing Git](#2-installing-git)
3. [Installing Visual Studio Code](#3-installing-visual-studio-code)
4. [Recommended VS Code Extensions](#4-recommended-vs-code-extensions)
5. [Opening the Project in VS Code](#5-opening-the-project-in-vs-code)
6. [Creating a Virtual Environment](#6-creating-a-virtual-environment)
7. [Activating the Virtual Environment](#7-activating-the-virtual-environment)
8. [Installing Dependencies](#8-installing-dependencies)
9. [Creating Your .env File](#9-creating-your-env-file)
10. [Getting an Anthropic API Key](#10-getting-an-anthropic-api-key)
11. [Running the Example Scripts](#11-running-the-example-scripts)
12. [Using the Startup Scripts (Easiest Option)](#12-using-the-startup-scripts-easiest-option)
13. [Exploring the Workflow Documentation](#13-exploring-the-workflow-documentation)
14. [Troubleshooting](#14-troubleshooting)
15. [FAQ](#15-faq)
16. [Common Mistakes](#16-common-mistakes)
17. [Security Recommendations](#17-security-recommendations)
18. [Next Learning Steps](#18-next-learning-steps)

---

## 1. Installing Python

Python is the programming language the example scripts are written in.

1. Go to **https://www.python.org/downloads/**
2. Click the yellow **"Download Python 3.x.x"** button (any 3.10 or newer version works).
3. Run the installer.
   - **Windows:** On the very first screen, **check the box that says "Add python.exe to PATH"** before clicking Install. This step is the #1 thing beginners forget.
   - **macOS:** Run the downloaded `.pkg` file and click through the installer (defaults are fine).
4. Verify it worked:
   - **Windows:** Open the **Start Menu**, type `cmd`, press Enter to open Command Prompt, then type:
     ```
     python --version
     ```
   - **macOS:** Open **Terminal** (press `Cmd + Space`, type "Terminal", press Enter), then type:
     ```
     python3 --version
     ```
   You should see something like `Python 3.12.4`. If you see an error instead, see [Troubleshooting](#14-troubleshooting).

---

## 2. Installing Git

Git isn't required to run the scripts, but it's the standard tool for downloading and managing code projects like this one.

1. Go to **https://git-scm.com/downloads**
2. Download the installer for your operating system.
3. Run it and click "Next" through the default options (the defaults are fine for beginners).
4. Verify it worked by opening your terminal (Command Prompt on Windows, Terminal on macOS) and typing:
   ```
   git --version
   ```

---

## 3. Installing Visual Studio Code

VS Code is a free code editor that makes it much easier to view and edit the project files.

1. Go to **https://code.visualstudio.com/**
2. Click **Download** for your operating system.
3. Run the installer, keeping the default options.
4. Open VS Code once to confirm it launches.

---

## 4. Recommended VS Code Extensions

Once VS Code is open:

1. Click the **Extensions** icon in the left sidebar (it looks like four squares).
2. Search for and click **Install** on each of these:
   - **Python** (by Microsoft) - enables running/debugging Python files and syntax highlighting.
   - **Pylance** (by Microsoft) - usually installs automatically with the Python extension; gives smarter code hints.
   - **Markdown All in One** - makes the `.md` documentation files easier to read and navigate, with a table of contents and preview.

---

## 5. Opening the Project in VS Code

1. Unzip/extract the `awesome-ai-workflows` folder somewhere easy to find, like your Desktop.
2. Open VS Code.
3. Go to **File -> Open Folder...**
4. Select the `awesome-ai-workflows` folder and click **Select Folder** (or **Open**).
5. You should now see the folder structure (`agents/`, `automation/`, `examples/`, etc.) in the left sidebar.

---

## 6. Creating a Virtual Environment

A **virtual environment** is an isolated space for this project's Python packages, so they don't interfere with anything else on your computer. Think of it as a clean, dedicated toolbox just for this project.

1. In VS Code, open a terminal: **Terminal -> New Terminal** (top menu bar).
2. Make sure the terminal is pointed at the project folder (it should say `awesome-ai-workflows` in the path).
3. Run:
   - **Windows:**
     ```
     python -m venv .venv
     ```
   - **macOS:**
     ```
     python3 -m venv .venv
     ```
4. This creates a new hidden folder called `.venv` inside the project. That's your isolated Python toolbox.

---

## 7. Activating the Virtual Environment

Activating "switches on" the virtual environment so your terminal uses its isolated Python instead of your system-wide one.

- **Windows (Command Prompt):**
  ```
  .venv\Scripts\activate
  ```
- **Windows (PowerShell):**
  ```
  .venv\Scripts\Activate.ps1
  ```
  If PowerShell blocks this with a "running scripts is disabled" error, see [Troubleshooting](#14-troubleshooting).
- **macOS (Terminal):**
  ```
  source .venv/bin/activate
  ```

You'll know it worked because your terminal prompt will now start with `(.venv)`.

> You need to do this **every time** you open a new terminal to work on this project.

---

## 8. Installing Dependencies

The example scripts use two Python packages: `anthropic` (the Claude API SDK) and `numpy` (used for the RAG example's math).

With your virtual environment activated (you see `(.venv)` in the prompt), run:

```
pip install anthropic numpy
```

Wait for it to finish - you'll see a series of "Successfully installed..." messages.

> **Note:** This project does not currently include a `requirements.txt` file pinning exact versions. See `PROJECT_REVIEW.md` for why adding one is recommended. Until then, the command above installs the latest available versions, which is sufficient to run the examples.

---

## 9. Creating Your .env File

A `.env` file stores secret values (like your API key) outside of your code, so you never accidentally share them.

1. In VS Code's file explorer, right-click the top-level `awesome-ai-workflows` folder -> **New File**.
2. Name it exactly: `.env`
3. Open it and add this line, replacing the placeholder with your real key (see next section):
   ```
   ANTHROPIC_API_KEY=your-api-key-here
   ```
4. Save the file.

> **Note:** This project does not currently include a `.env.example` template file. See `PROJECT_REVIEW.md` for a recommendation to add one. The single line above is all that's needed for the example scripts to work.

---

## 10. Getting an Anthropic API Key

The example scripts call Claude via the Anthropic API, which requires a free account and an API key.

1. Go to **https://console.anthropic.com/**
2. Sign up or log in.
3. Navigate to **API Keys** in the console.
4. Click **Create Key**, give it a name, and copy the key (it starts with `sk-ant-...`).
5. Paste it into your `.env` file from Step 9.
6. Note that using the API may incur small usage charges after any free credits are used - check current pricing at **https://www.anthropic.com/pricing**.

---

## 11. Running the Example Scripts

With your virtual environment activated and dependencies installed, you can run any of the three examples directly:

```
python examples/streaming_chat.py
```
```
python examples/sql_agent.py
```
```
python examples/rag_query.py
```

(Use `python3` instead of `python` on macOS if `python` isn't recognized.)

What each one does:
- **`streaming_chat.py`** - demonstrates a streaming chatbot with short-term memory across two example turns. It prints the response to your screen as it's generated.
- **`sql_agent.py`** - demonstrates a model safely proposing a SQL query, which is validated before a (simulated) database call runs.
- **`rag_query.py`** - demonstrates document chunking for retrieval-augmented generation. Note: this script's `embed()` function is intentionally left as a stub (it will raise an error if you try to use the retrieval steps) - it's meant to show you where to plug in your own embedding provider.

---

## 12. Using the Startup Scripts (Easiest Option)

If you'd rather skip manual terminal commands, this project includes double-click startup scripts that automate Steps 6-8 and let you pick which example to run:

- **Windows:** double-click `Start App.bat`
- **macOS:** double-click `Start App (Mac).command`
  - The first time, macOS may block it as from an "unidentified developer." Right-click the file -> **Open** -> **Open** to approve it once.

These scripts will create the virtual environment (if missing), activate it, install dependencies, check that your `.env` file exists, and then show you a menu to choose which example script to run.

---

## 13. Exploring the Workflow Documentation

The real value of this repository is the Markdown blueprints. Start with the root `README.md`, which has a full index and links to every workflow (chat, RAG, agents, SQL, email, customer support, and more). Each blueprint follows the same structure: Goal -> Architecture -> Flow Diagram -> Step-by-Step Process -> Required APIs -> Input/Output -> Example -> Error Handling -> Possible Improvements. Open any `.md` file in VS Code and use the Markdown preview (`Ctrl+Shift+V` / `Cmd+Shift+V`) for a nicer reading view.

---

## 14. Troubleshooting

**`python` is not recognized / command not found**
- Windows: Python wasn't added to PATH. Reinstall Python and check "Add python.exe to PATH."
- macOS: Use `python3` instead of `python` - macOS doesn't alias `python` by default.

**PowerShell says "running scripts is disabled on this system"**
- Open PowerShell as Administrator and run:
  ```
  Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
  ```
  Then try activating the virtual environment again.

**`pip install` fails or hangs**
- Check your internet connection.
- Make sure your virtual environment is activated (`(.venv)` should be visible in the prompt) before running `pip install`.

**`ModuleNotFoundError: No module named 'anthropic'`**
- Your virtual environment likely isn't activated, or dependencies weren't installed. Repeat Steps 7 and 8.

**`AuthenticationError` or `401` when running a script**
- Your `.env` file is missing, misnamed, or contains an invalid/expired API key. Double check Step 9 and 10. Also confirm the file is named exactly `.env` (not `.env.txt`).

**macOS says "Start App (Mac).command cannot be opened because it is from an unidentified developer"**
- Right-click the file -> **Open** -> click **Open** in the dialog. You only need to do this once.

**The RAG example (`rag_query.py`) crashes with `NotImplementedError`**
- This is expected if you run the commented-out retrieval lines - the `embed()` function is a placeholder. See Step 11.

---

## 15. FAQ

**Q: Do I need to know how to code to use this?**
A: To read the documentation blueprints, no. To run the example scripts or build on them, basic Python familiarity helps, but this guide gets you to "it runs" even as a complete beginner.

**Q: Is there a web interface or app window?**
A: No. Everything runs in the terminal/console as text output.

**Q: Will running the examples cost me money?**
A: Anthropic API usage is billed per request after free trial credits run out. The example scripts make small, cheap calls, but check current pricing before heavy use.

**Q: Can I use a different AI provider instead of Anthropic?**
A: The examples are written for the Anthropic SDK, but the underlying patterns (streaming, tool calling, RAG) apply to any major provider - you'd need to adapt the API calls.

**Q: Where do I put my own documents to try RAG?**
A: Edit the `document` variable in `examples/rag_query.py` and implement the `embed()` function with a real embedding provider (e.g., Voyage AI, OpenAI, Cohere).

---

## 16. Common Mistakes

- Forgetting to activate the virtual environment before installing packages or running scripts (you won't see `(.venv)` in your prompt).
- Naming the secrets file `.env.txt` instead of `.env` (Windows sometimes appends `.txt` automatically - enable "File name extensions" in File Explorer's View tab to check).
- Committing the `.env` file to Git/GitHub, which exposes your API key publicly (see [Security Recommendations](#17-security-recommendations)).
- Running `pip install` without activating the virtual environment first, which installs packages system-wide instead of in the isolated project environment.
- Expecting a graphical app or website - this project's runnable parts are terminal scripts only.

---

## 17. Security Recommendations

- **Never commit your `.env` file to Git or share it publicly.** Anyone with your API key can use it and incur charges on your account.
- Add a `.gitignore` file (see `PROJECT_REVIEW.md`) before pushing this project to GitHub, so `.env` and `.venv/` are never accidentally uploaded.
- Rotate (regenerate) your API key immediately in the Anthropic Console if you ever accidentally expose it.
- Treat the `sql_agent.py` example's validation logic as a demonstration, not a production-ready security control - always pair it with a read-only database role, as the script's comments note.
- Don't paste real customer or personal data into the example scripts while experimenting.

---

## 18. Next Learning Steps

- Read through `agents/agent-design-patterns.md` for a deeper look at multi-step and multi-agent systems.
- Try implementing the `embed()` function in `examples/rag_query.py` with a real embedding provider to make the RAG example fully functional.
- Explore the Anthropic API documentation: **https://docs.claude.com**
- Learn basic Git commands (`git init`, `git add`, `git commit`, `git push`) so you can version and share your own modifications.
- Once comfortable, review `PROJECT_REVIEW.md` in this repository for a full technical audit and ideas for extending the project (adding tests, a `requirements.txt`, CI, etc.).
