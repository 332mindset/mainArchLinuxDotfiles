#!/usr/bin/env python3
"""Read the same MPRIS player for the cover and the title."""
import html, json, os, subprocess, sys, re, time
from pathlib import Path
from urllib.parse import unquote, urlsplit

def query(*args):
    try:
        p = subprocess.run(['playerctl', *args], stdout=subprocess.PIPE,
                           stderr=subprocess.DEVNULL, timeout=1, text=True)
        return p.stdout.rstrip('\n') if p.returncode == 0 else ''
    except (OSError, UnicodeError, subprocess.TimeoutExpired):
        return ''

def current():
    players = query('-a', 'status', '--format', '{{playerInstance}} {{status}}').splitlines()
    for state in ('Playing', 'Paused'):
        for entry in players:
            player, _, status = entry.partition(' ')
            if status != state:
                continue
            fields = query('-p', player, 'metadata', '--format',
                           '{{title}}\x1f{{artist}}\x1f{{mpris:artUrl}}').split('\x1f')
            if len(fields) == 3 and fields[0].strip():
                return *fields, status.lower()
    return '', '', '', 'stopped'

def cover(url):
    if url.startswith('file:///'):
        p = Path(unquote(urlsplit(url).path))
        if p.is_file() and os.access(p, os.R_OK):
            return str(p)
    # Spotify supplies a public CDN URL instead of a local cover.
    if re.fullmatch(r'https://i[.]scdn[.]co/image/[a-fA-F0-9]{32,64}', url) and os.getenv('XDG_RUNTIME_DIR'):
        cache = Path(os.environ['XDG_RUNTIME_DIR']) / 'waybar-art'
        cache.mkdir(mode=0o700, exist_ok=True)
        art = cache / url.rsplit('/',1)[1]
        if art.is_file():
            if art.stat().st_size:
                return str(art)
            if time.time() - art.stat().st_mtime < 300:
                return ''
        if 'cover' in sys.argv:
            art.touch()
            response = subprocess.run(['curl', '-fs', '--max-time', '2', '--max-filesize', '3000000', url], stdout=subprocess.PIPE)
            if response.returncode == 0 and response.stdout.startswith((b'\xff\xd8', b'\x89PNG')):
                art.write_bytes(response.stdout)
                for old in cache.iterdir():
                    if old != art and re.fullmatch('[a-fA-F0-9]{32,64}', old.name) and old.is_file():
                        old.unlink(missing_ok=True)
                return str(art)
    return ''

def thumbnail(path):
    if not path or not os.getenv('XDG_RUNTIME_DIR'):
        return path
    try:
        cache = Path(os.environ['XDG_RUNTIME_DIR']) / 'waybar-thumb'
        cache.mkdir(mode=0o700, exist_ok=True)
        import hashlib
        key = hashlib.sha256(os.fsencode(path) + str(os.stat(path).st_mtime_ns).encode()).hexdigest()
        out = cache / (key + '.png')
        if not out.exists():
            result = subprocess.run(['magick', path + '[0]', '-thumbnail', '16x16^',
                '-gravity', 'center', '-extent', '16x16', '(', '-size', '16x16',
                'xc:none', '-fill', 'white', '-draw', 'circle 7.5,7.5 7.5,0', ')',
                '-compose', 'CopyOpacity', '-composite', 'png:-'],
                capture_output=True, timeout=1)
            if result.returncode or not result.stdout:
                return path
            out.write_bytes(result.stdout)
            for old in cache.glob('*.png'):
                if old != out and re.fullmatch(r'[0-9a-f]{64}', old.stem):
                    old.unlink(missing_ok=True)
        return str(out)
    except (OSError, subprocess.TimeoutExpired):
        return path

if __name__ == '__main__':
    title, artist, url, status = current()
    if 'cover' in sys.argv:
        print(thumbnail(cover(url)))
    else:
        text = ' - '.join(' '.join(t.split()) for t in (title, artist) if t.strip())
        short = text if len(text) <= 15 else text[:14] + '…'
        if short and not cover(url):
            short = '󰎆  ' + short
        print(json.dumps({'text': html.escape(short), 'tooltip': html.escape(text), 'class': status}))
