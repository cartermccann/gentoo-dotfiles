"""Sent to python3 over SSH by auseklis-project. Never installed on the server."""
import fcntl
import json
import os
from pathlib import Path
import subprocess
import sys

HOME = Path.home()
ROOT = HOME / "projects"

def run(*args):
    return subprocess.check_output(args, text=True, stderr=subprocess.PIPE).strip()

class HerdrNotRunning(RuntimeError):
    pass

def herdr(*args):
    response = subprocess.run(["herdr", *args], text=True, capture_output=True)
    if response.returncode:
        try:
            error = json.loads(response.stderr).get("error", {})
        except ValueError:
            error = {}
        if error.get("code") == "server_not_running":
            raise HerdrNotRunning(error["message"])
        response.check_returncode()
    result = json.loads(response.stdout)
    if result.get("error"):
        raise RuntimeError(str(result["error"]))
    return result["result"]

def repositories():
    repos = []
    skip = {".git", ".cache", ".direnv", "node_modules", "target", ".venv"}
    for root, dirs, files in os.walk(ROOT):
        path = Path(root)
        dirs[:] = [d for d in dirs if d not in skip and not d.startswith(".")]
        if (path / ".git").exists():
            repos.append(path)
        if len(path.relative_to(ROOT).parts) >= 4:
            dirs.clear()
    if (HOME / "nix-config/.git").exists():
        repos.append(HOME / "nix-config")
    projects = []
    for p in repos:
        try:
            stamp = int(run("git", "-C", str(p), "log", "-1", "--format=%ct"))
        except (subprocess.CalledProcessError, ValueError):
            stamp = 0
        try:
            branch = run("git", "-C", str(p), "branch", "--show-current")
        except subprocess.CalledProcessError:
            branch = ""
        label = str(p.relative_to(ROOT)) if p.is_relative_to(ROOT) else p.name
        projects.append({"path": str(p), "label": label, "branch": branch, "stamp": stamp})
    return sorted(projects, key=lambda p: (-p["stamp"], p["label"]))

def open_project(value, agent):
    directory = Path(value).resolve(strict=True)
    standalone = (HOME / "nix-config").resolve()
    if not (directory.is_relative_to(ROOT.resolve()) or directory == standalone) or not (directory / ".git").exists():
        raise ValueError("Choose a Git project under ~/projects or ~/nix-config")
    if agent not in ("", "claude", "codex"):
        raise ValueError("Unknown agent")
    label = str(directory.relative_to(ROOT.resolve())) if directory.is_relative_to(ROOT.resolve()) else directory.name
    # Serialize competing launcher clicks, including clients on other devices.
    runtime = Path(os.environ["XDG_RUNTIME_DIR"])
    with (runtime / "auseklis-project.lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        workspaces = herdr("workspace", "list")["workspaces"]
        existing = next((w for w in workspaces if w.get("label") == label), None)
        cwd = str(directory)
        if existing:
            ws = str(existing["workspace_id"])
            if agent:
                pane = str(herdr("pane", "list", "--workspace", ws)["panes"][0]["pane_id"])
                new = herdr("pane", "split", pane, "--direction", "right", "--cwd", cwd, "--no-focus")["pane"]["pane_id"]
                run("herdr", "pane", "run", str(new), agent)
            run("herdr", "workspace", "focus", ws)
        else:
            root = str(herdr("workspace", "create", "--cwd", cwd, "--label", label, "--focus")["root_pane"]["pane_id"])
            herdr("pane", "split", root, "--direction", "down", "--ratio", "0.8", "--cwd", cwd, "--no-focus")
            right = str(herdr("pane", "split", root, "--direction", "right", "--ratio", "0.6", "--cwd", cwd, "--no-focus")["pane"]["pane_id"])
            codex = str(herdr("pane", "split", right, "--direction", "down", "--ratio", "0.5", "--cwd", cwd, "--no-focus")["pane"]["pane_id"])
            for pane, cmd in [(root, ("nvim", ".")), (right, ("claude",)), (codex, ("codex",))]:
                run("herdr", "pane", "run", pane, *cmd)
    return True

def dispatch(args):
    command, *args = args
    if command == "ready":
        try:
            herdr("workspace", "list")
            return True
        except HerdrNotRunning:
            return False
    if command == "projects":
        return repositories()
    if command == "agents":
        try:
            return herdr("agent", "list")["agents"]
        except HerdrNotRunning:
            return []
    if command == "focus":
        run("herdr", "agent", "focus", *args)
        return True
    if command == "open":
        return open_project(*args)
    raise ValueError("Unknown project action")

if __name__ == "__main__":
    try:
        print(json.dumps(dispatch(sys.argv[1:])))
    except (OSError, ValueError, KeyError, RuntimeError, subprocess.CalledProcessError) as exc:
        sys.exit(exc.stderr.strip() if isinstance(exc, subprocess.CalledProcessError) and exc.stderr else str(exc))
