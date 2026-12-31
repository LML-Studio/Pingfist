"""Local music picker for iPeel. Run beside studio.py on Windows."""
import os
from pathlib import Path
from queue import Empty, SimpleQueue
import sys
from threading import Thread
import tkinter as tk
from tkinter import filedialog, messagebox, scrolledtext

HERE = Path(__file__).resolve().parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(HERE))
try:
    import studio
except ImportError as exc:
    if __name__ == "__main__":
        messagebox.showerror("SpotiFight Studio", f"Extract the entire Studio ZIP before opening it.\n\n{exc}")
        sys.exit(1)
    raise

BG, CARD, BUTTON = "#101917", "#1b2623", "#303f39"
GREEN, INK, MUTED = "#4df790", "#f0f6f4", "#bfd0c8"
DESCRIPTIONS = {"Chill": "Outside combat", "Battle": "In combat", "Fanfare": "Once after combat"}
TITLE = "SpotiFight Studio"
FORMATS = "WAV, MP3, Ogg Vorbis or MIDI"


def label(parent, text, size=10, color=INK, weight="normal", **kwargs):
    return tk.Label(parent, text=text, fg=color, bg=parent["bg"], font=("Segoe UI", size, weight),
                    anchor="w", justify="left", padx=0, pady=0, **kwargs)


def button(parent, text, command, primary=False):
    widget = tk.Button(parent, text=text, command=command, font=("Segoe UI", 10, "bold"),
                       fg=BG if primary else INK, bg=GREEN if primary else BUTTON, activeforeground=BG,
                       activebackground="#a6fac6", disabledforeground="#87968f", relief="flat", borderwidth=0,
                       highlightthickness=2, highlightcolor="#ffffff", highlightbackground=parent["bg"],
                       padx=12, pady=6, takefocus=True, cursor="hand2")

    def activate(event):
        widget.invoke()
        return "break"

    widget.bind("<Return>", activate)
    return widget


def count(n):
    return f"{n} track" if n == 1 else f"{n} tracks"


def confirm(parent, target, files):
    """Always show the complete selection. Closing, Escape and initial Return cancel."""
    dialog = tk.Toplevel(parent, bg=BG, padx=20, pady=16)
    dialog.transient(parent)
    dialog.title(f"{TITLE}  /  Review")
    selected = {path.parent.name for path in files}
    names = ", ".join(kind for kind in studio.KINDS if kind in selected)
    label(dialog, f"Replace playlists for {names}?", 15, weight="bold").pack(fill="x")
    label(dialog, "This changes the library for everyone on this installation.\n"
                  "Other playlists, originals and previous audio files stay in place.", color=MUTED).pack(
        fill="x", pady=(4, 10))
    preview = scrolledtext.ScrolledText(dialog, height=10, width=58, padx=10, pady=7, relief="flat",
                                       wrap="char", fg=INK, bg=CARD, font=("Segoe UI", 10), takefocus=True,
                                       highlightthickness=2, highlightcolor=GREEN, highlightbackground=CARD)
    preview.tag_configure("header", foreground=GREEN)
    preview.insert("end", "DESTINATION\n", "header")
    preview.insert("end", str(target) + "\n")
    for kind in studio.KINDS:
        if kind in selected:
            preview.insert("end", f"\n{kind.upper()}\n", "header")
            for path in files:
                if path.parent.name == kind:
                    preview.insert("end", path.name + "\n")

    def tab(event):
        neighbor = preview.tk_focusPrev() if event.state & 1 else preview.tk_focusNext()
        neighbor.focus_set()
        return "break"

    preview.bind("<Tab>", tab)
    preview.configure(state="disabled")
    preview.pack(fill="both", expand=True)
    label(dialog, "Keep WoW closed. Import only music you have permission to use.\n"
                  "The previous index is backed up locally. Nothing is uploaded.", color=MUTED).pack(
        fill="x", pady=12)
    accepted = False

    def accept():
        nonlocal accepted
        accepted = True
        dialog.destroy()

    back = button(dialog, "Cancel", dialog.destroy)
    back.pack(side="left")
    button(dialog, "Import " + count(len(files)), accept, True).pack(side="right")
    dialog.bind("<Escape>", lambda event: dialog.destroy())
    dialog.update_idletasks()
    dialog.minsize(dialog.winfo_reqwidth(), dialog.winfo_reqheight())
    dialog.grab_set()
    back.focus_set()
    parent.wait_window(dialog)
    return accepted


class Studio:
    def __init__(self, root):
        self.root = root
        self.busy = False
        self.buttons = []
        self.counts = {}
        self.events = SimpleQueue()
        root.title(TITLE)
        root.configure(bg=BG, padx=20, pady=16)
        header = tk.Frame(root, bg=BG)
        header.pack(fill="x")
        # The same mint note and gold spark as the phone icon. No game files needed.
        size = root.winfo_pixels("32p")
        mark = tk.Canvas(header, height=size, width=size, highlightthickness=0, bg=BG)
        mark.create_polygon(43,17, 59,13, 57,21, 68,23, 80,21, 89,16, 72,46, 87,41, 58,70,
                            68,50, 56,54, 65,38, 54,37, 46,70, 43,77, 36,83, 28,86, 19,85,
                            14,79, 13,72, 17,66, 25,60, 35,58, fill=GREEN)
        mark.create_polygon(23,22, 26,31, 35,34, 26,37, 23,46, 20,37, 11,34, 20,31, fill="#ffdf58")
        mark.scale("all", 0, 0, size / 100, size / 100)
        mark.pack(side="left", padx=(0, 8))
        label(header, TITLE, 19, weight="bold").pack(side="left")
        label(header, "iPeel  /  Tel'Abim Mobile", 10, GREEN, "bold").pack(side="right")
        label(root, f"Copy {FORMATS} files into the folders below.\n"
                    "Up to 100 tracks in your library, from 0.5 seconds to 10 minutes each.", color=MUTED).pack(
            fill="x", pady=(8, 14))
        for kind in studio.KINDS:
            row = tk.Frame(root, bg=CARD, padx=12, pady=8)
            row.pack(fill="x", pady=(0, 6))
            row.columnconfigure(0, weight=1)
            label(row, kind, 13, weight="bold").grid(row=0, column=0, sticky="w")
            label(row, DESCRIPTIONS[kind], 9, MUTED).grid(row=1, column=0, sticky="w")
            self.counts[kind] = label(row, "", 10, GREEN, width=12)
            self.counts[kind].grid(row=0, column=1, rowspan=2, padx=10)
            folder = button(row, "Open folder", lambda k=kind: self.open_folder(k))
            review = button(row, f"Review {kind}", lambda k=kind: self.review((k,)))
            folder.grid(row=0, column=2, rowspan=2, padx=(0, 6))
            review.configure(width=14)
            review.grid(row=0, column=3, rowspan=2)
            self.buttons.extend((folder, review))
        footer = tk.Frame(root, bg=BG)
        footer.pack(fill="x", pady=(8, 6))
        refresh = button(footer, "Refresh  (F5)", self.refresh)
        refresh.pack(side="left")
        all_tracks = button(footer, "Review all folders", lambda: self.review(studio.KINDS), True)
        all_tracks.pack(side="right")
        self.buttons.extend((refresh, all_tracks))
        self.status = label(root, "Choose Review to select your _forever_ folder. Nothing is uploaded.",
                            10, MUTED, height=2, width=1)
        self.status.pack(fill="x")
        self.status.bind("<Configure>", lambda event: self.status.configure(wraplength=max(event.width - 4, 1)))
        root.protocol("WM_DELETE_WINDOW", self.close)
        root.bind("<Escape>", self.close)
        root.bind("<F5>", self.refresh)
        root.bind("<FocusIn>", lambda event: self.refresh() if event.widget == root else None)
        self.refresh()
        self.buttons[0].focus_set()
        root.update_idletasks()
        root.minsize(root.winfo_reqwidth(), root.winfo_reqheight())

    def close(self, event=None):
        if self.busy:
            self.status.configure(text="Please wait for the import to finish before closing Studio.")
        else:
            self.root.destroy()

    def refresh(self, event=None):
        if self.busy:
            return
        for kind in studio.KINDS:
            try:
                self.counts[kind].configure(text=count(len(studio.scan(HERE, (kind,)))), fg=GREEN)
            except (ValueError, OSError, RuntimeError):
                self.counts[kind].configure(text="Check folder", fg="#ffb097")

    def open_folder(self, kind):
        try:
            directory = studio.directory(HERE / kind)
            if directory != HERE / kind or not directory.is_dir() or directory.resolve() != directory:
                raise ValueError("Extract the entire Studio ZIP and use the original folders.")
            studio.private_folder(directory)
            os.startfile(directory)
        except (ValueError, OSError, RuntimeError) as exc:
            messagebox.showerror(TITLE, str(exc), parent=self.root)

    def review(self, kinds):
        if self.busy:
            return
        try:
            files = studio.scan(HERE, kinds)
            if not files:
                messagebox.showinfo(TITLE, f"Copy {FORMATS} files into {', '.join(kinds)} to get started.",
                                    parent=self.root)
                return
            snapshots = [studio.ordinary(path) for path in files]
            chosen = filedialog.askdirectory(parent=self.root, mustexist=True,
                                             title="Choose the _forever_ folder containing iPeel")
            if not chosen:
                return
            client = Path(chosen)
            target = studio.verify_client(client)
            if not confirm(self.root, target, files):
                return
            if files != studio.scan(HERE, kinds) or snapshots != [studio.ordinary(path) for path in files]:
                raise ValueError("Your selection changed. Review the folders again.")
            self.set_busy(True)
            self.status.configure(text="Preparing the import. Keep WoW closed.")
            Thread(target=self.work, args=(client, kinds, files)).start()
            self.root.after(80, self.poll)
        except (ValueError, OSError, RuntimeError) as exc:
            self.set_busy(False)
            messagebox.showerror(TITLE, str(exc), parent=self.root)

    def set_busy(self, busy):
        self.busy = busy
        for widget in self.buttons:
            widget.configure(state="disabled" if busy else "normal")

    def work(self, client, kinds, files):
        try:
            backup = studio.import_tracks(client, HERE, kinds, files,
                                          lambda text: self.events.put(("progress", text)))
            self.events.put(("success", backup))
        except Exception as exc:
            self.events.put(("error", str(exc) or type(exc).__name__))

    def poll(self):
        try:
            while True:
                event, value = self.events.get_nowait()
                if event != "progress":
                    break
                self.status.configure(text=value[:110])
        except Empty:
            self.root.after(80, self.poll)
            return
        self.set_busy(False)
        self.refresh()
        if event == "success":
            self.status.configure(text="Import complete. Open Media > SpotiFight in iPeel.")
            messagebox.showinfo(TITLE, "Launch Forever and open iPeel > Media > SpotiFight.\n"
                                f"Turn music on, then tap a track.\n\nPrevious index backup\n{value}", parent=self.root)
        else:
            self.status.configure(text="Import failed. Review your selection before trying again.")
            messagebox.showerror(TITLE, value[:800], parent=self.root)


if __name__ == "__main__":
    window = tk.Tk()
    app = Studio(window)
    if len(sys.argv) == 2 and sys.argv[1] in studio.KINDS:
        window.after(50, app.review, (sys.argv[1],))
    window.mainloop()
