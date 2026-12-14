#!/usr/bin/env python
# -*- coding: UTF-8 -*-
# Copyright (c) @speedy2026
from __future__ import absolute_import, print_function

from Tools.Directories import resolveFilename, SCOPE_PLUGINS
from Components.Language import language
from Screens.MessageBox import MessageBox

from os.path import exists, join, dirname
from enigma import getDesktop, gRGB, quitMainloop
from skin import parseColor

from os import makedirs, rmdir, walk, remove

import gettext
import codecs
import shutil
from contextlib import closing
try:
    from urllib.request import Request, urlopen
except ImportError:
    from urllib2 import Request, urlopen
import subprocess
import sys
import tempfile
import os


# ============================================================================
# VERSION / AUTHOR
# ============================================================================

__version__ = "2.4.2"
VERSION = __version__

_AUTHOR_ = "by speedy005 - 2026"
IDEAS = "@speedy005"
THANKS = "@speedy005 | @Caught"


# ============================================================================
# PATHS
# ============================================================================

TEMP_DIR = "/tmp/speedy_TheWeather"
SYSTEM_DIR = "/etc/enigma2/speedy_TheWeather"

PLUGIN_PATH = dirname(__file__)


def package_format():
    """Only packages ship a marker. A broken marker must never enable a file update."""
    for kind in ("deb", "ipk"):
        if os.path.lexists(join(PLUGIN_PATH, ".managed-" + kind)):
            return kind
    return None


def native_json(value):
    """Enigma2 on Python 2 expects UTF-8 bytes for labels, URLs and filenames."""
    if str is type(u""):
        return value
    if isinstance(value, type(u"")):
        return value.encode("utf-8")
    if isinstance(value, list):
        return [native_json(item) for item in value]
    if isinstance(value, dict):
        return dict((native_json(k), native_json(v)) for k, v in value.items())
    return value


# ============================================================================
# UPDATE
# ============================================================================

GITHUB_REPOSITORY = "speedy005/speedy_TheWeather"
GITHUB_BRANCH = "master"

UPDATE_RAW_BASE = (
    "https://raw.githubusercontent.com/"
    "speedy005/speedy_TheWeather/"
    "refs/heads/master"
)

UPDATE_PLUGIN_URL = UPDATE_RAW_BASE + "/plugin.py"
UPDATE_INSTALLER_URL = UPDATE_RAW_BASE + "/installer.sh"

UPDATE_INSTALLER_PATH = join(
    TEMP_DIR,
    "speedy_TheWeather_update_installer.sh"
)


# ============================================================================
# UPDATE - GUI RESTART CALLBACK
# ============================================================================

def restartGuiCallback(answer):
    """
    Called after the update confirmation dialog.

    YES:
        Restart Enigma2 GUI.

    NO:
        Do nothing and keep Enigma2 running.
    """

    if answer:

        print(
            "[UPDATE] User selected YES."
        )

        print(
            "[UPDATE] Restarting Enigma2 GUI..."
        )

        quitMainloop(3)

    else:

        print(
            "[UPDATE] User selected NO."
        )

        print(
            "[UPDATE] Enigma2 GUI will not be restarted."
        )


# ============================================================================
# UPDATE - ASK FOR GUI RESTART
# ============================================================================

def askRestartGui(session):
    """
    Ask the user whether the Enigma2 GUI should be restarted
    after a successful plugin update.
    """

    if session is None:

        print(
            "[UPDATE] No Enigma2 session available."
        )

        return


    print(
        "[UPDATE] Opening GUI restart confirmation..."
    )


    session.openWithCallback(
        restartGuiCallback,
        MessageBox,
        _(
            "speedy_TheWeather was updated successfully."
            "\n\n"
            "Do you want to restart the GUI now?"
        ),
        MessageBox.TYPE_YESNO
    )


# ============================================================================
# UPDATE
# ============================================================================

def download_update(url, timeout=30):
    """Use the interpreter's verified HTTPS client on both image families."""
    if not url.startswith("https://raw.githubusercontent.com/speedy005/speedy_TheWeather/"):
        raise ValueError("Unexpected update origin")
    request = Request(url, headers={"User-Agent": "speedy_TheWeather/" + VERSION})
    with closing(urlopen(request, timeout=timeout)) as response:
        if not response.geturl().startswith("https://raw.githubusercontent.com/speedy005/speedy_TheWeather/"):
            raise ValueError("Unexpected update redirect")
        data = response.read(4194305)
        length = response.headers.get("Content-Length")
        if length is not None and int(length) != len(data):
            raise IOError("Incomplete update download")
    if not data or len(data) > 4194304:
        raise ValueError("Invalid update download")
    return data


def update_plugin(session=None):
    """Run only the repository installer and ask about restarting after success."""
    if package_format():
        return False
    path = None
    try:
        from . import plugin
        data = download_update(UPDATE_INSTALLER_URL)
        version = plugin._update_extract_installer_info(data.decode("utf-8"))["version"]
        if not version or not plugin._update_is_newer(version):
            return False
        with tempfile.NamedTemporaryFile(prefix=".weather-", suffix=".sh", delete=False) as stream:
            path = stream.name
            stream.write(data)
        if subprocess.call(["/bin/sh", path, "--python-major", str(sys.version_info[0])]) != 0:
            return False
    except Exception as error:
        print("[UPDATE] Installer failed:", error)
        return False
    finally:
        if path and os.path.exists(path):
            os.unlink(path)
    if session is not None:
        askRestartGui(session)
    return True


# ============================================================================
# DEBUG / CACHE
# ============================================================================

DEBUG = True
CACHE_EXPIRE = 3600


# ============================================================================
# CREATE REQUIRED DIRECTORIES
# ============================================================================

if not exists(SYSTEM_DIR):

    makedirs(
        SYSTEM_DIR
    )


if not exists(TEMP_DIR):

    makedirs(
        TEMP_DIR
    )


# ============================================================================
# LANGUAGE
# ============================================================================

PluginLanguageDomain = "speedy_TheWeather"
PluginLanguagePath = resolveFilename(SCOPE_PLUGINS, "Extensions/speedy_TheWeather/locale")
_catalogs = {}


def language_code():
    code = (language.getLanguage() or "en").replace("-", "_").split("_", 1)[0].lower()
    return "ua" if code == "uk" else code


def _(text):
    if not text:
        return ""
    code = language_code()
    if code not in _catalogs:
        _catalogs[code] = gettext.translation(
            PluginLanguageDomain, PluginLanguagePath, languages=[code, "en"], fallback=True
        )
    catalog = _catalogs[code]
    if hasattr(catalog, "ugettext"):
        key = text.decode("utf-8") if isinstance(text, bytes) else text
        return catalog.ugettext(key).encode("utf-8")
    return catalog.gettext(text)


# ============================================================================
# HTTP HEADERS
# ============================================================================

HEADERS = {
    "User-Agent": "speedy_TheWeather/" + VERSION,
    "Accept": (
        "text/html,application/xhtml+xml,"
        "application/xml;q=0.9,*/*;q=0.8"
    ),
    "Accept-Language": (
        "it-IT,it;q=0.9,en-US;q=0.8,en;q=0.7"
    ),
    "Connection": "keep-alive",
}


OSM_HEADERS = {
    "User-Agent": (
        "speedy_TheWeather/2.4.2 "
        "(Enigma2; OpenStreetMap; non-commercial; "
        "+https://github.com/speedy005/speedy_TheWeather)"
    ),
    "Accept": (
        "image/webp,image/png,image/*;q=0.8"
    ),
    "Accept-Language": (
        "it-IT,it;q=0.9,en-US;q=0.8,en;q=0.7"
    ),
    "Connection": "keep-alive",
}


# ============================================================================
# SCREEN RESOLUTION
# ============================================================================

def get_screen_resolution():

    desktop = getDesktop(0)

    return desktop.size()


def get_resolution_type():

    width = get_screen_resolution().width()

    if width >= 2560:

        return "wqhd"

    elif width >= 1920:

        return "fhd"

    else:

        return "hd"


# ============================================================================
# GLOBAL THEME
# ============================================================================

def apply_global_theme(screen):
    """
    Applies the background color from set_color.conf
    and transparency from set_alpha.conf.
    """

    color_file = join(
        SYSTEM_DIR,
        "set_color.conf"
    )

    alpha_file = join(
        SYSTEM_DIR,
        "set_alpha.conf"
    )


    # ------------------------------------------------------------------------
    # Background color
    # ------------------------------------------------------------------------

    if exists(color_file):

        try:

            with open(
                color_file,
                "r"
            ) as f:

                parts = (
                    f.read()
                    .strip()
                    .split()
                )

                if len(parts) >= 3:

                    r = parts[0]
                    g = parts[1]
                    b = parts[2]

                    bg_color = gRGB(
                        int(r),
                        int(g),
                        int(b)
                    )

                    if "background_plate" in screen:

                        screen[
                            "background_plate"
                        ].instance.setBackgroundColor(
                            bg_color
                        )

        except Exception as e:

            print(
                "[Theme] Error loading color:",
                e
            )


    # ------------------------------------------------------------------------
    # Transparency
    # ------------------------------------------------------------------------

    if exists(alpha_file):

        try:

            with open(
                alpha_file,
                "r"
            ) as f:

                alpha = f.read().strip()

                if "selection_overlay" in screen:

                    screen[
                        "selection_overlay"
                    ].instance.setBackgroundColor(
                        parseColor(alpha)
                    )

        except Exception as e:

            print(
                "[Theme] Error loading alpha:",
                e
            )


# ============================================================================
# CLEANUP TEMP FILES
# ============================================================================

def cleanup_temp_files(keep_token=True):
    """
    Remove temporary files.

    If keep_token=True, token.json is preserved.
    """

    d = TEMP_DIR

    if not exists(d):

        return


    try:

        # --------------------------------------------------------------------
        # Keep token.json
        # --------------------------------------------------------------------

        if keep_token:

            token_path = join(
                TEMP_DIR,
                "weather_map_cache",
                "token.json"
            )


            for root, dirs, files in walk(
                d,
                topdown=False
            ):

                # ------------------------------------------------------------
                # Files
                # ------------------------------------------------------------

                for name in files:

                    file_path = join(
                        root,
                        name
                    )

                    if file_path != token_path:

                        remove(
                            file_path
                        )


                # ------------------------------------------------------------
                # Directories
                # ------------------------------------------------------------

                for name in dirs:

                    dir_path = join(
                        root,
                        name
                    )


                    if (
                        dir_path
                        == join(
                            TEMP_DIR,
                            "weather_map_cache"
                        )
                    ):

                        continue


                    try:

                        rmdir(
                            dir_path
                        )

                    except OSError:

                        pass


            # ----------------------------------------------------------------
            # Recreate required TEMP directories
            # ----------------------------------------------------------------

            subdirs = [
                "meteogram",
                "weather_detail",
                "weather_map_cache/wetterkontor"
            ]


            for sub in subdirs:

                subdir = join(
                    TEMP_DIR,
                    sub
                )


                if not exists(subdir):

                    makedirs(
                        subdir
                    )


            if DEBUG:

                print(
                    "[Cleanup] Cleaned %s "
                    "(kept token)"
                    % TEMP_DIR
                )


        # --------------------------------------------------------------------
        # Complete remove
        # --------------------------------------------------------------------

        else:

            shutil.rmtree(
                TEMP_DIR
            )


            makedirs(
                TEMP_DIR
            )


            for sub in [
                "meteogram",
                "weather_detail",
                "weather_map_cache/wetterkontor"
            ]:

                subdir = join(
                    TEMP_DIR,
                    sub
                )


                if not exists(subdir):

                    makedirs(
                        subdir
                    )


            if DEBUG:

                print(
                    "[Cleanup] Removed and recreated %s"
                    % TEMP_DIR
                )


    except Exception as e:

        print(
            "[Cleanup] Error cleaning %s: %s"
            % (
                TEMP_DIR,
                e
            )
        )


# ============================================================================
# END
# ============================================================================
