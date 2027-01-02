"""Workflow regressions: disposable homes/repos, no network or real activation.

Run with Python 3, Git, Bash and Zsh on PATH. macOS and Homebrew are stubbed, so
the suite runs on Linux too.
"""

import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]


class Workflows(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="dotfiles-test-")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.home = self.root / "home"
        self.home.mkdir()
        self.repo = self.root / "checkout with spaces"
        self.upstream = self.root / "upstream"
        self.log = self.root / "activated.log"

        # Allowlist tools instead of inheriting the developer's PATH. In
        # particular, no real brew, sudo, or installer is reachable.
        for tool in ("bash", "sh", "git", "sed", "grep", "tr", "head", "id", "zsh", "cat"):
            executable = shutil.which(tool)
            if not executable:
                self.fail("Required test tool is missing: " + tool)
            (self.bin / tool).symlink_to(executable)
        self.env = {
            "HOME": str(self.home),
            "USER": "root",
            "PATH": str(self.bin),
            "TMPDIR": str(self.root),
            "LC_ALL": "C",
            "NO_COLOR": "1",
            "GIT_CONFIG_NOSYSTEM": "1",
            "GIT_CONFIG_GLOBAL": os.devnull,
            "GIT_ALLOW_PROTOCOL": "file",
            "GIT_TERMINAL_PROMPT": "0",
            "GIT_EDITOR": "true",
            "DOTFILES_DIR": str(self.repo),
            "DOTFILES_REPO_URL": str(self.upstream),
            "DOTFILES_TEST_LOG": str(self.log),
        }
        self.script("uname", 'echo "${TEST_OS:-Darwin}"\n')
        for tool in ("sudo", "curl"):
            self.script(tool, 'echo "Unexpected system command: $0" >&2; exit 99\n')
        for tool in ("xcode-select", "brew", "open"):
            self.script(tool, "exit 0\n")
        self.git(self.root, "init", "-q", "-b", "main", str(self.upstream))
        self.write(self.upstream, "config.txt", "upstream\n")
        for name in ("install.sh", "macos.sh"):
            self.write(self.upstream, name,
                       '#!/usr/bin/env bash\necho ' + name + ' >> "$DOTFILES_TEST_LOG"\n').chmod(0o755)
        self.commit(self.upstream)
        self.git(self.root, "clone", "-q", str(self.upstream), str(self.repo))

    def script(self, name, text, interpreter=None):
        path = self.bin / name
        path.write_text("#!" + (interpreter or str(self.bin / "bash")) + "\n" + text)
        path.chmod(0o755)

    def write(self, repo, name, text):
        path = repo / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def run_command(self, args, cwd=None, env=None, expected=0):
        result = subprocess.run(
            [str(arg) for arg in args],
            cwd=cwd or self.repo,
            env={**self.env, **(env or {})},
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=20,
        )
        if expected is not None:
            self.assertEqual(result.returncode, expected, result.stdout + result.stderr)
        return result

    def git(self, cwd, *args):
        return self.run_command([self.bin / "git", *args], cwd=cwd).stdout.strip()

    def commit(self, repo):
        self.git(repo, "add", "-A")
        self.git(repo, "-c", "user.name=Test", "-c", "user.email=test@example.invalid",
                 "commit", "-qm", "fixture", "--no-gpg-sign")

    def bootstrap(self, **kwargs):
        return self.run_command([self.bin / "bash", ROOT / "bootstrap.sh"], **kwargs)

    def linked_worktree(self):
        linked = self.root / "linked worktree"
        self.git(self.repo, "worktree", "add", "-q", "--detach", str(linked))
        self.assertTrue((linked / ".git").is_file())
        return linked

    def work_tree(self, branch, cwd=None, expected=0):
        code = 'source "$1"; _work_tree "$2" "$3" && print -rl -- $reply'
        result = self.run_command(
            [self.bin / "zsh", "-fc", code, "zsh", ROOT / "home/config/shell/functions.zsh",
             branch, cwd or self.repo], expected=expected)
        return result.stdout.splitlines()[-2:] if expected == 0 else result.stderr

    def test_work_makes_and_reopens_a_ticket_worktree(self):
        self.write(self.upstream, "config.txt", "newer\n")
        self.commit(self.upstream)
        path = self.home / "Developer/worktrees" / self.repo.name / "abc-12"
        want = ["abc-12", str(path)]
        self.assertEqual(self.work_tree("me/abc-12-fix-it"), want)
        self.assertEqual(self.git(path, "branch", "--show-current"), "me/abc-12-fix-it")
        self.assertEqual((path / "config.txt").read_text(), "newer\n")
        self.assertEqual(self.git(path, "for-each-ref", "--format=%(upstream)", "refs/heads/me"), "")
        for again in ("abc-12", "me/abc-12-fix-it"):
            self.assertEqual(self.work_tree(again, cwd=path), want)
        self.assertIn("is on 'me/abc-12-fix-it'", self.work_tree("me/abc-12-other", expected=1))

    def test_work_checks_out_an_existing_remote_branch(self):
        self.git(self.upstream, "branch", "me/fix-typo")
        name, path = self.work_tree("me/fix-typo")
        self.assertEqual(name, "fix-typo")
        self.assertEqual(self.git(path, "rev-parse", "--abbrev-ref", "@{u}"), "origin/me/fix-typo")

    def test_work_refuses_a_bad_branch_name(self):
        self.assertIn("not a folder or a branch name", self.work_tree("-bad", expected=1))

    def test_work_prompt_carries_the_ticket_text_as_is(self):
        text = "Fix \"it\" $(touch pwned) `touch pwned` \\n 100%"
        ticket = self.write(self.root, "ticket.md", text + "\n")
        code = 'source "$1"; _work_prompt ABC-12 worker Codex reviewer "You change things." "$2"'
        run = lambda path: self.run_command(
            [self.bin / "zsh", "-fc", code, "zsh", ROOT / "home/config/shell/functions.zsh", path]).stdout
        self.assertIn("<ticket>\n" + text + "\n</ticket>", run(ticket))
        self.assertIn("I will give you the details", run(self.root / "none.md"))
        self.assertFalse((self.repo / "pwned").exists())

    def test_bootstrap_preserves_untracked_collision(self):
        local = self.write(self.repo, "new-config.txt", "local work\n")
        self.write(self.upstream, "new-config.txt", "upstream\n")
        self.commit(self.upstream)
        before = self.git(self.repo, "rev-parse", "HEAD")
        self.bootstrap(expected=1)
        self.assertEqual(local.read_text(), "local work\n")
        self.assertEqual(self.git(self.repo, "rev-parse", "HEAD"), before)
        self.assertFalse(self.log.exists(), "A refused refresh must not activate")

    def test_bootstrap_preserves_tracked_edits(self):
        self.write(self.repo, "config.txt", "local edit\n")
        self.bootstrap(expected=1)
        self.assertEqual((self.repo / "config.txt").read_text(), "local edit\n")

    def test_bootstrap_preserves_local_commits(self):
        self.write(self.repo, "config.txt", "local commit\n")
        self.commit(self.repo)
        before = self.git(self.repo, "rev-parse", "HEAD")
        self.bootstrap(expected=1)
        self.assertEqual(self.git(self.repo, "rev-parse", "HEAD"), before)

    def test_bootstrap_activates_on_first_clone_and_clean_rerun(self):
        fresh = self.root / "fresh"
        for _ in range(2):
            self.bootstrap(env={"DOTFILES_DIR": str(fresh)})
            self.assertEqual(self.log.read_text().split(), ["install.sh", "macos.sh"])
            self.log.unlink()

    def test_bootstrap_refuses_other_systems(self):
        fresh = self.root / "fresh"
        result = self.bootstrap(env={"TEST_OS": "Linux", "DOTFILES_DIR": str(fresh)}, expected=1)
        self.assertIn("macOS-only", result.stderr)
        self.assertFalse(fresh.exists())

    def test_bootstrap_force_requires_explicit_one(self):
        local = self.write(self.repo, "new-config.txt", "local work\n")
        self.write(self.upstream, "new-config.txt", "upstream\n")
        self.commit(self.upstream)
        self.bootstrap(env={"DOTFILES_FORCE_RESET": "0"}, expected=1)
        self.assertEqual(local.read_text(), "local work\n")
        self.bootstrap(env={"DOTFILES_FORCE_RESET": "1"})
        self.assertEqual(local.read_text(), "upstream\n")

    def test_bootstrap_refreshes_linked_worktree(self):
        linked = self.linked_worktree()
        self.write(self.upstream, "config.txt", "newer\n")
        self.commit(self.upstream)
        self.bootstrap(cwd=linked, env={"DOTFILES_DIR": str(linked)})
        self.assertEqual((linked / "config.txt").read_text(), "newer\n")

    def zsh(self, code, *args, **kwargs):
        return self.run_command(
            [self.bin / "zsh", "-f", "-c", 'source "$1"\n' + code,
             "test", ROOT / "home/config/shell/aliases.zsh", *args], **kwargs
        )

    def test_cd_failure_prevents_guarded_command(self):
        result = self.zsh('z() { return 17; }\neval \'cd missing && print BAD\'', expected=1)
        self.assertEqual(result.stdout, "")
        self.assertIn("Directory not found", result.stderr)

    def test_cd_success_for_directory_zoxide_and_home(self):
        target = self.root / "target with spaces"
        target.mkdir()
        self.zsh('eval \'cd "$2"\' && [[ "$PWD" == "$2" ]]', target)
        self.zsh('z() { builtin cd "$2"; }\neval \'cd query "$2"\' && [[ "$PWD" == "$2" ]]', target)
        self.zsh('eval cd && [[ "$PWD" == "$HOME" ]]')

    def test_git_changes_covers_all_work_and_leaves_the_index_alone(self):
        for tool in ("cp", "mktemp", "rm"):
            (self.bin / tool).symlink_to(shutil.which(tool))
        env = dict(self.env, GIT_CONFIG_GLOBAL=str(ROOT / "home/config/git/config"))
        self.git(self.repo, "switch", "-q", "-c", "work")
        self.write(self.repo, "committed.txt", "committed\n")
        self.commit(self.repo)
        self.write(self.repo, "staged.txt", "staged\n")
        self.git(self.repo, "add", "staged.txt")
        self.write(self.repo, "config.txt", "edited\n")
        self.write(self.repo, "sub/new file.txt", "untracked\n")
        index = (self.repo / ".git/index").read_bytes()

        result = self.run_command(["git", "changes"], cwd=self.repo / "sub", env=env)
        for line in ("+committed", "+staged", "+edited", "+untracked"):
            self.assertIn(line, result.stdout)
        self.assertEqual(index, (self.repo / ".git/index").read_bytes())
        self.assertEqual([], list(self.root.glob("tmp.*")))

        result = self.run_command(["git", "changes", "HEAD"], cwd=self.repo, env=env)
        self.assertNotIn("+committed", result.stdout)
        self.run_command(["git", "changes", "missing"], cwd=self.repo, env=env, expected=1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
