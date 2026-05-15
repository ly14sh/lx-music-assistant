"""Generate config.js from cli/config.json for LX Music Player HTTP server."""
import json, os, sys

script_dir = os.path.dirname(os.path.abspath(__file__))
skill_dir = os.path.dirname(script_dir)  # 父目录 = skill 根目录
cfg_path = os.path.join(skill_dir, 'cli', 'config.json')

try:
    with open(cfg_path, encoding='utf-8') as f:
        c = json.load(f)
except Exception as e:
    print(f'[ERROR] Failed to read config.json: {e}')
    sys.exit(1)

h = '127.0.0.1' if c.get('local', 1) == 1 else c.get('host', '127.0.0.1')
p = c.get('port', 23330)

out_path = os.path.join(skill_dir, 'assets', 'config.js')
with open(out_path, 'w', encoding='utf-8') as f:
    f.write(f'window._API_URL="http://{h}:{p}";')

print(f'[OK] config.js generated: http://{h}:{p}')
