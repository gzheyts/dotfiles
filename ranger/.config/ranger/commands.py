# Custom commands — loaded in addition to ranger's default commands.py.
# Keep this tidy: only what's added on top of stock belongs here.

from __future__ import (absolute_import, division, print_function)

import os
import shlex
import shutil
import subprocess

from ranger.api.commands import Command


class fzf_jump(Command):
    """:fzf_jump

    Jump to a directory under the current one, picked with fzf.
    Uses fd (fdfind on Debian/Ubuntu); requires fzf.
    """

    def execute(self):
        fd = shutil.which('fd') or shutil.which('fdfind')
        if not fd:
            self.fm.notify("gf needs fd/fdfind in $PATH", bad=True)
            return
        base = self.fm.thisdir.path
        cmd = (
            "{fd} --type d --hidden --exclude .git --exclude node_modules "
            "2>/dev/null | fzf --height 40% --reverse"
        ).format(fd=shlex.quote(fd))
        proc = self.fm.execute_command(cmd, cwd=base, stdout=subprocess.PIPE)
        stdout, _ = proc.communicate()
        if proc.returncode == 0 and stdout:
            target = stdout.decode('utf-8', 'replace').strip()
            if target:
                self.fm.cd(os.path.join(base, target))


class z(Command):
    """:z [query]

    cd into a directory from the zoxide database: with a query, straight to
    the best match; without one, zoxide's interactive fzf picker (-i).
    """

    def execute(self):
        query = self.rest(1)
        if query:
            cmd = "zoxide query " + shlex.quote(query)
        else:
            cmd = "zoxide query -i"
        proc = self.fm.execute_command(cmd, stdout=subprocess.PIPE)
        stdout, _ = proc.communicate()
        if proc.returncode == 0 and stdout:
            target = stdout.decode('utf-8', 'replace').strip()
            if os.path.isdir(target):
                self.fm.cd(target)


class theme(Command):
    """:theme

    Pick a colorscheme with fzf, apply it live, and persist the choice to
    rc.conf (rewrites the `set colorscheme ...` line). Cancelling (Esc or an
    empty selection) changes nothing. Requires fzf.
    """

    def execute(self):
        from ranger.gui.colorscheme import get_all_colorschemes

        schemes = get_all_colorschemes(self.fm)
        if not schemes:
            self.fm.notify("no colorschemes found", bad=True)
            return

        args = " ".join(shlex.quote(name) for name in schemes)
        cmd = (
            "printf '%s\\n' " + args +
            " | fzf --height 40% --reverse --prompt 'theme> '"
        )
        proc = self.fm.execute_command(cmd, stdout=subprocess.PIPE)
        stdout, _ = proc.communicate()
        if proc.returncode != 0 or not stdout:
            return

        name = stdout.decode('utf-8', 'replace').strip()
        if name not in schemes:
            return

        self.fm.settings.set('colorscheme', name)
        self._persist(name)
        self.fm.notify("colorscheme: " + name)

    def _persist(self, name):
        rc = self.fm.confpath('rc.conf')
        line = "set colorscheme " + name
        try:
            with open(rc, 'r') as f:
                lines = f.readlines()
        except OSError as err:
            self.fm.notify("could not read rc.conf: %s" % err, bad=True)
            return
        new = []
        wrote = False
        for old in lines:
            if old.lstrip().startswith('set colorscheme'):
                new.append(line + '\n')
                wrote = True
            else:
                new.append(old)
        if not wrote:
            new.append(line + '\n')
        try:
            # write in place: rc.conf is a stow symlink, and 'w' writes
            # through it to the repo file (os.replace would sever the link).
            with open(rc, 'w') as f:
                f.writelines(new)
        except OSError as err:
            self.fm.notify("could not write rc.conf: %s" % err, bad=True)
