# -*- coding: utf-8 -*-
"""Source actions for Enigma2. Never pass a media URL to a web browser."""
from __future__ import absolute_import
import re

PHOTO = re.compile(r'^(https://www\.foto-webcam\.eu/webcam/[a-z0-9-]+/)current/720\.jpg\Z')
SILLIAN = 'https://www.hochpustertal.megacam.at/webcam/sillian/'
CC = ('CC BY 4.0', 'https://creativecommons.org/licenses/by/4.0/')
BR = ('Buienradar.nl', 'https://www.buienradar.nl/')
OM = ('Open-Meteo', 'https://open-meteo.com/')
RADAR = [('© OpenStreetMap contributors', 'https://www.openstreetmap.org/copyright'),
         ('RainViewer', 'https://www.rainviewer.com/')]
EUM = ('EUMETSAT Meteosat', 'https://view.eumetsat.int/')
GIBS = ('NASA GIBS / NASA ESDIS', 'https://nasa-gibs.github.io/gibs-api-docs/')

def photo_page(url):
    if url == SILLIAN + 'current/1200.jpg':
        return SILLIAN
    match = PHOTO.match(url)
    return str(match.group(1)) if match else None

def browser():
    try:
        from Plugins.Extensions.Browser.Browser import Browser
        from Components.config import config
        fullscreen = getattr(getattr(config.plugins, 'WebBrowser', None), 'fullscreen', None)
        if callable(Browser):
            return Browser, getattr(fullscreen, 'value', True)
    except Exception:
        pass
    return None

def visit(session, url, done):
    try:
        target = browser()
        if target and url.startswith('https://'):
            session.openWithCallback(done, target[0], target[1], url, False)
            return True
    except Exception as error:
        print('[speedy_TheWeather] Browser: %s' % error)
    return False

def bind(screen, tr, entries):
    from .plugin import ActionMap
    def choose(item):
        if item and not visit(screen.session, item[1], lambda *args: None):
            from Screens.MessageBox import MessageBox
            screen.session.open(MessageBox, item[0] + '\n' + item[1], type=MessageBox.TYPE_INFO)
    def show():
        from Screens.ChoiceBox import ChoiceBox
        items = entries()
        if items:
            screen.session.openWithCallback(choose, ChoiceBox, title=tr('Source'), list=items)
    screen['sourceActions'] = ActionMap(['ChannelSelectInfoActions'], {'showEventInfo': show}, -2)

def credit(data):
    provider = data.get('provider') if isinstance(data, dict) else None
    return {'Buienradar': 'www.buienradar.nl', 'Open-Meteo': 'open-meteo.com · CC BY 4.0'}.get(provider, '')

def weather_links(labels):
    from . import _
    items = []
    if any('open-meteo.com' in label for label in labels):
        items.extend([OM, CC, (_("Weather codes and units converted"), 'https://open-meteo.com/en/docs')])
    if any('buienradar.nl' in label for label in labels):
        items.append(BR)
    return items
