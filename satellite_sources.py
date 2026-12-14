# -*- coding: utf-8 -*-
"""Public weather imagery, time metadata and bounded local PNG cache."""

from __future__ import absolute_import, division

from contextlib import closing
from . import source_cache
from datetime import datetime, timedelta, tzinfo
from hashlib import sha256
from collections import OrderedDict
import math
import os
import re
import struct
import tempfile
import time
import zlib
try:
    from urllib.parse import parse_qs, urlencode, urlsplit
    from urllib.request import HTTPRedirectHandler, Request, build_opener
except ImportError:
    from urllib import urlencode
    from urllib2 import HTTPRedirectHandler, Request, build_opener
    from urlparse import parse_qs, urlsplit
from xml.etree import ElementTree

try:
    from datetime import timezone
    UTC = timezone.utc
except ImportError:
    class _UTC(tzinfo):
        def utcoffset(self, dt):
            return timedelta(0)

        def dst(self, dt):
            return timedelta(0)

        def tzname(self, dt):
            return "UTC"

    UTC = _UTC()

# POSIX times() field 5 tracks elapsed real time, independent of clock changes.
_clock = getattr(time, "monotonic", lambda: os.times()[4])

EUMET = "https://view.eumetsat.int/geoserver/wms"
GIBS = "https://gibs.earthdata.nasa.gov/wms/epsg4326/best/wms.cgi"
REGIONS = OrderedDict([
    ("Germany", (EUMET, "", (3, 46, 18, 56))),
    ("Europe", (EUMET, "", (-27, 30, 43, 66))),
    ("Africa", (EUMET, "", (-25, -39, 49, 39))),
    ("Americas", (GIBS, "GOES-East_ABI", (-115, -54, -32, 57))),
    ("Pacific", (GIBS, "GOES-West_ABI", (-176, -16, -106, 52))),
    ("East Asia / Oceania", (GIBS, "Himawari_AHI", (103, -47, 171, 49))),
])
MODES = ("Natural colour", "Cloud imagery", "Infrared")
EUMET_LAYERS = ("mtg_fd:rgb_geocolour", "mtg_fd:rgb_cloudtype", "mtg_fd:ir105_hrfi")
GIBS_LAYERS = {
    "GOES-East_ABI": ("GeoColor", "Band2_Red_Visible_1km", "Band13_Clean_Infrared"),
    "GOES-West_ABI": ("GeoColor", "Band2_Red_Visible_1km", "Band13_Clean_Infrared"),
    "Himawari_AHI": (None, "Band3_Red_Visible_1km", "Band13_Clean_Infrared"),
}
HOSTS = {"view.eumetsat.int", "gibs.earthdata.nasa.gov"}
FRAME_LIMIT = 12
FRAME_SIZE = (1152, 648)
IMAGE_LIMIT = 4 * 1024 * 1024
CACHE_LIMIT = 24 * 1024 * 1024
CACHE_AGE = 6 * 3600


class SatelliteError(Exception):
    pass


class PublicRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        parsed = urlsplit(newurl)
        if parsed.scheme != "https" or parsed.hostname not in HOSTS or parsed.username or parsed.password:
            raise SatelliteError("Unexpected satellite redirect")
        return HTTPRedirectHandler.redirect_request(self, req, fp, code, msg, headers, newurl)


def fetch(url, limit, cancelled, response=None):
    deadline = _clock() + 18
    request = Request(url, headers={"User-Agent": source_cache.AGENT})
    with closing(source_cache.request(build_opener(PublicRedirect()).open, request, 7)) as reply:
        if response is not None:
            response.update(status=reply.getcode(), url=reply.geturl(), headers=dict(reply.headers.items()))
        declared = reply.headers.get("Content-Length")
        if declared is not None and int(declared) > limit:
            raise SatelliteError("Satellite response exceeds the size limit")
        result = bytearray()
        while True:
            if cancelled.is_set() or _clock() >= deadline:
                raise SatelliteError("Satellite request cancelled or timed out")
            chunk = reply.read(min(65536, limit + 1 - len(result)))
            if not chunk:
                return bytes(result)
            result.extend(chunk)
            if len(result) > limit:
                raise SatelliteError("Satellite response exceeds the size limit")


def _parse_wms_time(value):
    """Parse WMS ISO dates, fractional seconds and signed UTC offsets on Python 2."""
    match = re.match(
        r"^(\d{4}-\d\d-\d\d)(?:[T ](\d\d):(\d\d)(?::(\d\d)(?:[.,](\d+))?)?)?"
        r"(?:Z|([+-])(\d\d):?(\d\d))?\Z", value)
    if not match:
        raise ValueError("Invalid WMS timestamp")
    day, hour, minute, second, fraction, sign, zone_h, zone_m = match.groups()
    stamp = datetime.strptime(day, "%Y-%m-%d").replace(
        hour=int(hour or 0), minute=int(minute or 0), second=int(second or 0),
        microsecond=int(((fraction or "") + "000000")[:6]), tzinfo=UTC)
    if sign:
        if int(zone_h) >= 24 or int(zone_m) >= 60:
            raise ValueError("Invalid UTC offset")
        offset = timedelta(hours=int(zone_h), minutes=int(zone_m))
        stamp = stamp - offset if sign == "+" else stamp + offset
    return stamp


def _utc(value):
    value = value.strip()
    if not hasattr(datetime, "fromisoformat"):
        return _parse_wms_time(value)
    stamp = datetime.fromisoformat(value.replace("Z", "+00:00"))
    return stamp.astimezone(UTC) if stamp.tzinfo else stamp.replace(tzinfo=UTC)


def times_from_xml(data, layer, now, hours=3, sample=True):
    if b"<!ENTITY" in data.upper():
        raise SatelliteError("Unsupported capabilities XML")
    root = ElementTree.fromstring(data)
    for node in root.iter():
        node.tag = node.tag.split("}")[-1]
    definition = next((node for node in root.iter("Layer") if node.findtext("Name") == layer), None)
    if definition is None:
        raise SatelliteError("Satellite layer unavailable")
    times = set()
    earliest = now - timedelta(hours=hours)
    for node in definition:
        if node.tag not in ("Extent", "Dimension") or node.get("name", "").lower() != "time":
            continue
        for item in (node.text or "").split(","):
            try:
                fields = item.strip().split("/")
                start = _utc(fields[0])
                if len(fields) == 1 and len(fields[0]) > 10:
                    times.add(start)
                elif len(fields) == 3:
                    duration = re.match(r"PT(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?\Z", fields[2])
                    if not duration:
                        continue
                    hour, minute, second = (int(value or 0) for value in duration.groups())
                    step = timedelta(hours=hour, minutes=minute, seconds=second)
                    if step < timedelta(minutes=1):
                        continue
                    end = now if fields[1].lower() in ("current", "present") else min(now, _utc(fields[1]))
                    if end >= start:
                        last = start + int((end - start).total_seconds() // step.total_seconds()) * step
                        while last >= max(start, earliest):
                            times.add(last)
                            last -= step
            except (ValueError, OverflowError):
                continue
    chosen = sorted(stamp for stamp in times if earliest <= stamp <= now)
    if layer == "mtg_fd:ir105_hrfi":
        # Use the hourly Meteosat Core cycle.
        chosen = [stamp for stamp in chosen if stamp.minute == stamp.second == 0]
    if not chosen:
        raise SatelliteError("No current images advertised")
    if sample and len(chosen) > FRAME_LIMIT:
        chosen = [chosen[int(round(i * (len(chosen) - 1) / (FRAME_LIMIT - 1)))] for i in range(FRAME_LIMIT)]
    return chosen


def provider(region, mode):
    endpoint, family, box = REGIONS[region]
    index = MODES.index(mode)
    if endpoint == EUMET:
        credit = "© EUMETSAT Meteosat" + (" / NASA" if index == 0 else "")
        return endpoint, EUMET_LAYERS[index], box, credit
    name = GIBS_LAYERS[family][index]
    detail = "JMA" if family.startswith("Himawari") else ("CIRA / NOAA" if index == 0 else "NOAA")
    return endpoint, family + "_" + name if name else None, box, "NASA GIBS (ESDIS) / " + detail


def _daylight(stamp, box):
    left, low, right, high = box
    lat = math.radians((low + high) / 2)
    declination = math.radians(23.44) * math.sin(2 * math.pi * (stamp.timetuple().tm_yday - 81) / 365.24)
    hour_angle = math.radians((stamp.hour + stamp.minute / 60 - 12) * 15 + (left + right) / 2)
    return math.sin(lat) * math.sin(declination) + math.cos(lat) * math.cos(declination) * math.cos(hour_angle) > 0.02


def candidate_times(data, layer, now, mode, box):
    if mode != MODES[1]:
        return times_from_xml(data, layer, now)
    # Use the last daylight interval when the recent window is entirely dark.
    dates = times_from_xml(data, layer, now, hours=24, sample=False)
    daylight = [stamp for stamp in dates if _daylight(stamp, box)]
    if not daylight:
        raise SatelliteError("No daylight satellite images advertised")
    recent = [stamp for stamp in daylight if stamp >= daylight[-1] - timedelta(hours=3)]
    if len(recent) > FRAME_LIMIT:
        recent = [recent[int(round(i * (len(recent) - 1) / (FRAME_LIMIT - 1)))] for i in range(FRAME_LIMIT)]
    return recent


def frame_url(endpoint, layer, box, stamp, zoom):
    left, low, right, high = box
    center_x, center_y = (left + right) / 2, (low + high) / 2
    radius_x, radius_y = (right - left) / (2 * zoom), (high - low) / (2 * zoom)
    bbox = center_x - radius_x, center_y - radius_y, center_x + radius_x, center_y + radius_y
    return endpoint + "?" + urlencode({
        "SERVICE": "WMS", "VERSION": "1.1.1", "REQUEST": "GetMap",
        "LAYERS": layer, "STYLES": "", "SRS": "EPSG:4326",
        "BBOX": ",".join("%.4f" % n for n in bbox), "WIDTH": FRAME_SIZE[0], "HEIGHT": FRAME_SIZE[1],
        "FORMAT": "image/png", "TRANSPARENT": "TRUE",
        "EXCEPTIONS": "application/vnd.ogc.se_xml", "TIME": stamp.strftime("%Y-%m-%dT%H:%M:%SZ"),
    })


def _paeth(left, above, upper_left):
    prediction = left + above - upper_left
    distances = abs(prediction - left), abs(prediction - above), abs(prediction - upper_left)
    return (left, above, upper_left)[distances.index(min(distances))]


def _png_rows(raw, stride, pixel_bytes):
    above = bytearray(stride)
    for offset in range(0, len(raw), stride + 1):
        method = raw[offset]
        row = bytearray(raw[offset + 1:offset + 1 + stride])
        if method > 4:
            raise SatelliteError("Invalid PNG row filter")
        for i in range(stride) if method else ():
            left = row[i - pixel_bytes] if i >= pixel_bytes else 0
            upper_left = above[i - pixel_bytes] if i >= pixel_bytes else 0
            prediction = (0, left, above[i], (left + above[i]) // 2)[method] if method < 4 else _paeth(left, above[i], upper_left)
            row[i] = (row[i] + prediction) & 255
        yield row
        above = row


def inspect_png(data, expected=FRAME_SIZE):
    if len(data) < 33 or not data.startswith(b"\x89PNG\r\n\x1a\n\0\0\0\rIHDR"):
        raise SatelliteError("Invalid satellite image")
    width, height, depth, colour, compression, filtering, interlace = struct.unpack_from(">IIBBBBB", data, 16)
    if (width, height) != expected:
        raise SatelliteError("Unexpected image dimensions: %dx%d" % (width, height))
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}.get(colour)
    valid_depths = (1, 2, 4, 8) if colour in (0, 3) else (8,)
    if channels is None or depth not in valid_depths or compression or filtering or interlace:
        raise SatelliteError("Unsupported WMS PNG encoding")
    offset = 8
    compressed = bytearray()
    palette = transparency = b""
    while offset + 12 <= len(data):
        size = struct.unpack_from(">I", data, offset)[0]
        end = offset + size + 8
        if end + 4 > len(data):
            break
        chunk = data[offset + 4:end]
        if (zlib.crc32(chunk) & 0xffffffff) != struct.unpack_from(">I", data, end)[0]:
            raise SatelliteError("Invalid satellite PNG checksum")
        kind, payload = chunk[:4], chunk[4:]
        if kind == b"PLTE":
            palette = payload
        elif kind == b"tRNS":
            transparency = payload
        elif kind == b"IDAT":
            compressed.extend(payload)
        elif kind == b"IEND" and not size and end + 4 == len(data):
            break
        offset = end + 4
    else:
        raise SatelliteError("Incomplete satellite PNG")
    if kind != b"IEND" or not compressed or size or end + 4 != len(data):
        raise SatelliteError("Incomplete satellite PNG")
    if colour == 3 and (not palette or len(palette) % 3 or len(palette) > 768):
        raise SatelliteError("Invalid PNG palette")
    if transparency and colour in (0, 2) and len(transparency) != 2 * channels:
        raise SatelliteError("Invalid PNG transparency")

    stride = (width * channels * depth + 7) // 8
    expected_raw = height * (stride + 1)
    decoder = zlib.decompressobj()
    # Python 2 lacks decompressobj.eof. A trailer must survive as unused data
    # exactly, rejecting both truncated streams and extra compressed data.
    trailer = b"END" if not hasattr(decoder, "eof") else b""
    raw = decoder.decompress(bytes(compressed) + trailer, expected_raw + 1)
    if (len(raw) != expected_raw or not getattr(decoder, "eof", True)
            or decoder.unused_data != trailer or decoder.unconsumed_tail):
        raise SatelliteError("Invalid satellite PNG pixel data")

    # Normalize RGBA so different encodings of the same pixels compare equal.
    fingerprint = sha256()
    visible = 0
    first = None
    varied = False
    transparent_colour = tuple(struct.unpack(">" + "H" * channels, transparency)) if transparency and colour in (0, 2) else None
    for row in _png_rows(bytearray(raw), stride, channels):
        if colour == 2 and not transparency:
            rgba = bytearray(b"\xff" * (width * 4))
            for channel in range(3):
                rgba[channel::4] = row[channel::3]
        elif colour == 6 and row[3::4].count(b"\xff") == width:
            rgba = row
        else:
            rgba = None
        if rgba is not None:
            visible += width
            fingerprint.update(rgba)
            if first is None:
                first = bytes(rgba[:4])
            if not varied:
                varied = rgba != first * width
            continue
        rgba = bytearray()
        for x in range(width):
            if depth < 8:
                bit = x * depth
                pixel = ((row[bit // 8] >> (8 - depth - bit % 8)) & ((1 << depth) - 1),)
            else:
                pixel = tuple(row[x * channels:(x + 1) * channels])
            alpha = 255
            if colour == 3:
                index = pixel[0]
                rgb = palette[index * 3:index * 3 + 3]
                if len(rgb) != 3:
                    raise SatelliteError("Invalid PNG palette index")
                if index < len(transparency):
                    alpha = bytearray(transparency[index:index + 1])[0]
            elif colour in (0, 4):
                rgb = struct.pack("B", pixel[0] * 255 // ((1 << depth) - 1)) * 3
                if colour == 4:
                    alpha = pixel[1]
            else:
                rgb = struct.pack("BBB", *pixel[:3])
                if colour == 6:
                    alpha = pixel[3]
            if pixel == transparent_colour:
                alpha = 0
            if alpha:
                visible += 1
                value = rgb + struct.pack("B", alpha)
                if first is None:
                    first = value
                elif value != first:
                    varied = True
                rgba.extend(value)
            else:
                rgba.extend(b"\0" * 4)
        fingerprint.update(rgba)
    if not visible:
        raise SatelliteError("Transparent satellite placeholder")
    if not varied:
        raise SatelliteError("Uniform satellite placeholder")
    return width, height, visible, fingerprint.hexdigest()


def fetch_frame(url, cancelled, response=None):
    metadata = {} if response is None else response
    data = fetch(url, IMAGE_LIMIT, cancelled, metadata)
    metadata["bytes"] = len(data)
    if response is not None:
        metadata["sha256"] = sha256(data).hexdigest()
    headers = {key.lower(): value for key, value in metadata["headers"].items()}
    if headers.get("content-type", "").split(";", 1)[0].strip().lower() != "image/png":
        message = re.sub(b"\\s+", b" ", data[:256]).decode("utf-8", "replace")
        raise SatelliteError("Unexpected WMS response: " + message)
    reported = headers.get("ogcapi-datetime")
    if reported:
        requested = parse_qs(urlsplit(url).query)["TIME"][0]
        if _utc(reported) != _utc(requested):
            raise SatelliteError("WMS returned a different image time: " + reported)
    return data, inspect_png(data)


class FrameCache:
    def __init__(self, path):
        self.path = str(path)
        try:
            os.makedirs(self.path, 0o700)
        except OSError:
            if not os.path.isdir(self.path):
                raise
        if os.path.islink(self.path):
            raise SatelliteError("Invalid satellite cache directory")

    def put(self, url, cancelled):
        target = os.path.join(self.path, sha256(url.encode("ascii")).hexdigest() + ".png")
        self.clean()
        if os.path.isfile(target) and not os.path.islink(target) and os.stat(target).st_size <= IMAGE_LIMIT:
            try:
                with open(target, "rb") as stream:
                    inspect_png(stream.read(IMAGE_LIMIT + 1))
            except (SatelliteError, zlib.error):
                os.unlink(target)
            else:
                # Preserve download time, use atime for eviction priority.
                return str(target)
        data, _ = fetch_frame(url, cancelled)
        self.clean(len(data))
        with tempfile.NamedTemporaryFile(dir=self.path, delete=False) as handle:
            name = handle.name
            try:
                handle.write(data)
                handle.close()
                os.rename(name, target)
            finally:
                if os.path.exists(name):
                    os.unlink(name)
        return str(target)

    def clean(self, reserved=0):
        entries = []
        for name in os.listdir(self.path):
            path = os.path.join(self.path, name)
            if not re.match(r"[a-f0-9]{64}\.png\Z", name) or os.path.islink(path) or not os.path.isfile(path):
                continue
            stat = os.stat(path)
            if time.time() - stat.st_mtime > CACHE_AGE:
                os.unlink(path)
            else:
                entries.append((stat.st_atime, stat.st_size, path))
        total = sum(size for _, size, _ in entries)
        for _, size, path in sorted(entries):
            if total + reserved <= CACHE_LIMIT:
                break
            os.unlink(path)
            total -= size


def get_frames(region, mode, zoom, cache, cancelled, emit, progress):
    endpoint, layer, box, credit = provider(region, mode)
    if layer is None:
        raise SatelliteError("Unavailable satellite mode")
    caps = endpoint + "?SERVICE=WMS&VERSION=1.1.1&REQUEST=GetCapabilities"
    def capabilities():
        meta = {}
        raw = fetch(caps, 8 * 1024 * 1024, cancelled, meta)
        h = dict((k.lower(), v) for k, v in meta['headers'].items())
        if b'Capabilities' not in raw or b'<Layer' not in raw:
            raise SatelliteError("Invalid WMS metadata")
        return zlib.compress(raw), h
    if cancelled.is_set():
        return
    packed = source_cache.memory(caps, capabilities, 300, 2, bool, 'WMS')
    if cancelled.is_set():
        return
    dates = candidate_times(zlib.decompress(packed), layer, datetime.now(UTC), mode, box)
    deadline = _clock() + 55
    progress(0, len(dates))
    for index, stamp in enumerate(reversed(dates), 1):
        if cancelled.is_set() or _clock() >= deadline:
            return
        try:
            path = cache.put(frame_url(endpoint, layer, box, stamp, zoom), cancelled)
        except (IOError, OSError, SatelliteError, ValueError, zlib.error):
            pass
        else:
            if not cancelled.is_set():
                label = credit
                if endpoint == EUMET:
                    label += " %d · %s · CC BY 4.0" % (stamp.year, layer.split(":")[-1])
                emit(stamp, path, label)
        if not cancelled.is_set():
            progress(index, len(dates))
