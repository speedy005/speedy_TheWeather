# -*- coding: utf-8 -*-
"""Small private HTTP caches for the Weather receiver, Python 2.7 and 3."""
from __future__ import absolute_import
from collections import OrderedDict
from email.utils import parsedate_tz, mktime_tz
from hashlib import sha256
import json
import os
import re
import tempfile
import struct
import zlib
import threading
import time
try:
    from urllib.request import Request
    from urllib.error import HTTPError
except ImportError:
    from urllib2 import HTTPError, Request
from . import __version__

AGENT = 'speedy_TheWeather/%s (+https://github.com/speedy005/speedy_TheWeather)' % __version__
OSM = '/var/cache/speedy_TheWeather-osm'
LIMIT = 16 * 1024 * 1024
_locks = [threading.RLock() for _ in range(32)]
_guard = threading.RLock()
_retry = {}
_memory = OrderedDict()
_next_photo = {}
_photos = OrderedDict()

def lock(key):
    return _locks[hash(key) % len(_locks)]

def _date(value, default):
    try:
        return mktime_tz(parsedate_tz(value))
    except (ValueError, TypeError, OverflowError, AttributeError):
        return default

def headers(response):
    return dict((k.lower(), v) for k, v in response.headers.items())

def lifetime(h, default):
    now = time.time()
    controls = [v.strip().lower() for v in h.get('cache-control', '').split(',')]
    if 'no-store' in controls or h.get('vary') == '*':
        return -1
    if 'no-cache' in controls:
        return 0
    date = _date(h.get('date'), now)
    try:
        age = max(float(h.get('age', 0)), now - date, 0)
        for token in controls:
            if token.startswith('max-age='):
                return max(0, int(token[8:].strip('"')) - age)
    except ValueError:
        return 0
    if 'expires' in h:
        return max(0, _date(h['expires'], date) - date - age)
    return max(0, default - age)

def _check(url):
    if time.time() < _retry.get(url.split('/')[2], 0):
        raise IOError('Retry-After')

def request(opener, req, timeout):
    url = req.get_full_url()
    _check(url)
    try:
        return opener(req, timeout=timeout)
    except HTTPError as exc:
        if exc.code in (429, 503):
            value = headers(exc).get('retry-after', '')
            now = time.time()
            until = now + int(value) if value.isdigit() else _date(value, now + 60)
            _retry[url.split('/')[2]] = max(now + 1, until)
        raise

def memory(url, fetch, ttl, max_count, valid, group):
    """Keep only validated responses. Never hold the global lock over I/O."""
    with lock(url):
        with _guard:
            pool = _memory.setdefault(group, OrderedDict())
            hit = pool.get(url)
            if hit and hit[0] > time.time():
                return hit[1]
            pool.pop(url, None)
        data, h = fetch()
        if not valid(data):
            raise ValueError('Invalid %s data' % group)
        age = min(ttl, lifetime(h, ttl))
        if age > 0:
            with _guard:
                pool[url] = time.time() + age, data
                while len(pool) > max_count:
                    pool.popitem(last=False)
        return data

def photo(url, interval, opener):
    def fetch():
        if time.time() < _next_photo.get(url, 0):
            raise IOError('Photo refresh interval')
        _next_photo[url] = time.time() + interval
        response = request(opener, Request(url, headers={'User-Agent': AGENT}), 12)
        try:
            data = response.read(2*1024*1024+1)
            h = headers(response)
            if (not data.startswith(b'\xff\xd8') or not data.endswith(b'\xff\xd9') or
                    int(h.get('content-length', len(data))) != len(data) or len(data) > 2*1024*1024):
                raise ValueError('JPEG')
            age = max(interval, lifetime(h, interval))
            _next_photo[url] = time.time() + age
            return data, h
        finally:
            response.close()
    with lock(url):
        with _guard:
            hit = _photos.get(url)
            if hit and time.time() < hit[0]:
                return hit[1]
            _photos.pop(url, None)
        data, h = fetch()
        if lifetime(h, interval) > 0:
            with _guard:
                _photos[url] = _next_photo[url], data
                while sum(len(v[1]) for v in _photos.values()) > 6*1024*1024:
                    _photos.popitem(last=False)
        return data

def _directory(folder):
    if not os.path.isdir(folder):
        os.makedirs(folder, 0o700)
    st = os.stat(folder)
    if os.path.islink(folder) or st.st_uid != os.geteuid() or st.st_mode & 0o022:
        raise IOError('Unsafe Weather cache')

def _atomic(path, data):
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path))
    try:
        with os.fdopen(fd, 'wb') as out:
            out.write(data)
        os.rename(tmp, path)
    finally:
        if os.path.exists(tmp):
            os.unlink(tmp)

def _png(data):
    if not (data.startswith(b'\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR') and
            44 < len(data) <= 1024*1024 and struct.unpack('>II', data[16:24]) == (256, 256)):
        return False
    pos, image = 8, False
    while pos + 12 <= len(data):
        size = struct.unpack('>I', data[pos:pos+4])[0]
        end = pos + 8 + size
        if end + 4 > len(data):
            return False
        if zlib.crc32(data[pos+4:end]) & 0xffffffff != struct.unpack('>I', data[end:end+4])[0]:
            return False
        chunk = data[pos+4:pos+8]
        if chunk == b'IEND':
            return image and end + 4 == len(data)
        if chunk == b'IDAT' and size:
            image = True
        pos = end + 4
    return False

def _prune(folder, keep):
    files = []
    for name in os.listdir(folder):
        if not re.match(r'^[0-9a-f]{64}\.(png|json)\Z', name):
            continue
        path = os.path.join(folder, name)
        if os.path.islink(path):
            continue
        stat = os.stat(path)
        files.append((stat.st_mtime, stat.st_size, path))
    total = sum(v[1] for v in files)
    for _, size, path in sorted(files):
        if total <= LIMIT:
            break
        if not path.startswith(keep):
            os.unlink(path)
            total -= size

def tile(url, temporary, radar_dir, opener):
    base = url.startswith('https://tile.openstreetmap.org/')
    folder = OSM if base else radar_dir
    key = os.path.join(folder, sha256(url.encode('ascii')).hexdigest())
    path, meta = key + '.png', key + '.json'
    with lock(url):
        with _guard:
            _directory(folder)
        old = {}
        try:
            if os.path.islink(path) or os.path.islink(meta):
                raise ValueError()
            with open(meta, 'rb') as f:
                saved = json.loads(f.read(8192))
            with open(path, 'rb') as f:
                data = f.read(1024*1024+1)
            if _png(data) and saved['hash'] == sha256(data).hexdigest():
                if saved['expires'] > time.time():
                    return path
                old = saved['headers']
        except (IOError, OSError, TypeError, ValueError, KeyError):
            pass
        req = Request(url, headers={'User-Agent': AGENT, 'Accept': 'image/png'})
        for source, target in [('etag', 'If-None-Match'), ('last-modified', 'If-Modified-Since')]:
            if old.get(source):
                req.add_header(target, str(old[source]))
        try:
            reply = request(opener, req, 12)
        except HTTPError as exc:
            if exc.code != 304 or not old:
                raise
            reply = exc
        try:
            h = headers(reply)
            updated = reply.getcode() != 304
            if updated:
                data = reply.read(1024*1024+1)
                if reply.getcode() != 200 or not _png(data):
                    raise IOError('Invalid map tile')
            else:
                old.update(h)
                h = old
        finally:
            reply.close()
        age = lifetime(h, 7*86400 if base else 1800)
        try:
            with _guard:
                if age < 0:
                    for name in (path, meta):
                        if os.path.isfile(name):
                            os.unlink(name)
                    _atomic(temporary, data)
                    return temporary
                record = dict(hash=sha256(data).hexdigest(), expires=time.time()+age,
                              headers=dict((k,h[k]) for k in ('etag','last-modified','cache-control','expires') if k in h))
                if updated:
                    _atomic(path, data)
                _atomic(meta, json.dumps(record).encode('ascii'))
                _prune(folder, key)
                return path
        except (IOError, OSError):
            _retry[url.split('/')[2]] = time.time() + 300
            raise
