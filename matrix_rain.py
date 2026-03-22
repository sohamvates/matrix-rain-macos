#!/usr/bin/env python3
"""
Matrix Rain - Terminal Screensaver for macOS
Author: Vinicius Guimarães (@sohamvates)
GitHub: https://github.com/sohamvates/matrix-rain-macos
License: MIT
"""

import random
import time
import os

# Default configuration (can be overridden by ~/.matrix_config)
CONFIG = {
    'speed': 0.08,
    'density': 80,
    'min_length': 5,
    'max_length': 18,
    'chars': 'ｦｧｨｩｪｫｬｭｮｯｰｱｲｳｴｵｶｷｸｹｺｻｼｽｾｿﾀﾁﾂﾃﾄﾅﾆﾇﾈﾉﾊﾋﾌﾍﾎﾏﾐﾑﾒﾓﾔﾕﾖﾗﾘﾙﾚﾛﾜﾝ0123456789!"#$%&*+,-./:;<=>?@',
}

def load_config():
    config_file = os.path.expanduser('~/.matrix_config')
    if os.path.exists(config_file):
        with open(config_file) as f:
            for line in f:
                if '=' in line:
                    key, value = line.strip().split('=', 1)
                    if key in CONFIG:
                        try:
                            CONFIG[key] = float(value) if '.' in value else int(value)
                        except:
                            pass

class Drop:
    def __init__(self, height):
        self.y = random.randint(-height, 0)
        self.speed = random.randint(1, 3)
        self.length = random.randint(CONFIG['min_length'], CONFIG['max_length'])
        self.chars = [random.choice(CONFIG['chars']) for _ in range(self.length)]

    def update(self, height):
        self.y += self.speed
        if self.y - self.length > height:
            self.y = random.randint(-5, 0)
            self.speed = random.randint(1, 3)
            self.length = random.randint(CONFIG['min_length'], CONFIG['max_length'])
            self.chars = [random.choice(CONFIG['chars']) for _ in range(self.length)]
        if random.random() < 0.1:
            idx = random.randint(0, len(self.chars) - 1)
            self.chars[idx] = random.choice(CONFIG['chars'])

def matrix_rain():
    load_config()

    try:
        width = os.get_terminal_size().columns
        height = os.get_terminal_size().lines
    except:
        width, height = 80, 24

    drops = [Drop(height) for _ in range(min(CONFIG['density'], width))]

    # Hide cursor
    print('\033[?25l', end='')

    try:
        while True:
            print('\033[2J\033[H', end='')

            for y in range(height):
                line = []
                for x, drop in enumerate(drops):
                    if drop.y - drop.length <= y <= drop.y:
                        distance = drop.y - y
                        char_idx = distance % len(drop.chars)
                        char = drop.chars[char_idx]

                        if distance == 0:
                            line.append(f'\033[38;5;46m{char}\033[0m')   # bright green (head)
                        elif distance < drop.length // 2:
                            line.append(f'\033[38;5;40m{char}\033[0m')   # mid green
                        else:
                            line.append(f'\033[38;5;28m{char}\033[0m')   # dark green (tail)
                    else:
                        line.append(' ')
                print(''.join(line))

            for drop in drops:
                drop.update(height)

            time.sleep(CONFIG['speed'])

    except KeyboardInterrupt:
        pass
    finally:
        # Restore cursor and clear screen
        print('\033[?25h', end='')
        print('\033[2J\033[H', end='')

if __name__ == '__main__':
    matrix_rain()
