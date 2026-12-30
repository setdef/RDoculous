# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Python imports this file as it starts, when PYTHONPATH has its folder. It
# writes a file, at the path in APPEARING_FILE, right before the program first
# lists a folder that has a LICENSES folder in it, as reuse does a project's.
import os
import sys

_written = False


def _write(event, args):
    global _written
    if event != "os.scandir" or _written:
        return
    if os.path.isdir(os.path.join(os.fsdecode(args[0] or "."), "LICENSES")):
        _written = True
        path = os.environ["APPEARING_FILE"]
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as file:
            file.write("A file without a license.\n")


sys.addaudithook(_write)
