"""Apply the documented client and local-zone compatibility fixes."""
import argparse
from datetime import date
import json
from pathlib import Path
import re
import zipfile

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--site-host', default='127.0.0.1', help='Hostname/IP the browser uses for the game gateway; no http prefix')
    args = parser.parse_args()
    if not re.fullmatch(r'[A-Za-z0-9.-]+', args.site_host):
        raise ValueError('site-host must be a hostname or IPv4 address')
    root = Path(__file__).resolve().parents[1]
    web = root / 'www/wwwroot/GameApp2'
    path = web / 'config.global.php'
    text = path.read_text(encoding='utf-8-sig')
    text = re.sub(r"define\('SITE_IP',\s*'[^']*'\)", "define('SITE_IP', '" + args.site_host + "')", text)
    path.write_text(text, encoding='utf-8')
    path = web / 'GetServerList.php'
    text = path.read_text(encoding='utf-8-sig')
    if "$servers = array($servers[1]);" not in text:
        text = text.replace('echo json_encode(array(', "$servers = array($servers[1]);\n$servers[0]['serverName'] = '本地体验服';\n\necho json_encode(array(")
    path.write_text(text, encoding='utf-8')
    for relative in ['CrossSourceServer.config', 'data/config/Cross/CrossSourceServer.config']:
        path = root / 'data/Debug2/LogicServer' / relative
        text = path.read_text(encoding='utf-8-sig')
        text = re.sub(r'(CrossIP\s*=\s*")[^"]+', r'\g<1>127.0.0.1', text)
        text = re.sub(r'(GateAddr\s*=\s*")[^"]+', r'\g<1>127.0.0.1', text)
        path.write_text(text, encoding='utf-8')
    path = root / 'data/Debug2/LogicServer/LogicServerLinux.txt'
    text = path.read_text(encoding='utf-8-sig')
    text = text.replace('2022-02-1 6:00:00', date.today().isoformat() + ' 00:00:00')
    path.write_text(text, encoding='utf-8')
    path = web / 'resource_Publish/cfg/config.xml'
    with zipfile.ZipFile(path) as source:
        entries = [(info, source.read(info.filename)) for info in source.infolist()]
    config = json.loads(next(data for info, data in entries if info.filename == 'config.json'))
    if '10274' not in config['PActivitiesConf']:
        config['PActivitiesConf']['10274'] = {
            'Id': 10274, 'ActivityType': 10021, 'Level': 1, 'ZSLevel': 0,
            'OpenSrvDate': 999, 'Duration': -1, 'Popup': False, 'IsActivity': 1, 'TimeType': 5,
        }
        temporary = path.with_suffix('.xml.local')
        with zipfile.ZipFile(temporary, 'w') as output:
            for info, data in entries:
                if info.filename == 'config.json':
                    data = json.dumps(config, ensure_ascii=False, separators=(',', ':')).encode()
                output.writestr(info, data)
        temporary.replace(path)
    print('Configured the local Debug2 zone and fixed the missing client activity definition.')

if __name__ == '__main__':
    main()
