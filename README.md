<div align="center">

# MindLoom

### *Weaves messy, loose threads of thought into a neat, organised vault and knowledge graph.*

[![Release](https://img.shields.io/badge/Release-v0.1.0-0969DA?style=for-the-badge)](https://github.com/apoorvaaaa5/mindloom/releases/tag/v0.1.0)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Linux](https://img.shields.io/badge/Linux-systemd--user-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://systemd.io/)
[![Obsidian](https://img.shields.io/badge/Obsidian-PARA%20%2B%20MOCs-7C3AED?style=for-the-badge&logo=obsidian&logoColor=white)](https://obsidian.md/)
[![License: MIT](https://img.shields.io/badge/License-MIT-2EA44F?style=for-the-badge)](LICENSE)

*Brain-dump messy thoughts. Walk away. Come back to clean, structured, linked, and filed Obsidian notes.*

</div>

---

MindLoom is a lightweight Linux background daemon that watches your Obsidian inbox. A few minutes after you stop typing, it delegates formatting and classification to an AI agent governed by a declarative Markdown rulebook—producing clean notes with YAML properties, callouts, tables, diagrams, and internal links, and filing them into the right folder without you ever running a command.

Paired with the **Obsidian Git** community plugin, every raw capture and AI-formatted update is automatically versioned and backed up to GitHub.

---

## How It Works

```mermaid
flowchart LR
    Capture["Quick Capture in Obsidian<br/>(00_Inbox/)"] --> Debounce["Background Watcher<br/>(Inactivity Debounce + .swp Check)"]
    Debounce --> Guard["Safety & Idempotency<br/>(SHA-256 Hash + Size Cap)"]
    Guard --> Agent["AI Agent + Style Rulebook"]
    Agent --> Route{"Fits Existing Folder?"}
    Route -- Yes --> File["Format, Rename & Move<br/>+ Link in MOC"]
    Route -- "No / New Folder" --> Safe["Format in Inbox + Suggest Path<br/>(Waits for #approve-move)"]
    File --> Git["Obsidian Git Auto-Commit"]
    Safe --> Git
```

---

## Before & After

### Before — Raw Inbox Brain-Dump (`00_Inbox/Untitled.md`)
![Before - Raw Brain Dump](docs/screenshots/before_raw.jpg)

### After — Auto-Formatted & Filed (`30_Knowledge/Systems/Distributed Systems - Raft Consensus.md`)
![After - Formatted Note](docs/screenshots/after_formatted.jpg)

### Color-Coded Knowledge Graph
![Obsidian Graph & Canvas](docs/screenshots/graph_and_canvas.jpg)

---

## Key Features

- **Zero-Friction Capture:** Runs silently in the background via `systemd`—no hotkeys, no chat windows, no terminal commands to run.
- **Safe-Route Filing (Human-in-the-Loop):** Automatically files notes that clearly fit an existing folder. If a note is ambiguous or needs a brand-new folder, it formats it in-place and waits for a single `#approve-move` tag inside Obsidian.
- **Re-Polish Anytime:** Add `#reformat` to any older note in your vault to have it cleaned up in-place.
- **Built-In Guardrails:** Editor-lock awareness (`.swp`), SHA-256 content-hash idempotency (no infinite loops), prompt-injection isolation, size caps (100 KB), no-overwrite collision safety, and a `no_format: true` opt-out flag.
- **Zero External Dependencies:** Pure Python standard library (`~1.7 MB` RAM, zero AI calls while idle).

---

## Prerequisites

- **OS:** Linux with `systemd --user`
- **Python:** Python 3.10+ (standard library only, no `pip install` needed)
- **AI CLI:** [Antigravity CLI (`agy`)](https://antigravity.google) installed and authenticated
- **Obsidian:** Recommended with **Obsidian Git** (auto-backup) and **Dataview** (live dashboards)

---

## Quick Start (Zero Manual Config Editing)

1. **Clone the repository:**
   ```bash
   git clone https://github.com/apoorvaaaa5/mindloom.git
   cd mindloom
   ```

2. **Install & start the background service in one command** (pass your Obsidian vault path directly—no manual file editing needed):
   ```bash
   ./install.sh --vault ~/path/to/your/obsidian-vault --debounce 180
   ```
   > [!TIP]
   > `install.sh` saves your configuration, initializes the PARA folder layout and a starter `STYLE_GUIDE.md` in your vault (if not already present), and registers + starts a Linux `systemd --user` background service so it runs automatically on login without needing an open terminal.

3. **Customize your personal rules in one place (Optional):**
   Open `STYLE_GUIDE.md` in your vault (copied from [STYLE_GUIDE.example.md](STYLE_GUIDE.example.md)) and edit the **`## Custom Rules (Edit Here)`** section at the top to add your own folder preferences, tags, or formatting tastes.

---

## Project & Vault Structure

### Repository Layout

| Path | Purpose |
| :--- | :--- |
| [install.sh](install.sh) | One-command installer & `systemd --user` service setup |
| [kb_autoformat.py](kb_autoformat.py) | Zero-dependency background watcher & agent runner |
| [STYLE_GUIDE.example.md](STYLE_GUIDE.example.md) | Starter declarative rulebook (copied to vault) |
| [docs/screenshots/](docs/screenshots/) | Example before/after & graph screenshots |
| [LICENSE](LICENSE) | MIT License |

### Vault Layout Created (Usual PARA + MOCs)
```text
your-obsidian-vault/
├── 00_Inbox/                  # Stage 0 raw captures (set as Obsidian default new-note folder)
├── 10_MOCs/                   # Maps of Content & visual dashboards
├── 20_Projects/               # Active builds & goals (flat if 1 file, subfolder if >=2)
├── 30_Knowledge/              # Evergreen concept & study notes grouped by domain
├── 40_Resources/              # Reference links & cheat sheets
├── 90_Archives/               # Completed projects & large transcripts (untouched by daemon)
├── 99_Assets/                 # Images & templates
└── STYLE_GUIDE.md             # Your declarative formatting & routing rulebook
```

---

## Inline Tags & Controls

| Trigger / Flag | Where to Put It | What Happens |
| :--- | :--- | :--- |
| *(Automatic)* | Any note in `00_Inbox/` | Formatted after 3 mins of inactivity; moved if it fits an existing folder |
| `#approve-move` | Anywhere in a pending `00_Inbox/` note | Approves creating `suggested_path` and moves the note there automatically |
| `#reformat` | Anywhere in an existing note | Re-formats the note in-place and removes `#reformat` |
| `no_format: true` | YAML frontmatter | Permanently excludes the note from background formatting |

---

## Architecture & Engineering Decisions

- **Why Safe-Route over Blind Auto-Creation?** Roughly 90% of notes belong to an existing domain and are filed automatically. Requiring an inline `#approve-move` tag before creating new folders prevents an AI from spawning messy directories you have to clean up later.
- **Why SHA-256 Hashing?** Notes left in the inbox awaiting `#approve-move` stay untouched across future scans until you actually edit them again.
- **Why Declarative Rulebooks?** Keeping formatting, naming (`Context - Description.md`), and routing rules in `STYLE_GUIDE.md` lets you evolve the AI's behavior in plain English without touching Python code.

---

## Useful Commands

```bash
# Check background service status
systemctl --user status mindloom

# Watch live formatting logs
journalctl --user -u mindloom -f

# Pause or resume
systemctl --user stop mindloom
systemctl --user start mindloom
```

---

## License

Released under the [MIT License](LICENSE).
