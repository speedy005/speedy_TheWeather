# -*- coding: utf-8 -*-
"""Enigma2 satellite viewer for the Speedy weather settings."""

from __future__ import absolute_import, division, print_function

from functools import partial
try:
    from queue import Empty, Queue
except ImportError:
    from Queue import Empty, Queue
from threading import Event, Thread
from xml.etree.ElementTree import ParseError

from Components.ActionMap import ActionMap
from Components.Label import Label
from Components.Pixmap import Pixmap
from Components.ProgressBar import ProgressBar
from Components.config import config, configfile
from Screens.Screen import Screen
from enigma import ePoint, eSize, eTimer, loadPNG

from . import source_links
from .satellite_sources import EUMET, FrameCache, MODES, REGIONS, SatelliteError, get_frames, provider


BACKGROUND = "#00151e2a"
TITLE = "#00ffff00"
TEXT = "#00ffffff"
RED = "#00ff6464"
GREEN = "#0068ed83"
YELLOW = "#00ffe36e"
BLUE = "#0078b9ff"
SELECTION = "#00264c68"


def _desktop_dimensions(desktop):
    if hasattr(desktop, "size"):
        size = desktop.size()
        return size.width(), size.height()
    width, height = desktop
    return width, height


def skin_label(name, x, y, width, height, font, color, background=None):
    return ('<widget name="%s" position="%d,%d" size="%d,%d" zPosition="3" '
            'font="Regular;%d" halign="center" valign="center" foregroundColor="%s" '
            'backgroundColor="%s" transparent="%d" />'
            % (name, x, y, width, height, font, color, background or BACKGROUND, background is None))


class SatelliteChoice(Screen):
    """Match the satellite screen and retain a visible selection on every image."""

    def __init__(self, session, tr, canvas, desktop, title, choices, current=None):
        Screen.__init__(self, session)
        self.choices = choices
        self.index = next((i for i, choice in enumerate(choices) if choice[1] == current), 0)
        scale = min(canvas[0] / 1920, canvas[1] / 1080)
        px = lambda n: max(1, int(round(n * scale)))
        width, height = px(1180), px(192 + 64 * len(choices))
        self.skin = ('<screen name="SpeedySatelliteChoice" resolution="%d,%d" position="center,center" '
                     'size="%d,%d" flags="wfNoBorder" backgroundColor="%s">'
                     % (_desktop_dimensions(desktop) + (width, height, BACKGROUND)))
        self["title"] = Label(tr(title))
        self["red"] = Label(tr("Back"))
        self["green"] = Label(tr("Select"))
        self.skin += skin_label("title", 0, px(16), width, px(54), px(36), TITLE)
        for i, (caption, _) in enumerate(choices):
            normal, selected = "row%d" % i, "selected%d" % i
            geometry = (px(28), px(84 + 64 * i), width - 2 * px(28), px(56), px(29))
            self[normal] = Label(caption)
            self[selected] = Label(caption)
            self.skin += skin_label(normal, *(geometry + (TEXT,)))
            self.skin += skin_label(selected, *(geometry + (TITLE, SELECTION)))
        self.skin += skin_label("red", 0, height - px(66), width // 2, px(50), px(25), RED)
        self.skin += skin_label("green", width // 2, height - px(66), width // 2, px(50), px(25), GREEN)
        self.skin += "</screen>"
        self["actions"] = ActionMap(["OkCancelActions", "DirectionActions", "ColorActions"], {
            "cancel": self.close, "red": self.close,
            "ok": self.accept, "green": self.accept,
            "up": lambda: self.move(-1), "down": lambda: self.move(1),
        }, -2)
        self.onLayoutFinish.append(self.update_selection)

    def update_selection(self):
        for i in range(len(self.choices)):
            normal, selected = self["row%d" % i], self["selected%d" % i]
            (normal.hide if i == self.index else normal.show)()
            (selected.show if i == self.index else selected.hide)()

    def move(self, delta):
        self.index = (self.index + delta) % len(self.choices)
        self.update_selection()

    def accept(self):
        self.close(self.choices[self.index])


class SatelliteScreen(Screen):
    def __init__(self, session, translate, canvas, desktop, bind_timer):
        Screen.__init__(self, session)
        self.skinName = ["SpeedySatelliteScreen"]
        self.tr = translate
        self.canvas = canvas
        self.desktop_dimensions = _desktop_dimensions(desktop)
        self.settings = config.plugins.speedy_TheWeather
        self.frames = []
        self.index = 0
        self.zoom = 1
        self.fullscreen = False
        self.playing = False
        self.closed = False
        self.loading = False
        self.pending = False
        self.generation = 0
        self.cancel = Event()
        self.queue = Queue()
        self.current_pixmap = None
        self.current_path = None
        self.active_key = None
        self.rendered_current_request = False
        width, height = canvas
        scale = min(width / 1920, height / 1080)
        px = lambda n: max(1, int(round(n * scale)))
        self.view = self._image_rect(width, height, px(120), px(94))
        self.full_view = self._image_rect(width, height, px(46), px(43))
        self.loading_view = self._image_rect(width, height, px(120), px(154))
        self.full_loading_view = self._image_rect(width, height, px(46), px(103))
        self.progress_y = px(98)
        self.percent_y = px(120)
        self.progress_x = (width - px(600)) // 2
        self.widgets = ("title", "status", "red", "green", "yellow", "blue")
        for name in self.widgets + ("details",):
            self[name] = Label("")
        self["image"] = Pixmap()
        self["progress"] = ProgressBar()
        self["percent"] = Label("")
        self["title"].setText(self.tr("Satellite images"))
        for color, title in zip(("red", "green", "yellow", "blue"), ("Back", "Play / Pause", "Refresh", "Satellite options")):
            self[color].setText(self.tr(title))
        self.skin = (
            '<screen name="SpeedySatelliteScreen" resolution="%d,%d" position="center,center" '
            'size="%d,%d" flags="wfNoBorder" backgroundColor="#00151e2a">'
            % (self.desktop_dimensions + (width, height))
        )
        self.skin += '<widget name="image" position="%d,%d" size="%d,%d" scale="1" />' % self.loading_view

        def label(name, x, y, w, h, font, color):
            return skin_label(name, x, y, w, h, px(font), color)

        self.status_y = px(51)
        self.detail_y = height - px(119)
        self.full_detail_y = height - px(42)
        self.skin += label("title", 0, 0, width, px(50), 36, TITLE)
        self.skin += label("status", 0, self.status_y, width, px(41), 24, TEXT)
        self.skin += (
            '<widget name="progress" position="%d,%d" size="%d,%d" '
            'foregroundColor="%s" backgroundColor="#000a111b" />'
            % (self.progress_x, self.progress_y, px(600), px(18), GREEN)
        )
        self.skin += label("percent", 0, self.percent_y, width, px(30), 22, TEXT)
        self.skin += label("details", 0, self.detail_y, width, px(42), 19, TEXT)
        colors = (RED, GREEN, YELLOW, BLUE)
        for index, name in enumerate(self.widgets[2:]):
            self.skin += label(name, width * index // 4, height - px(67), width // 4, px(56), 25, colors[index])
        self.skin += "</screen>"

        self["actions"] = ActionMap(["OkCancelActions", "DirectionActions", "ColorActions"], {
            "cancel": self.close, "red": self.close, "ok": self.toggle_fullscreen,
            "green": self.toggle_play, "yellow": self.refresh, "blue": self.options,
            "up": lambda: self.change_zoom(1), "down": lambda: self.change_zoom(-1),
            "left": lambda: self.step(-1), "right": lambda: self.step(1),
        }, -2)
        source_links.bind(self, self.tr, self.sources)
        self.poll = eTimer()
        self.animation = eTimer()
        self.auto = eTimer()
        self.connections = [
            bind_timer(self.poll, self.collect),
            bind_timer(self.animation, self.animate),
            bind_timer(self.auto, self.refresh),
        ]
        self.onLayoutFinish.append(self.start)
        self.onClose.append(self.stop)

    @staticmethod
    def _image_rect(width, height, footer, header):
        area_h = max(1, height - footer - header)
        w = min(width, int(round(area_h * 16 / 9)))
        h = min(area_h, int(round(w * 9 / 16)))
        return (width - w) // 2, header + (area_h - h) // 2, w, h

    def start(self):
        if hasattr(self["image"].instance, "setScale"):
            self["image"].instance.setScale(1)
        self.update_loading_layout()
        self.refresh()
        self.update_auto()

    def update_auto(self):
        self.auto.stop()
        if self.settings.satelliteAuto.value:
            self.auto.start(600000, False)

    def stop(self):
        self.closed = True
        self.cancel.set()
        for timer in (self.poll, self.animation, self.auto):
            timer.stop()

    def refresh(self):
        if self.closed:
            return
        if self.loading:
            self.pending = True
            return
        region, mode = self.settings.satelliteRegion.value, self.settings.satelliteMode.value
        if provider(region, mode)[1] is None:
            self["status"].setText(self.tr("Satellite product unavailable"))
            return
        key = region, mode, self.zoom
        self.loading = True
        self.rendered_current_request = False
        self.pending = False
        self.generation += 1
        token = self.generation
        self.cancel = Event()
        cancelled = self.cancel
        self["status"].setText(self.tr("Loading satellite images"))
        self.set_progress(0)
        self.update_loading_layout()

        def worker():
            def progress(done, total):
                self.queue.put((token, "progress", (done, total)))

            def emit(stamp, path, credit):
                self.queue.put((token, "frame", (key, stamp, path, credit)))

            try:
                cache = FrameCache("/tmp/speedy_TheWeather-satellite")
                get_frames(key[0], key[1], key[2], cache, cancelled, emit, progress)
            except (IOError, OSError, ValueError, SatelliteError, ParseError) as error:
                print("[speedy_TheWeather] Satellite: %s" % error)
            finally:
                self.queue.put((token, "done", None))

        thread = Thread(target=worker)
        thread.daemon = True
        thread.start()
        self.poll.start(120, False)

    def collect(self):
        while not self.closed:
            try:
                token, event, result = self.queue.get_nowait()
            except Empty:
                return
            if token != self.generation:
                continue
            if event == "progress":
                if not self.cancel.is_set():
                    done, total = result
                    self["status"].setText("%s (%d/%d)" % (self.tr("Loading satellite images"), done, total))
                    self.set_progress(100 * done // total if total else 0)
            elif event == "frame":
                key, stamp, path, credit = result
                if self.cancel.is_set():
                    continue
                if key != self.active_key:
                    del self.frames[:]
                    self.index = 0
                    self.active_key = key
                follow_latest = not self.playing and self.index == len(self.frames) - 1
                current = self.frames[self.index][0] if self.frames else None
                if not any(frame[0] == stamp for frame in self.frames):
                    self.frames.append((stamp, path, credit))
                    self.frames.sort()
                    self.frames = self.frames[-12:]
                self.index = len(self.frames) - 1
                if not follow_latest:
                    self.index = next((i for i, frame in enumerate(self.frames) if frame[0] == current), self.index)
                self.rendered_current_request = self.show_frame() or self.rendered_current_request
            elif event == "done":
                self.poll.stop()
                self.loading = False
                self.update_loading_layout()
                if self.pending:
                    self.refresh()
                elif self.rendered_current_request:
                    self["status"].setText("")
                else:
                    self["status"].setText(self.tr("Satellite images unavailable; last image retained"))

    def sources(self):
        if not self.active_key:
            return []
        region, mode, zoom = self.active_key
        endpoint, layer, box, credit = provider(region, mode)
        site = source_links.EUM if endpoint == EUMET else source_links.GIBS
        items = [site, (layer, site[1]), (self.tr("Region selection and scaling") + " (%d×)" % zoom, site[1])]
        if endpoint == EUMET:
            items.append(source_links.CC)
        return items

    def show_frame(self):
        if not self.frames:
            return
        stamp, path, credit = self.frames[self.index]
        if path != self.current_path:
            try:
                pixmap = loadPNG(path)
                if pixmap is None:
                    raise ValueError("Invalid image")
            except Exception:
                self["status"].setText(self.tr("Satellite images unavailable; last image retained"))
                return False
            self.current_path = path
            self.current_pixmap = pixmap
            self["image"].instance.setPixmap(pixmap)
        region, mode, zoom = self.active_key
        self["details"].setText("%s · INFO · %s · %s · %s · %d× · %s %d/%d" % (
            credit, self.tr(region), self.tr(mode), stamp.strftime("%Y-%m-%d %H:%M UTC"), zoom,
            self.tr("Frame"), self.index + 1, len(self.frames)))
        return True

    def step(self, delta):
        if self.frames:
            self.index = (self.index + delta) % len(self.frames)
            self.show_frame()

    def animate(self):
        if self.playing:
            self.step(1)

    def toggle_play(self):
        self.playing = not self.playing
        if self.playing:
            self.animation.start(550, False)
        else:
            self.animation.stop()

    def change_zoom(self, delta):
        zoom = min(3, max(1, self.zoom + delta))
        if self.zoom != zoom:
            self.zoom = zoom
            self.reload_selection()

    def reload_selection(self):
        if self.loading:
            self.cancel.set()
        self.refresh()

    def set_progress(self, percent):
        self["progress"].setValue(percent)
        self["percent"].setText("%d%%" % percent)

    def update_loading_layout(self):
        for name in ("progress", "percent"):
            (self[name].show if self.loading else self[name].hide)()
        if self.fullscreen:
            rect = self.full_loading_view if self.loading else self.full_view
        else:
            rect = self.loading_view if self.loading else self.view
        self["image"].instance.move(ePoint(rect[0], rect[1]))
        self["image"].instance.resize(eSize(rect[2], rect[3]))
        offset = self.status_y if self.fullscreen else 0
        self["progress"].instance.move(ePoint(self.progress_x, self.progress_y - offset))
        self["percent"].instance.move(ePoint(0, self.percent_y - offset))

    def toggle_fullscreen(self):
        self.fullscreen = not self.fullscreen
        self.update_loading_layout()
        self["details"].instance.move(ePoint(0, self.full_detail_y if self.fullscreen else self.detail_y))
        self["status"].instance.move(ePoint(0, 0 if self.fullscreen else self.status_y))
        for name in ("title", "red", "green", "yellow", "blue"):
            (self[name].hide if self.fullscreen else self[name].show)()

    def open_choice(self, callback, title, choices, current=None):
        native_desktop = getattr(self, "desktop", None)
        dimensions = self.desktop_dimensions if native_desktop is None else _desktop_dimensions(native_desktop)
        self.session.openWithCallback(callback, SatelliteChoice, self.tr, self.canvas,
                                      dimensions, title, choices, current)

    def options(self):
        self.open_choice(self.choose_option, "Satellite options", [
            (self.tr("Satellite region"), "region"),
            (self.tr("Satellite product"), "mode"),
            (self.tr("Automatic refresh") + ": " + self.tr("On" if self.settings.satelliteAuto.value else "Off"), "auto"),
        ])

    def choose_option(self, selection=None):
        if not selection:
            return
        kind = selection[1]
        if kind == "auto":
            self.settings.satelliteAuto.value = not self.settings.satelliteAuto.value
            self.settings.satelliteAuto.save()
            configfile.save()
            self.update_auto()
            return
        options = REGIONS if kind == "region" else [
            mode for mode in MODES if provider(self.settings.satelliteRegion.value, mode)[1] is not None
        ]
        current = self.settings.satelliteRegion.value if kind == "region" else self.settings.satelliteMode.value
        self.open_choice(partial(self.set_option, kind),
                         "Satellite region" if kind == "region" else "Satellite product",
                         [(self.tr(value), value) for value in options], current)

    def set_option(self, kind, selection=None):
        if not selection:
            return
        if kind == "region":
            self.settings.satelliteRegion.value = selection[1]
            if provider(selection[1], self.settings.satelliteMode.value)[1] is None:
                self.settings.satelliteMode.value = MODES[1]
        else:
            self.settings.satelliteMode.value = selection[1]
        self.settings.satelliteRegion.save()
        self.settings.satelliteMode.save()
        configfile.save()
        self.zoom = 1
        self.reload_selection()
